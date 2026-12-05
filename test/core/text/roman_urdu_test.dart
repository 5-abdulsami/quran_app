import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/core/text/normalize.dart';
import 'package:quran_app/core/text/roman_urdu.dart';
import 'package:quran_app/core/text/search_terms.dart';
import 'package:quran_app/data/quran_repository.dart';
import 'package:quran_app/data/search_repository.dart';

import '../../helpers/test_databases.dart';

void main() {
  group('terms', () {
    test('a Roman Urdu word also matches its Urdu and Arabic spellings', () {
      final [term] = searchTermsFor('Sabr');
      expect(term.text, 'sabr');
      expect(term.alternatives, contains(normalizeForSearch('صبر')));
      expect(term.matches(normalizeForSearch('اور صبر کرو')), isTrue);
      expect(term.matches(normalizeForSearch('بالصبر والصلوة')), isTrue);
      // The Latin spelling itself still counts.
      expect(term.matches('sabr'), isTrue);
    });

    test('filler words drop out of a Roman Urdu query', () {
      expect(searchTermsFor('allah ki rehmat').map((t) => t.text), [
        'allah',
        'rehmat',
      ]);
    });

    test('an English query is unchanged', () {
      expect(searchTermsFor('mercy in the heavens').map((t) => t.text), [
        'merc',
        'in',
        'the',
        'heaven',
      ]);
      expect(
        searchTermsFor(
          'mercy in the heavens',
        ).every((t) => t.alternatives.isEmpty),
        isTrue,
      );
    });

    test('SQL: one OR group per term', () {
      final (sql, args) = searchTermsFor('jannat').single.sql('c');
      expect(sql, startsWith("(instr(' ' || c, ?) > 0 OR instr(c, ?) > 0"));
      expect(args.first, ' jannat');
      expect(args.length, greaterThan(2));
    });
  });

  group('in the bundled Quran', () {
    late ContentDatabase db;
    late SearchRepository search;
    late List<String> texts;

    setUpAll(() async {
      db = await openBundledContentDb();
      search = SearchRepository(db, QuranRepository(db));
      final rows = await db
          .customSelect(
            "SELECT text_search AS t FROM translation WHERE edition_id = 'ur.jalandhry' "
            'UNION ALL SELECT text_search FROM ayah',
          )
          .get();
      texts = [for (final r in rows) r.read<String>('t')];
    });
    tearDownAll(() => db.close());

    test('every concept is found in the Urdu translation or the Arabic', () {
      final missing = [
        for (final (romans, forms) in romanUrduConcepts)
          if (!forms.any((f) {
            final folded = normalizeForSearch(f);
            return texts.any((t) => t.contains(folded));
          }))
            romans.first,
      ];
      expect(missing, isEmpty);
    });

    test('"sabr" finds the verses on patience', () async {
      final results = await search.search(
        'sabr',
        translationIds: const ['ur.jalandhry'],
      );
      // 2:153: "seek help through patience and prayer".
      expect(
        results.rankedAyahIds,
        contains(QuranRepository.ayahIdFor('2:153')),
      );
      expect(results.rankedAyahIds.length, greaterThan(50));
    });

    test('"allah ki rehmat" finds verses on His mercy', () async {
      final results = await search.search(
        'allah ki rehmat',
        translationIds: const ['ur.jalandhry'],
      );
      // 39:53: "do not despair of the mercy of Allah".
      expect(
        results.rankedAyahIds,
        contains(QuranRepository.ayahIdFor('39:53')),
      );
    });
  });
}
