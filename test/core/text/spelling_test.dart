import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/text/spelling.dart';

void main() {
  group('editDistance', () {
    test('counts inserts, deletes, substitutions and swaps', () {
      expect(editDistance('patience', 'patience'), 0);
      expect(editDistance('pateince', 'patience'), 1); // a swap
      expect(editDistance('prophat', 'prophet'), 1);
      expect(editDistance('fastng', 'fasting'), 1);
      expect(editDistance('bukkhari', 'bukhari'), 1);
    });

    test('stops early past the limit', () {
      expect(editDistance('patience', 'mercy', limit: 2), 3);
    });
  });

  group('SpellingCorrector', () {
    final corrector = SpellingCorrector({
      'patience': 40,
      'patient': 30,
      'prophet': 200,
      'paradise': 50,
      'pharaoh': 70,
      'fasting': 12,
      'صبر': 20,
      'رحمت': 25,
    });

    test('fixes a misspelled word to the closest, most common one', () {
      expect(corrector.correct('pateince'), 'patience');
      expect(corrector.correct('prophat'), 'prophet');
      expect(corrector.correct('pharoah'), 'pharaoh');
      expect(corrector.correct('صبرر'), 'صبر');
    });

    test('fixes only the misspelled words of a query', () {
      expect(corrector.correct('fasting paradice'), 'fasting paradise');
    });

    test('leaves known words, word starts and short words alone', () {
      expect(corrector.correct('patience'), isNull);
      expect(corrector.correct('pati'), isNull); // starts "patience"
      expect(corrector.correct('abc'), isNull);
    });

    test('does not guess when nothing is close', () {
      expect(corrector.correct('zzzzzz'), isNull);
    });
  });
}
