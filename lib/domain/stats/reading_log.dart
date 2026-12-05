import 'package:meta/meta.dart';

/// How long the Quran was read on each day: the reader and the mushaf open,
/// with the app in front. Kept by `ReadingLogRepository`.
@immutable
class ReadingLog {
  ReadingLog({Map<String, int> seconds = const {}, this.khatams = 0})
    : seconds = Map.unmodifiable(seconds);

  static final empty = ReadingLog();

  /// A day counts towards the streak from this much reading (or a Khatam
  /// reading ticked off).
  static const activeSeconds = 60;

  /// Days kept: a little over a year.
  static const keptDays = 400;

  /// Seconds read, by day ("2026-01-05").
  final Map<String, int> seconds;

  /// Khatams completed with the planner.
  final int khatams;

  static String keyOf(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  int secondsOn(DateTime day) => seconds[keyOf(day)] ?? 0;
  bool readOn(DateTime day) => secondsOn(day) >= activeSeconds;

  /// [extra] more seconds on [day], dropping days older than [keptDays].
  ReadingLog add(DateTime day, int extra) {
    if (extra <= 0) return this;
    final key = keyOf(day);
    final oldest = keyOf(
      DateTime(day.year, day.month, day.day - keptDays),
    );
    return ReadingLog(
      seconds: {
        for (final MapEntry(:key, :value) in seconds.entries)
          if (key.compareTo(oldest) > 0) key: value,
        key: (seconds[key] ?? 0) + extra,
      },
      khatams: khatams,
    );
  }

  /// [day] counted as a day read, however briefly the reader was open.
  ReadingLog markRead(DateTime day) {
    final short = activeSeconds - secondsOn(day);
    return short > 0 ? add(day, short) : this;
  }

  ReadingLog withKhatams(int count) =>
      ReadingLog(seconds: seconds, khatams: count < 0 ? 0 : count);

  /// Days read in a row up to [today]. Today not read yet does not break
  /// it: the streak still stands until today is over.
  int streakOn(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!readOn(day)) day = DateTime(day.year, day.month, day.day - 1);
    var streak = 0;
    while (readOn(day)) {
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }

  /// The longest run of days read.
  int get bestStreak {
    final days = [
      for (final MapEntry(:key, :value) in seconds.entries)
        if (value >= activeSeconds) DateTime.parse(key),
    ]..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      final next = previous == null
          ? null
          : DateTime(previous.year, previous.month, previous.day + 1);
      run = next != null && next == day ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  int get daysRead => seconds.values.where((s) => s >= activeSeconds).length;

  /// Seconds read on each of the 7 days ending [today], oldest first.
  List<int> week(DateTime today) => [
    for (var i = 6; i >= 0; i--)
      secondsOn(DateTime(today.year, today.month, today.day - i)),
  ];

  bool get isEmpty => seconds.isEmpty && khatams == 0;

  Map<String, Object> toJson() => {'seconds': seconds, 'khatams': khatams};

  /// Empty for anything malformed.
  static ReadingLog fromJson(Object? json) {
    if (json is! Map) return empty;
    final seconds = json['seconds'];
    final khatams = json['khatams'];
    return ReadingLog(
      seconds: seconds is Map
          ? {
              for (final MapEntry(:key, :value) in seconds.entries)
                if (key is String &&
                    DateTime.tryParse(key) != null &&
                    value is int &&
                    value > 0)
                  key: value,
            }
          : const {},
      khatams: khatams is int && khatams > 0 ? khatams : 0,
    );
  }
}
