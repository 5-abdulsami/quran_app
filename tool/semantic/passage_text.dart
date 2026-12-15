// How a verse or hadith is cut into the passages smart search embeds.

/// A short ayah ("By the dawn", "Alif Lam Mim") says too little on its own
/// and would match every question, so it is read with its neighbours in the
/// surah until it has [_minWords]; the result still points at the ayah.
String verseWithContext(
  List<({String key, int surah, String text})> verses,
  int i,
) {
  int words(int at) => _split(verses[at].text).length;
  final surah = verses[i].surah;
  var before = i, after = i, count = words(i);
  while (count < _minWords) {
    var grew = false;
    if (after + 1 < verses.length && verses[after + 1].surah == surah) {
      count += words(++after);
      grew = true;
    }
    if (count < _minWords && before > 0 && verses[before - 1].surah == surah) {
      count += words(--before);
      grew = true;
    }
    if (!grew) break;
  }
  return [for (var k = before; k <= after; k++) verses[k].text].join(' ');
}

const _minWords = 16;

/// [text] in parts of about [_chunkWords] words, each starting with the last
/// [_overlapWords] of the one before, so a detail late in a long hadith is
/// found as easily as its opening.
List<String> chunks(String text) {
  final words = _split(text);
  if (words.isEmpty) return const [];
  if (words.length <= _chunkWords * 1.4) return [words.join(' ')];
  final out = <String>[];
  for (var start = 0; ; start += _chunkWords - _overlapWords) {
    final rest = words.length - start;
    // The last part takes a short remainder with it.
    final end = rest <= _chunkWords * 1.4 ? words.length : start + _chunkWords;
    out.add(words.sublist(start, end).join(' '));
    if (end == words.length) return out;
  }
}

const _chunkWords = 120;
const _overlapWords = 25;

List<String> _split(String text) =>
    text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// An English hadith without who passed it on: the narrators are not what a
/// question is about, and their names drown the subject of a short hadith.
String withoutEnglishChain(String text) {
  var t = text.trim();
  t = t.replaceFirst(_narrated, '');
  // "X reported on the authority of Y that Allah's Messenger ... said:"
  final reported = _reported.firstMatch(t);
  if (reported != null && reported.end < t.length) {
    t = t.substring(reported.end);
  }
  return t.replaceAll(_blessing, '').trim();
}

final _narrated = RegExp(r'^Narrated\s[^:\n]{1,160}:\s*(?:that\s+)?');

final _reported = RegExp(
  r'^(?:(?:It (?:is|was|has been) (?:narrated|reported|transmitted)|This '
  r'(?:hadith|tradition)[^.:]{0,40})[^.:"]{0,200}?\bthat\b|'
  r'[^.:]{2,160}?\b(?:reported|narrated|said)\b(?:\s+(?:on the authority of|from)\b[^:]{0,160}?)?'
  r"(?:\s*(?:that\b|:|(?=(?:that )?(?:Allah's|the) (?:Messenger|Apostle|Prophet)))))\s*",
);

final _blessing = RegExp(
  r'\(\s*(?:may (?:peace|allah)[^)]{0,60}|peace[^)]{0,40}|allah be pleased[^)]{0,30}|ﷺ|pbuh)\)\s*|ﷺ',
  caseSensitive: false,
);

/// Whether what is left of a hadith only says it has another chain.
bool isChainOnly(String english) =>
    english.length < 320 && _chainOnly.hasMatch(english);

final _chainOnly = RegExp(
  r'(?:same|another|different|other|above|similar|like this)[^.]{0,60}'
  r'(?:chains? of (?:transmi|narrat)|transmitters|narrators)|'
  r'^(?:This hadith|A hadith like this|The above hadith)',
  caseSensitive: false,
);

/// An Urdu hadith from where the narration itself begins: the first mention
/// of the Prophet ﷺ after the chain, or the end of its last "narrated to us".
String withoutUrduChain(String text) {
  final t = text.trim();
  final head = t.length > _chainReach ? t.substring(0, _chainReach) : t;
  final links = _urduLink.allMatches(head).toList();
  if (links.isEmpty) return t;
  final prophet = _urduProphet.firstMatch(head);
  var cut = links.last.end;
  if (prophet != null && prophet.start < cut) cut = prophet.start;
  // Never throw most of a hadith away on a guess.
  return t.length - cut < 40 ? t : t.substring(cut).trim();
}

const _chainReach = 700;

final _urduLink = RegExp(
  'بیان کیا کہ|بیان کیا،?|خبر دی کہ|خبر دی،?|حدیث بیان کی،?|'
  'حدیث سنائی،?|روایت کی کہ|روایت کی،?|روایت ہے،?( کہ)?',
);
final _urduProphet = RegExp(
  'رسول ?اللہ|رسو ل اللہ|نبی کریم|نبی اکرم|نبی ﷺ|آپ ﷺ',
);
