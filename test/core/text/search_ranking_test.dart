import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/text/search_ranking.dart';
import 'package:quran_app/core/text/search_terms.dart';

void main() {
  MatchRank rank(String text, String query) =>
      rankMatch(text, query, searchTermsFor(query));

  test('the exact phrase ranks first', () {
    final phrase = rank('be patient and pray', 'patient and pray');
    final scattered = rank('pray and be patient', 'patient and pray');
    expect(phrase.tier, 0);
    expect(phrase.compareTo(scattered), lessThan(0));
  });

  test('whole words rank before words that only start with the term', () {
    final whole = rank('they pray at night', 'pray');
    final partial = rank('their prayers at night', 'pray');
    expect(whole.tier, 1);
    expect(partial.tier, 2);
    expect(whole.compareTo(partial), lessThan(0));
  });

  test('terms closer together rank higher', () {
    final close = rank('mercy and patience', 'mercy patience');
    final far = rank(
      'mercy is near to those who have patience',
      'mercy patience',
    );
    expect(close.compareTo(far), lessThan(0));
  });
}
