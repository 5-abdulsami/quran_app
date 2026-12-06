// Port of islamic-platform/src/lib/text.ts (Quran-relevant functions only).
//
// Script-aware text utilities.
//
// Search over Arabic and translation text fails in predictable ways unless the
// text is folded consistently:
//
//   - Arabic harakat are optional in user input but always present in the
//     Uthmani mushaf text, so an unfolded comparison never matches.
//   - Alef/ya/ta-marbuta have several orthographic variants that users type
//     interchangeably.
//   - Urdu and Arabic share a script but use different characters for the same
//     sound (ی vs ي, ک vs ك).
//
// These functions are pure; the same normalisation runs at build time (into
// `text_search`) and at query time, which is what makes offline search work.
//
// Every non-ASCII character in a pattern is written as a \u{...} escape, so
// the exact code points are reviewable and no invisible character sits in the
// source.

import 'package:unorm_dart/unorm_dart.dart' as unorm;

// Harakat, tanween, shadda, sukun, superscript alef, Quranic annotation marks.
final RegExp _arabicDiacritics = RegExp(
  '[\u{0610}-\u{061A}\u{064B}-\u{065F}\u{0670}\u{06D6}-\u{06ED}'
  '\u{08D3}-\u{08FF}\u{FE70}-\u{FE7F}]',
);
final RegExp _tatweel = RegExp('\u{0640}');
final RegExp _arabicRange = RegExp(
  '[\u{0600}-\u{06FF}\u{0750}-\u{077F}\u{08A0}-\u{08FF}\u{FB50}-\u{FDFF}'
  '\u{FE70}-\u{FEFF}]',
);

/// Strips harakat and tatweel, leaving the consonantal skeleton.
String stripArabicDiacritics(String input) =>
    input.replaceAll(_arabicDiacritics, '').replaceAll(_tatweel, '');

final RegExp _alefVariants = RegExp(
  '[\u{0622}\u{0623}\u{0625}\u{0671}\u{0672}\u{0673}\u{0675}]',
);
final RegExp _yehVariants = RegExp('[\u{0649}\u{06CC}\u{06D2}]');

/// Folds orthographic variants so that user-typed Arabic matches mushaf text
/// and Urdu text matches Arabic-script equivalents.
String foldArabicLetters(String input) => input
    // alef variants -> ALEF
    .replaceAll(_alefVariants, '\u{0627}')
    // alef maqsura / farsi yeh / barree yeh -> YEH
    .replaceAll(_yehVariants, '\u{064A}')
    // keheh -> KAF
    .replaceAll('\u{06A9}', '\u{0643}')
    // teh marbuta -> HEH
    .replaceAll('\u{0629}', '\u{0647}')
    // waw with hamza -> WAW
    .replaceAll('\u{0624}', '\u{0648}')
    // yeh with hamza -> YEH
    .replaceAll('\u{0626}', '\u{064A}')
    // bare hamza is dropped
    .replaceAll('\u{0621}', '');

/// True when the string contains any Arabic-script character.
bool hasArabicScript(String input) => _arabicRange.hasMatch(input);

/// Best-effort script detection, used to pick a search strategy.
enum DetectedScript { arabic, urdu, romanUrdu, latin }

final RegExp _urduOnly = RegExp(
  '[\u{06BE}\u{06C1}\u{06CC}\u{06D2}\u{0679}\u{0688}\u{0691}\u{06BA}'
  '\u{06AF}\u{0686}\u{067E}]',
);

const Set<String> _romanUrduMarkers = {
  'kya', 'kia', 'hai', 'hain', 'nahi', 'nahin', 'kaise', 'kaisay', 'karna', //
  'karne', 'ka', 'ki', 'ke', 'se', 'mein', 'main', 'par', 'aur', 'ya', 'agar',
  'jaiz', 'najaiz', 'haram', 'halal', 'wuzu', 'wudu', 'namaz', 'roza', 'toot',
  'tootta', 'jata', 'jati', 'hota', 'hoti', 'sakta', 'sakti', 'chahiye',
  'chahiyay', 'kar', 'ho', 'koi', 'kuch',
};

/// Roman Urdu is detected by marker words rather than script, since it is
/// written in Latin characters.
DetectedScript detectScript(String input) {
  if (_urduOnly.hasMatch(input)) return DetectedScript.urdu;
  if (hasArabicScript(input)) return DetectedScript.arabic;

  final words = input
      .toLowerCase()
      .split(RegExp('[^a-z]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return DetectedScript.latin;
  final hits = words.where(_romanUrduMarkers.contains).length;
  // Two markers, or one marker in a short query, is a reliable signal.
  if (hits >= 2 || (hits == 1 && words.length <= 4)) {
    return DetectedScript.romanUrdu;
  }
  return DetectedScript.latin;
}

// Zero-width characters and bidi controls.
final RegExp _invisibleControls = RegExp(
  '[\u{200B}-\u{200F}\u{202A}-\u{202E}\u{FEFF}]',
);
final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}\s:]', unicode: true);
final RegExp _whitespace = RegExp(r'\s+');

/// Canonical normalisation applied to anything indexed or searched: Unicode
/// NFKC, lowercase, diacritic stripping, letter folding, punctuation to spaces
/// and whitespace collapse.
String normalizeForSearch(String input) =>
    _foldAfterNfkc(_nfkcCannotMatter(input) ? input : unorm.nfkc(input));

/// [normalizeForSearch] without the fast path: always applies NFKC. Used by
/// tests to prove the fast path never changes a result.
String normalizeForSearchWithFullNfkc(String input) =>
    _foldAfterNfkc(unorm.nfkc(input));

/// True when applying NFKC first cannot change [normalizeForSearch]'s result,
/// so the (pure-Dart, slow) NFKC pass can be skipped.
///
/// Holds for text made only of ASCII and the Arabic block U+0600–06FF, apart
/// from the exceptions below:
///   - ASCII is unchanged by NFKC.
///   - Every combining mark in the Arabic block is stripped right after NFKC,
///     so NFKC's reordering of marks cannot matter.
///   - NFKC composes alef/waw/yeh with maddah or hamza (آ أ إ ؤ ئ); those fold
///     to the same letter as the base with the mark stripped.
///   - The quotation marks and dashes translations use (« » ‘ ’ “ ” – —)
///     have no decomposition, so NFKC leaves them as they are.
///   - Exceptions, which take the full path: U+0675–0678 (compatibility
///     decompositions), and hamza above U+0654 together with heh/heh goal/
///     yeh barree, which compose into letters the fold does not map.
bool _nfkcCannotMatter(String input) {
  var hamzaAbove = false;
  var composableBase = false;
  for (final unit in input.codeUnits) {
    if (unit < 0x80) continue;
    if (_nfkcStable.contains(unit)) continue;
    if (unit < 0x0600 || unit > 0x06FF) return false;
    if (unit >= 0x0675 && unit <= 0x0678) return false;
    if (unit == 0x0654) hamzaAbove = true;
    if (unit == 0x06D5 || unit == 0x06C1 || unit == 0x06D2) {
      composableBase = true;
    }
  }
  return !(hamzaAbove && composableBase);
}

/// Characters outside ASCII and the Arabic block that NFKC never changes
/// (no decomposition, not combining).
const _nfkcStable = {
  0x00AB, 0x00BB, 0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, //
};

String _foldAfterNfkc(String nfkc) {
  final folded = foldArabicLetters(stripArabicDiacritics(nfkc));
  return _wordsOnly(
    folded.toLowerCase().replaceAll(_invisibleControls, ''),
  ).replaceAll(_whitespace, ' ').trim();
}

/// [text] with every character that is not a letter, number, whitespace or
/// ":" turned into a space: what `replaceAll(_nonWord, ' ')` gives, but each
/// distinct character is classified once (a Unicode-property regex run over
/// long Arabic-script text is very slow).
String _wordsOnly(String text) {
  final out = StringBuffer();
  var changed = false;
  for (final rune in text.runes) {
    if (_isWordRune(rune)) {
      out.writeCharCode(rune);
    } else {
      out.write(' ');
      changed = true;
    }
  }
  return changed ? out.toString() : text;
}

final _runeIsWord = <int, bool>{};

bool _isWordRune(int rune) {
  // ASCII, the common case, without a lookup.
  if (rune < 0x80) {
    return (rune >= 0x30 && rune <= 0x39) ||
        (rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        rune == 0x3A ||
        rune == 0x20 ||
        (rune >= 0x09 && rune <= 0x0D) ||
        !_nonWord.hasMatch(String.fromCharCode(rune));
  }
  return _runeIsWord[rune] ??= !_nonWord.hasMatch(String.fromCharCode(rune));
}

// BOM, zero-width characters, bidi controls and invisible operators.
final RegExp _sourceInvisibles = RegExp(
  '[\u{FEFF}\u{200B}-\u{200F}\u{202A}-\u{202E}\u{2060}-\u{2064}]',
);

/// Strips invisible formatting characters from text ingested from a source.
///
/// Providers occasionally emit a byte-order mark or a stray zero-width
/// character - AlQuran.cloud ships verse 1:1 with a leading U+FEFF. Left in
/// place it becomes part of the stored Quranic text, leaks into copied verses
/// and search columns, and is invisible while you debug it.
///
/// Deliberately narrow: BOM, zero-width characters and bidi controls only.
/// It must NEVER touch harakat, tatweel or letter forms - the source licences
/// require diacritics and orthography to be preserved verbatim, so folding for
/// search happens in a separate column (see [normalizeForSearch]).
String sanitizeSourceText(String input) =>
    input.replaceAll(_sourceInvisibles, '').trim();

/// Collapses whitespace without altering characters. For display and logging.
String collapseWhitespace(String input) =>
    input.replaceAll(_whitespace, ' ').trim();

/// Word-boundary-aware truncation for snippets. Never cuts mid-word and never
/// leaves a dangling separator.
String truncate(String input, int maxChars) {
  final text = collapseWhitespace(input);
  if (text.length <= maxChars) return text;
  final cut = text.substring(0, maxChars);
  final lastSpace = cut.lastIndexOf(' ');
  final kept = lastSpace > maxChars * 0.6 ? cut.substring(0, lastSpace) : cut;
  return '${kept.trimRight()}\u{2026}';
}
