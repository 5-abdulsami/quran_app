/// Numbers said in words, as speech recognition sometimes writes them.
library;

const _urdu = [
  'ایک', 'دو', 'تین', 'چار', 'پانچ', 'چھ', 'سات', 'آٹھ', 'نو', 'دس', //
  'گیارہ', 'بارہ', 'تیرہ', 'چودہ', 'پندرہ', 'سولہ', 'سترہ', 'اٹھارہ',
  'انیس', 'بیس', 'اکیس', 'بائیس', 'تئیس', 'چوبیس', 'پچیس', 'چھبیس',
  'ستائیس', 'اٹھائیس', 'انتیس', 'تیس', 'اکتیس', 'بتیس', 'تینتیس', 'چونتیس',
  'پینتیس', 'چھتیس', 'سینتیس', 'اڑتیس', 'انتالیس', 'چالیس', 'اکتالیس',
  'بیالیس', 'تینتالیس', 'چوالیس', 'پینتالیس', 'چھیالیس', 'سینتالیس',
  'اڑتالیس', 'انچاس', 'پچاس', 'اکاون', 'باون', 'ترپن', 'چون', 'پچپن',
  'چھپن', 'ستاون', 'اٹھاون', 'انسٹھ', 'ساٹھ', 'اکسٹھ', 'باسٹھ', 'تریسٹھ',
  'چونسٹھ', 'پینسٹھ', 'چھیاسٹھ', 'سڑسٹھ', 'اڑسٹھ', 'انہتر', 'ستر', 'اکہتر',
  'بہتر', 'تہتر', 'چوہتر', 'پچہتر', 'چھہتر', 'ستتر', 'اٹھہتر', 'اناسی',
  'اسی', 'اکیاسی', 'بیاسی', 'تراسی', 'چوراسی', 'پچاسی', 'چھیاسی', 'ستاسی',
  'اٹھاسی', 'نواسی', 'نوے', 'اکیانوے', 'بانوے', 'ترانوے', 'چورانوے',
  'پچانوے', 'چھیانوے', 'ستانوے', 'اٹھانوے', 'ننانوے',
];

const _english = [
  'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', //
  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen',
  'seventeen', 'eighteen', 'nineteen',
];

const _englishTens = [
  'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', //
  'ninety',
];

final Map<String, int> _units = {
  for (final (i, word) in _urdu.indexed) word: i + 1,
  for (final (i, word) in _english.indexed) word: i + 1,
  for (final (i, word) in _englishTens.indexed) word: (i + 2) * 10,
};

const _multipliers = {
  'hundred': 100, 'سو': 100, //
  'thousand': 1000, 'ہزار': 1000,
};

/// [words] with every run of number words written as one number:
/// "surah two verse two hundred fifty five" → "surah 2 verse 255".
List<String> digitsForNumberWords(List<String> words) {
  final result = <String>[];
  // Whole thousands so far, and the part below a thousand.
  var thousands = 0;
  int? below;

  void flush() {
    if (below != null || thousands > 0) {
      result.add('${thousands + (below ?? 0)}');
    }
    thousands = 0;
    below = null;
  }

  for (final word in words) {
    final unit = _units[word];
    final multiplier = _multipliers[word];
    if (unit != null) {
      final part = below;
      // "two hundred | five", "fifty | five"; otherwise a new number starts.
      final continues =
          part == null ||
          part % 100 == 0 ||
          (part % 100 >= 20 && part % 10 == 0 && unit < 10);
      if (!continues) flush();
      below = (below ?? 0) + unit;
    } else if (multiplier == 100) {
      below = (below ?? 1) * 100;
    } else if (multiplier == 1000) {
      thousands = (below ?? 1) * 1000;
      below = null;
    } else if (word == 'and' && (below != null || thousands > 0)) {
      continue;
    } else {
      flush();
      result.add(word);
    }
  }
  flush();
  return result;
}
