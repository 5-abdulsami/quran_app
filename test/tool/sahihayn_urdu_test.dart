import 'package:flutter_test/flutter_test.dart';

import '../../tool/fetch_sahihayn_urdu.dart'
    show Excerpt, datasetNumber, tidyUrdu, urduForDisplay;
import '../../tool/src/matn.dart' show containsMatn;

void main() {
  group('datasetNumber', () {
    test("Bukhari's numbers are the same", () {
      expect(datasetNumber('bukhari', '6114'), '6114');
    });

    test("Muslim's sub-narration letter becomes a two-digit fraction", () {
      expect(datasetNumber('muslim', '2956'), '2956');
      expect(datasetNumber('muslim', '2564c'), '2564.03');
      expect(datasetNumber('muslim', '82a'), '82.01');
      expect(datasetNumber('muslim', '233j'), '233.10');
    });
  });

  group('containsMatn', () {
    const matn = 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ';

    test(
      'the matn inside a chain, whatever the diacritics and punctuation',
      () {
        expect(
          containsMatn(
            'حدثنا عبد الله، عن مالك: «ليس الشديد بالصرعة، إنما...»',
            matn,
          ),
          isTrue,
        );
      },
    );

    test('a missing word is another narration', () {
      expect(containsMatn('ليس بالصرعة', matn), isFalse);
    });
  });

  group('urduForDisplay', () {
    const chain =
        'ہم سے احمد بن یونس نے بیان کیا، ان سے ابوصالح نے اور ان سے '
        'ابوہریرہ رضی اللہ عنہ نے بیان کیا کہ نبی کریم صلی اللہ علیہ وسلم '
        'نے فرمایا ”تونگری یہ نہیں ہے کہ سامان زیادہ ہو۔“ اس حدیث کو '
        'شعبہ نے بھی روایت کیا ہے۔';

    test('begins at "from" and ends after "to"', () {
      expect(
        urduForDisplay(
          chain,
          const Excerpt(from: 'ابوہریرہ رضی اللہ عنہ', to: 'زیادہ ہو۔“'),
        ),
        'ابوہریرہ رضی اللہ عنہ نے بیان کیا کہ نبی کریم صلی اللہ علیہ وسلم '
        'نے فرمایا ”تونگری یہ نہیں ہے کہ سامان زیادہ ہو۔“',
      );
    });

    test('an anchor that is missing or repeated is refused', () {
      expect(
        () => urduForDisplay(chain, const Excerpt(from: 'عمر رضی')),
        throwsFormatException,
      );
      expect(
        () => urduForDisplay(chain, const Excerpt(from: 'نے بیان کیا')),
        throwsFormatException,
      );
    });

    test('respacing may only move spaces', () {
      const text = 'رسول اللہ نے فر ما یا: سچ بولو';
      expect(
        urduForDisplay(text, const Excerpt(spacing: {'فر ما یا': 'فرمایا'})),
        'رسول اللہ نے فرمایا: سچ بولو',
      );
      expect(
        () => urduForDisplay(
          text,
          const Excerpt(spacing: {'فر ما یا': 'فرماتے'}),
        ),
        throwsFormatException,
      );
    });

    test('with no excerpt, the whole text', () {
      expect(urduForDisplay('سچ بولو', null), 'سچ بولو');
    });
  });

  group('tidyUrdu', () {
    test('no space before punctuation or inside brackets', () {
      expect(
        tidyUrdu('کہا : رسول ( ﷺ ) نے فرمایا ، سچ بولو ۔'),
        'کہا: رسول (ﷺ) نے فرمایا، سچ بولو۔',
      );
    });

    test('quotations set as ”…“, and one left open is closed', () {
      expect(tidyUrdu('فرمایا : " سچ بولو ۔'), 'فرمایا: ”سچ بولو۔“');
      expect(tidyUrdu('فرمایا : ’’ سچ بولو ۔ ‘ ‘'), 'فرمایا: ”سچ بولو۔“');
      expect(tidyUrdu('”سچ“ اور ”حق“'), '”سچ“ اور ”حق“');
    });

    test('invisible marks and leading punctuation go', () {
      expect(
        tidyUrdu(
          '۔ حضرت ابو ہریرہ \u200Cرضی \u200Cاللہ \u200Cعنہ \u200C \u200C سے',
        ),
        'حضرت ابو ہریرہ رضی اللہ عنہ سے',
      );
    });
  });
}
