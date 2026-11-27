import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/quran/references.dart';
import 'package:quran_app/domain/audio_download_target.dart';
import 'package:quran_app/domain/audio_size_estimate.dart';
import 'package:quran_app/domain/models/juz.dart';
import 'package:quran_app/domain/models/reciter.dart';
import 'package:quran_app/domain/models/surah.dart';
import 'package:quran_app/domain/recitation_queue.dart';

Surah _surah(int number) => Surah(
  number: number,
  nameArabic: '',
  nameSimple: 'S$number',
  nameTranslated: '',
  revelationPlace: RevelationPlace.makkah,
  ayahCount: ayahCounts[number - 1],
  bismillahPre: number != 1 && number != 9,
  pageStart: 1,
  pageEnd: 1,
);

final _surahs = [for (var n = 1; n <= surahCount; n++) _surah(n)];

const _arabic = Reciter(
  id: 'a',
  name: '',
  folder: '',
  language: 'ar',
  bytesPerChar: 10,
);
const _urdu = Reciter(
  id: 'u',
  name: '',
  folder: '',
  language: 'ur',
  bytesPerChar: 2,
);

void main() {
  group('verse repeat', () {
    test(
      'each verse (with its translation) repeats; the basmalah does not',
      () {
        final queue = buildRecitationQueue(
          [(_surahs[111], 1), (_surahs[111], 2)],
          mode: RecitationMode.arabicThenUrdu,
          arabic: _arabic,
          urdu: _urdu,
          verseRepeat: 2,
        );
        expect(
          [for (final t in queue) '${t.reciter.id}:${t.fileName}'],
          [
            'a:001001.mp3', 'u:001001.mp3', // basmalah, once
            'a:112001.mp3', 'u:112001.mp3',
            'a:112001.mp3', 'u:112001.mp3',
            'a:112002.mp3', 'u:112002.mp3',
            'a:112002.mp3', 'u:112002.mp3',
          ],
        );
      },
    );

    test('one repeat is the plain queue', () {
      List<String> files(int repeat) => [
        for (final t in buildRecitationQueue(
          [(_surahs[0], 1), (_surahs[0], 2)],
          mode: RecitationMode.arabic,
          arabic: _arabic,
          urdu: _urdu,
          verseRepeat: repeat,
        ))
          t.fileName,
      ];
      expect(files(1), ['001001.mp3', '001002.mp3']);
    });
  });

  group('juz files', () {
    Juz juz(int number, String first, String last) => Juz(
      number: number,
      firstVerseKey: first,
      lastVerseKey: last,
      firstAyahId: 0,
      lastAyahId: 0,
      nameArabic: '',
      nameTransliterated: '',
      surahNumbers: const [],
    );

    test('a juz starting mid-surah has no basmalah until a surah starts', () {
      final names = juzFileNames(juz(2, '2:142', '2:252'), _surahs);
      expect(names.first, '002142.mp3');
      expect(names.last, '002252.mp3');
      expect(names, hasLength(111));
      expect(names, isNot(contains(basmalahFileName)));
    });

    test('surahs starting inside the juz bring the basmalah, once', () {
      final names = juzFileNames(juz(30, '78:1', '114:6'), _surahs);
      expect(names.where((n) => n == basmalahFileName), hasLength(1));
      expect(names, contains('114006.mp3'));
      expect(names.toSet(), hasLength(names.length));
    });

    test('juz 1 starts with Al-Fatihah, whose first verse is the basmalah', () {
      final names = juzFileNames(juz(1, '1:1', '2:141'), _surahs);
      expect(names.first, '001001.mp3');
      expect(names.where((n) => n == basmalahFileName), hasLength(1));
    });
  });

  group('size estimate', () {
    final lengths = VerseLengths([
      for (var i = 1; i <= totalAyahCount; i++) i == 1 ? 100 : 10,
    ]);

    test('verse lengths are found by file name', () {
      expect(lengths.lengthOf('001001.mp3'), 100);
      expect(lengths.lengthOf('002255.mp3'), 10);
      expect(lengths.lengthOf('115001.mp3'), 0);
      expect(lengths.lengthOf('002300.mp3'), 0);
      expect(lengths.lengthOf('bad'), 0);
    });

    test('bytes per character, per reciter, skipping saved files', () {
      final names = ['001001.mp3', '001002.mp3'];
      expect(
        estimateDownloadBytes(
          fileNames: names,
          reciters: [_arabic, _urdu],
          lengths: lengths,
        ),
        (100 + 10) * 10 + (100 + 10) * 2,
      );
      expect(
        estimateDownloadBytes(
          fileNames: names,
          reciters: [_arabic],
          lengths: lengths,
          have: {
            'a': {'001001.mp3'},
          },
        ),
        10 * 10,
      );
    });

    test('every offered reciter has a measured size', () {
      for (final r in [...Reciters.arabic, ...Reciters.urdu]) {
        expect(r.bytesPerChar, greaterThan(100), reason: r.id);
      }
    });
  });

  group('download targets', () {
    test('round-trip through their ids', () {
      for (final target in [
        const SurahDownload(1),
        const SurahDownload(114),
        const JuzDownload(30),
      ]) {
        expect(DownloadTarget.parse(target.id), target);
      }
    });

    test('anything else is rejected', () {
      for (final id in ['', 's:0', 's:115', 'j:31', 'x:1', 's:abc', 's:1:2']) {
        expect(DownloadTarget.parse(id), isNull, reason: id);
      }
    });
  });
}
