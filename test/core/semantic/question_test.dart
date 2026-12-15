import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/semantic/lexical_terms.dart';
import 'package:quran_app/core/semantic/question.dart';
import 'package:quran_app/core/text/spelling.dart';

void main() {
  group('lexicalTerms', () {
    test('meets the forms of a word at one stem', () {
      String stem(String w) => lexicalTerms(w).single;
      expect(stem('drinking'), stem('drinks'));
      expect(stem('shaving'), stem('shave'));
      expect(stem('cutting'), stem('cut'));
      expect(stem('prayers'), stem('prayed'));
      expect(stem('killing'), stem('kill'));
      expect(stem('الصبر'), stem('صبر'));
    });

    test('leaves linking words out', () {
      expect(lexicalTerms('what is the reward of it'), ['reward']);
      expect(lexicalTerms('یہ نماز کے بارے میں ہے'), contains('نماز'));
    });
  });

  group('Question', () {
    test('keeps the subject, not the words around it', () {
      expect(
        Question.read('What does Islam say about tattoos?').text,
        startsWith('tattoos'),
      );
      expect(
        Question.read('sahih hadith about trimming hair').text,
        'trimming hair',
      );
      // Nothing left without them: the question stays as it is.
      expect(Question.read('hadith').text, 'hadith');
    });

    test('notices which texts are asked for', () {
      expect(Question.read('hadith about trust').askedFor, AskedFor.hadith);
      expect(Question.read('ayat about trust').askedFor, AskedFor.verses);
      expect(Question.read('جھوٹ کے بارے میں حدیث').askedFor, AskedFor.hadith);
      expect(Question.read('rights of a muslim').askedFor, AskedFor.anything);
    });

    test('adds what the texts call it', () {
      expect(Question.read('gheebat').text, contains('backbiting'));
      expect(Question.read('is fade haircut allowed').text, contains('Qaza'));
      expect(Question.read('who killed jalut').text, contains('Goliath'));
      final question = Question.read('sood ka gunah');
      expect(question.terms.keys, containsAll(lexicalTerms('usury sin')));
      expect(question.terms[lexicalTerms('usury').single], lessThan(1));
    });

    test('fixes typos only in words nobody knows', () {
      final spelling = SpellingCorrector({'patience': 40, 'hardship': 9});
      Question read(String q) =>
          Question.read(q, spelling: spelling, isRealWord: {'music'}.contains);
      expect(read('pateince in hardshp').corrected, 'patience in hardship');
      expect(read('patience').corrected, isNull);
      expect(read('music').corrected, isNull, reason: 'a real word');
      expect(read('namaz').corrected, isNull, reason: 'the glossary knows it');
    });
  });
}
