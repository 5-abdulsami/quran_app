import '../text/normalize.dart';

/// The index terms of [text]: folded as search folds text, split into words,
/// without the commonest linking words, each reduced to a stem. The word
/// index in the smart search pack is built with this same function
/// (tool/semantic/prepare_passages.dart), so a question and the texts always
/// agree; change it only together with a new pack.
List<String> lexicalTerms(String text) => [
  for (final word in lexicalWords(text)) lexicalStem(word),
];

/// [text]'s words before stemming, linking words left out.
Iterable<String> lexicalWords(String text) => normalizeForSearch(text)
    .replaceAll(':', ' ')
    .split(' ')
    .where((w) => w.length > 1 && !_stopWords.contains(w));

/// A light stem: "drinking" and "drinks" become "drink", "prayers" and
/// "prayed" "pray". Arabic-script words only lose the article "ال".
String lexicalStem(String word) {
  if (hasArabicScript(word)) {
    return word.length > 4 && word.startsWith('ال') ? word.substring(2) : word;
  }
  var w = _irregular[word] ?? word;
  if (w.length > 4 && w.endsWith('ies')) {
    return '${w.substring(0, w.length - 3)}y';
  }
  if (w.length > 5 && w.endsWith('sses')) return w.substring(0, w.length - 2);
  if (w.length > 3 &&
      w.endsWith('s') &&
      !w.endsWith('ss') &&
      !w.endsWith('us')) {
    w = w.substring(0, w.length - 1);
  }
  for (final ending in const ['ingly', 'edly', 'ing', 'ed', 'er', 'ly']) {
    if (w.length - ending.length >= 3 && w.endsWith(ending)) {
      w = w.substring(0, w.length - ending.length);
      // "cutting" → "cutt" → "cut"; "kill" and "pass" stay.
      if (w.length > 3 &&
          w[w.length - 1] == w[w.length - 2] &&
          !'lsz'.contains(w[w.length - 1])) {
        w = w.substring(0, w.length - 1);
      }
      break;
    }
  }
  // "shave" and "shaving" meet at "shav".
  return w.length > 3 && w.endsWith('e') ? w.substring(0, w.length - 1) : w;
}

/// Plurals no ending tells.
const _irregular = {
  'wives': 'wife',
  'wifes': 'wife',
  'women': 'woman',
  'men': 'man',
  'children': 'child',
  'feet': 'foot',
  'teeth': 'tooth',
  'lives': 'life',
  'thieves': 'thief',
  'neighbor': 'neighbour',
  'neighbors': 'neighbour',
};

/// Words that say nothing about a passage's subject.
final Set<String> _stopWords = {
  // English
  ...'the an and or of in on to for with by from at as is are was were be '
          'been being am do does did done has have had having it its this '
          'that these those he him his she her hers they them their you your '
          'yours we us our my me mine who whom whose which what when where '
          'why how if then than so but not no nor can could will would shall '
          'should may might must there here about into upon unto out up down '
          'over under again also just only very any some all each every other '
          'such same own too because while until before after during between '
          'both few more most said say says saying told tell asked ask '
          'replied narrated reported let get got go went came come one '
          'allah apostle messenger prophet peace ibn bin abu'
      .split(' '),
  // Urdu
  for (final w
      in 'کا کی کے کو نے سے میں پر اور یہ وہ اس ان ہے ہیں تھا تھی تھے ہو ہوا '
              'ہوئی ہوئے گا گی گے کہ تو بھی ہی جو جب تک پھر کر کیا کرو کرتے کرتا '
              'رہا رہے رہی گیا گئے گئی دیا دی دیے لیے لئے ایک آپ ہم تم میرے '
              'تمہارے اپنے اپنی اپنا ہمارے نہیں نہ یا کوئی کچھ کسی جس جن والے '
              'والا والی ساتھ بعد پاس طرف فرمایا کہا بیان رسول نبی صلی اللہ '
              'علیہ وسلم رضی عنہ عنہا عنہما حضرت ابن بن ابو ابی انہوں انہیں '
              'عرض پوچھا بات'
          .split(' '))
    normalizeForSearch(w),
};
