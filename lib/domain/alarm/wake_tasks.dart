// The rules of the tasks that turn the alarm off. Pure Dart: their screens
// are in features/alarm/tasks.

import 'dart:math' as math;

import '../../core/text/normalize.dart';

/// Checks a typed phrase. Capitals, punctuation, spacing and vowel marks do
/// not count as mistakes.
class PhraseCheck {
  PhraseCheck(this.phrase) : _wanted = normalizeForSearch(phrase);

  final String phrase;
  final String _wanted;

  /// No mistake so far.
  bool isOnTrack(String typed) => _wanted.startsWith(normalizeForSearch(typed));

  /// How much of [phrase], from its start, [typed] has right.
  int matched(String typed) {
    var right = normalizeForSearch(typed);
    while (!_wanted.startsWith(right)) {
      right = right.substring(0, right.length - 1).trimRight();
    }
    var end = 0;
    for (var i = 1; i <= phrase.length; i++) {
      if (normalizeForSearch(phrase.substring(0, i)) == right) end = i;
    }
    return right.isEmpty ? 0 : end;
  }

  bool isComplete(String typed) => normalizeForSearch(typed) == _wanted;
}

/// Counts shakes from the phone's accelerometer.
class ShakeCounter {
  ShakeCounter({this.target = 20});

  final int target;
  int count = 0;
  DateTime? _last;

  static const _gravity = 9.81;

  /// How much harder than gravity alone the phone must be moved (m/s²).
  static const _force = 8.0;

  /// One swing of the arm gives several readings: they are one shake.
  static const _gap = Duration(milliseconds: 250);

  bool get isDone => count >= target;

  /// Takes a reading. True when it is a new shake.
  bool add(double x, double y, double z, DateTime at) {
    if (isDone) return false;
    final force = (math.sqrt(x * x + y * y + z * z) - _gravity).abs();
    final last = _last;
    if (force < _force || (last != null && at.difference(last) < _gap)) {
      return false;
    }
    _last = at;
    count++;
    return true;
  }
}

/// The words of a verse, to be tapped in order.
class WordOrder {
  WordOrder(this.words, math.Random random)
    : assert(words.length > 1),
      shuffled = _shuffle(words.length, random);

  final List<String> words;

  /// The words' places in the verse, in the order they are shown.
  final List<int> shuffled;

  final _tapped = <int>{};

  /// How many words are in place, from the first.
  int get placed => _tapped.length;

  bool get isDone => placed == words.length;

  bool isTapped(int word) => _tapped.contains(word);

  /// Taps [word]. False when another word comes next; of two words alike,
  /// either will do.
  bool tap(int word) {
    if (isDone || isTapped(word) || words[word] != words[placed]) return false;
    _tapped.add(word);
    return true;
  }

  /// Any order but the right one.
  static List<int> _shuffle(int length, math.Random random) {
    final right = [for (var i = 0; i < length; i++) i];
    final order = [...right]..shuffle(random);
    final isRight = right.every((i) => order[i] == i);
    return isRight ? order.reversed.toList() : order;
  }
}
