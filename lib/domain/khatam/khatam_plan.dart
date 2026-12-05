import 'package:meta/meta.dart';

import '../../core/quran/references.dart';

/// One day's reading in a [KhatamPlan]: whole mushaf pages.
@immutable
class KhatamPortion {
  const KhatamPortion({
    required this.index,
    required this.fromPage,
    required this.toPage,
  });

  /// 0-based: day `index + 1` of the plan.
  final int index;
  final int fromPage;
  final int toPage;

  int get day => index + 1;
  int get pageCount => toPage - fromPage + 1;

  @override
  bool operator ==(Object other) =>
      other is KhatamPortion &&
      other.index == index &&
      other.fromPage == fromPage &&
      other.toPage == toPage;

  @override
  int get hashCode => Object.hash(index, fromPage, toPage);

  @override
  String toString() => 'KhatamPortion(day $day, pages $fromPage-$toPage)';
}

/// How a plan stands against its calendar.
sealed class KhatamPace {
  const KhatamPace();
}

final class KhatamOnTrack extends KhatamPace {
  const KhatamOnTrack();
}

final class KhatamBehind extends KhatamPace {
  const KhatamBehind(this.days);
  final int days;
}

final class KhatamAhead extends KhatamPace {
  const KhatamAhead(this.days);
  final int days;
}

/// Reading the whole Quran in [days] days from [start]: the 604 mushaf
/// pages split into [days] near-equal daily readings, each ticked off when
/// read. Immutable; persisted by `KhatamRepository`.
@immutable
class KhatamPlan {
  KhatamPlan({
    required DateTime start,
    required this.days,
    Set<int> done = const {},
  }) : start = DateTime(start.year, start.month, start.day),
       done = Set.unmodifiable(done.where((i) => i >= 0 && i < days)),
       assert(days >= minDays && days <= maxDays, 'days out of range');

  static const int minDays = 1;

  /// At least one page a day.
  static const int maxDays = 365;
  static const int defaultDays = 30;

  /// Offered as one-tap choices when planning.
  static const List<int> presets = [7, 10, 15, 20, 30, 60];

  /// The first day, at midnight.
  final DateTime start;
  final int days;

  /// Indices of the readings ticked off.
  final Set<int> done;

  /// Day `index + 1`'s pages: the split never leaves a page out or reads one
  /// twice, and readings differ by at most one page.
  KhatamPortion portion(int index) {
    RangeError.checkValueInInterval(index, 0, days - 1, 'index');
    return KhatamPortion(
      index: index,
      fromPage: index * mushafPageCount ~/ days + 1,
      toPage: (index + 1) * mushafPageCount ~/ days,
    );
  }

  List<KhatamPortion> get portions => [
    for (var i = 0; i < days; i++) portion(i),
  ];

  double get pagesPerDay => mushafPageCount / days;

  int get completed => done.length;
  bool get finished => completed == days;
  double get progress => completed / days;

  /// The first reading not yet ticked off; null once finished.
  KhatamPortion? get next {
    for (var i = 0; i < days; i++) {
      if (!done.contains(i)) return portion(i);
    }
    return null;
  }

  /// The calendar date of day `index + 1`.
  DateTime dateOf(int index) =>
      DateTime(start.year, start.month, start.day + index);

  DateTime get end => dateOf(days - 1);

  /// Which day of the plan [today] is, 1-based, within 1..[days].
  int dayOn(DateTime today) => (_daysBetween(start, today) + 1).clamp(1, days);

  /// Readings done against those due by the end of [today].
  KhatamPace paceOn(DateTime today) {
    final due = (_daysBetween(start, today) + 1).clamp(0, days);
    final diff = completed - due;
    // Today's reading still has today: not behind until tomorrow.
    if (diff == 0 || diff == -1 && !finished) return const KhatamOnTrack();
    return diff < 0 ? KhatamBehind(-diff - 1) : KhatamAhead(diff);
  }

  KhatamPlan copyWith({Set<int>? done}) =>
      KhatamPlan(start: start, days: days, done: done ?? this.done);

  KhatamPlan toggled(int index) => copyWith(
    done: done.contains(index) ? ({...done}..remove(index)) : {...done, index},
  );

  Map<String, Object> toJson() => {
    'start':
        '${start.year.toString().padLeft(4, '0')}-'
        '${start.month.toString().padLeft(2, '0')}-'
        '${start.day.toString().padLeft(2, '0')}',
    'days': days,
    'done': (done.toList()..sort()),
  };

  /// Null for anything malformed.
  static KhatamPlan? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = DateTime.tryParse('${json['start']}');
    final days = json['days'];
    final done = json['done'];
    if (start == null ||
        days is! int ||
        days < minDays ||
        days > maxDays ||
        done is! List) {
      return null;
    }
    return KhatamPlan(
      start: start,
      days: days,
      done: {...done.whereType<int>()},
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KhatamPlan &&
      other.start == start &&
      other.days == days &&
      other.done.length == done.length &&
      other.done.containsAll(done);

  @override
  int get hashCode => Object.hash(start, days, Object.hashAllUnordered(done));
}

/// Whole calendar days from [a] to [b], ignoring the time of day and
/// daylight-saving shifts.
int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
