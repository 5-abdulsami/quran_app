import 'package:meta/meta.dart';

import '../text/normalize.dart';
import '../text/roman_urdu.dart';
import '../text/spelling.dart';
import 'glossary.dart';
import 'lexical_terms.dart';
import 'names.dart';

/// Which texts a question asks for by name ("sahih hadith about…", "verse
/// about…").
enum AskedFor { anything, verses, hadith }

/// A question as the search understands it: its subject without the words
/// around it, typos fixed, with what the texts call the same things.
@immutable
class Question {
  const Question._({
    required this.text,
    required this.terms,
    required this.askedFor,
    required this.corrected,
  });

  /// Reads [raw]. Typos are fixed against [spelling], the words of the texts
  /// themselves; a word [isRealWord] knows is left as typed.
  factory Question.read(
    String raw, {
    SpellingCorrector? spelling,
    bool Function(String word)? isRealWord,
  }) {
    final folded = _fold(raw);
    final askedFor = _hadithWords.hasMatch(folded)
        ? AskedFor.hadith
        : _verseWords.hasMatch(folded)
        ? AskedFor.verses
        : AskedFor.anything;

    var changed = false;
    final words = <String>[];
    for (final word in folded.split(' ')) {
      final fix =
          spelling == null ||
              word.length < 4 ||
              hasArabicScript(word) ||
              _known.contains(word) ||
              (isRealWord?.call(word) ?? false)
          ? null
          : spelling.correct(word);
      changed |= fix != null;
      words.add(fix ?? word);
    }
    final fixed = words.join(' ');

    // "what does islam say about tattoos" is about tattoos.
    var subject = fixed;
    for (final frame in _frames) {
      subject = subject.replaceAll(frame, ' ');
    }
    subject = collapseWhitespace(subject);
    if (lexicalTerms(subject).isEmpty && _meanings(subject).isEmpty) {
      subject = fixed;
    }

    final added = {..._meanings(fixed), ...namesIn(fixed)}
      ..removeWhere((a) => subject.contains(a.toLowerCase()));
    final terms = <String, double>{};
    void weigh(Iterable<String> all, double weight) {
      for (final t in all) {
        if ((terms[t] ?? 0) < weight) terms[t] = weight;
      }
    }

    weigh(
      lexicalTerms(
        [
          for (final word in subject.split(' '))
            if (!romanUrduFillers.contains(word)) word,
        ].join(' '),
      ),
      1,
    );
    for (final a in added) {
      weigh(lexicalTerms(a), _addedWeight);
    }
    for (final word in subject.split(' ')) {
      for (final form in romanUrduForms(word) ?? const <String>[]) {
        weigh(lexicalTerms(form), _addedWeight);
      }
    }

    // Folding is for comparing words; the model reads Urdu and Arabic
    // best as they are written.
    final written = hasArabicScript(raw) ? collapseWhitespace(raw) : subject;
    return Question._(
      text: added.isEmpty ? written : '$written (${added.join(', ')})',
      terms: terms,
      askedFor: askedFor,
      corrected: changed ? fixed : null,
    );
  }

  /// What the encoder reads.
  final String text;

  /// The word index's terms to look for, with how much each counts (0..1):
  /// the reader's own words fully, added ones less.
  final Map<String, double> terms;

  final AskedFor askedFor;

  /// The question with its typos fixed; null when it had none.
  final String? corrected;

  static const _addedWeight = 0.6;
}

/// Lower case, punctuation to spaces, as the glossary and names are compared.
String _fold(String text) => collapseWhitespace(
  normalizeForSearch(
    // "don't" is one word.
    text.replaceAll(RegExp("['’`]"), ''),
  ).replaceAll(':', ' '),
);

final _hadithWords = RegExp(
  r'\b(?:hadiths?|hadees|hadis|ahadith|ahadees|bukhari|sahih muslim|sunnah)\b|'
  '${_anyOf(const ['حدیث', 'احادیث', 'سنت'])}',
);

/// Asking for verses, not just naming the Quran: "reward of reciting quran"
/// is most likely about a hadith.
final _verseWords = RegExp(
  r'\b(?:ayah|ayats?|ayaat|verses?)\b|'
  r'\b(?:does|did|in|from|according to) (?:the )?(?:holy )?quran\b|'
  r'\bquran (?:says?|mentions?|about|mein|main)\b|'
  '${_anyOf(const ['آیت', 'آیات', 'قرآن میں'])}',
);

String _anyOf(List<String> words) => words.map(normalizeForSearch).join('|');

/// Words around a question's subject.
final _frames = [
  r'\b(?:sahih |authentic )?(?:hadiths?|hadees|ahadith|verses?|ayah|ayat|quran|bukhari|sahih muslim) (?:about|on|regarding|for|of|related to|in which|where|that says?)\b',
  r'\b(?:what |anything )?(?:does|did|do|has|is) (?:the )?(?:prophet|muhammad|allah|islam|quran|hadith|rasulullah|messenger)(?: muhammad| pbuh| saws?)? (?:say|says|said|teach|mention|mentioned)(?: about| on| regarding)?\b',
  r'\b(?:islamic )?(?:rulings?|views?|fatwa) (?:on|of|about|regarding)\b',
  r'\b(?:in|according to) (?:islam|the quran|quran|hadith|bukhari|sahih muslim|shariah?)\b',
  r'\b(?:is it|can i|can we|can you|should i|should we|am i|may i)\b',
  r'\b(?:allowed|permissible|halal or haram|haram or halal|is haram|is halal|jaiz)\b',
  r'\b(?:tell me|show me|give me|i want|looking for|please|sahih|authentic|hadiths?|hadees|bukhari)\b',
  r'\b(?:kaise karen|kaise kare|kaisay|ke bare mein|ke baray mein|ka hukam|ka hukum|ke mutaliq|kya hai|karna|bolna)\b',
].map(RegExp.new).toList();

final Map<String, String> _glossary = {
  for (final (phrases, meaning) in glossary)
    for (final phrase in phrases) _fold(phrase): meaning,
};
final int _longestPhrase = _glossary.keys
    .map((p) => p.split(' ').length)
    .reduce((a, b) => a > b ? a : b);

/// What the glossary adds to [text]; a longer phrase wins over its words.
Set<String> _meanings(String text) {
  final words = text.split(' ');
  final found = <String>{};
  for (var i = 0; i < words.length;) {
    var matched = 0;
    for (var n = _longestPhrase; n > 0 && matched == 0; n--) {
      if (i + n > words.length) continue;
      if (_glossary[words.sublist(i, i + n).join(' ')] case final meaning?) {
        found.add(meaning);
        matched = n;
      }
    }
    i += matched > 0 ? matched : 1;
  }
  return found;
}

/// Words that are not typos though the texts do not use them.
final Set<String> _known = {
  for (final phrase in _glossary.keys) ...phrase.split(' '),
  ...nameAliases,
  ...'islam islamic muslim prophet hadith hadees ahadith quran bukhari sahih '
          'allowed haram halal haircut pbuh surah ayat ayah about karen karna '
          'karne kaise kaisay bolna wala wale hukam hukum jaiz mein hain'
      .split(' '),
};
