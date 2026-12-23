// When Fajr begins, worked out on the device. Pure Dart.

import 'dart:math' as math;

import '../models/place.dart';

/// Works out Fajr at [place].
class FajrCalculator {
  const FajrCalculator(this.place);

  final Place place;

  /// How far the sun is below the horizon when Fajr begins: the angle of the
  /// University of Islamic Sciences, Karachi, and the Muslim World League.
  static const _dawn = 18.0;

  /// The sun at sunrise and sunset is this far below the horizon
  /// (refraction, and half its own width).
  static const _horizon = 0.833;

  /// Nearer the poles the sun may not rise or set at all: those days use
  /// this latitude's.
  static const _maxLatitude = 60.0;

  /// Fajr on [day]'s date at [place], to the minute, in local time.
  DateTime on(DateTime day) {
    final lat = place.lat;
    final rise =
        _hour(day, lat, _horizon) ??
        _hour(day, lat.clamp(-_maxLatitude, _maxLatitude), _horizon)!;
    final set =
        _hour(day, lat, _horizon, evening: true) ??
        _hour(
          day,
          lat.clamp(-_maxLatitude, _maxLatitude),
          _horizon,
          evening: true,
        )!;
    // Where the night never gets dark enough (or barely does), Fajr is a
    // part of the night before sunrise: angle / 60 of it.
    final night = 24 - (set - rise);
    final earliest = rise - night * _dawn / 60;
    final dawn = _hour(day, lat, _dawn);
    final hours = dawn == null || dawn < earliest ? earliest : dawn;
    return DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).add(Duration(minutes: (hours * 60).round())).toLocal();
  }

  /// When the sun is [angle] degrees below the horizon, in hours from 0:00
  /// UTC of [day] (negative: the evening before, in UTC). Null if it never
  /// is that day.
  double? _hour(
    DateTime day,
    double latitude,
    double angle, {
    bool evening = false,
  }) {
    final midnight = DateTime.utc(day.year, day.month, day.day);
    // Days from noon UTC, 1 January 2000.
    final days =
        midnight.difference(DateTime.utc(2000, 1, 1, 12)).inMinutes / 1440;
    final zone = place.lng / 15;
    // The sun moves a little in the course of the day: start near the
    // answer, then work it out again from the answer.
    double? hour = (evening ? 18.0 : 6.0) - zone;
    for (var i = 0; i < 3 && hour != null; i++) {
      final sun = _sun(days + hour / 24);
      final noon = 12 - zone - sun.equationOfTime;
      final cosine =
          (-_sin(angle) - _sin(latitude) * _sin(sun.declination)) /
          (_cos(latitude) * _cos(sun.declination));
      if (cosine.abs() > 1) {
        hour = null;
      } else {
        final offset = math.acos(cosine) * 180 / math.pi / 15;
        hour = evening ? noon + offset : noon - offset;
      }
    }
    return hour;
  }

  /// The sun's place in the sky (the US Naval Observatory's approximation,
  /// good to about a minute of arc). The equation of time is in hours.
  static ({double declination, double equationOfTime}) _sun(double days) {
    final anomaly = 357.529 + 0.98560028 * days;
    final mean = 280.459 + 0.98564736 * days;
    final longitude = mean + 1.915 * _sin(anomaly) + 0.020 * _sin(2 * anomaly);
    final tilt = 23.439 - 0.00000036 * days;
    final ascension =
        math.atan2(_cos(tilt) * _sin(longitude), _cos(longitude)) *
        180 /
        math.pi;
    // Both angles go round; their difference is small, either side of 0.
    final difference = (mean - ascension + 180) % 360 - 180;
    return (
      declination: math.asin(_sin(tilt) * _sin(longitude)) * 180 / math.pi,
      equationOfTime: difference / 15,
    );
  }

  static double _sin(double degrees) => math.sin(degrees * math.pi / 180);
  static double _cos(double degrees) => math.cos(degrees * math.pi / 180);
}

/// Fajr for every date of the year, as minutes after local midnight.
///
/// Fajr on a date is the same from one year to the next to within a minute
/// or two, so the phone's alarm can follow it from this alone, however long
/// the app stays closed.
class FajrTable {
  FajrTable._(this.minutes);

  /// The coming year from [from]: each date's next occurrence, so that
  /// changes to the clocks fall where they next will.
  factory FajrTable.from(FajrCalculator calculator, DateTime from) {
    final today = DateTime(from.year, from.month, from.day);
    return FajrTable._([
      for (var i = 0; i < length; i++)
        () {
          final date = DateTime(_leapYear, 1, 1 + i);
          var day = DateTime(today.year, date.month, date.day);
          if (day.isBefore(today)) {
            day = DateTime(today.year + 1, date.month, date.day);
          }
          final fajr = calculator.on(day);
          final midnight = DateTime(day.year, day.month, day.day);
          // In the far north it can come before midnight: ring at midnight.
          return fajr.isBefore(midnight) ? 0 : fajr.hour * 60 + fajr.minute;
        }(),
    ]);
  }

  static const _leapYear = 2024;
  static const length = 366;

  /// By [indexOf].
  final List<int> minutes;

  /// A date's place in the table, counted as in a leap year (29 February
  /// always has one). The Android side counts the same way.
  static int indexOf(DateTime day) => DateTime.utc(
    _leapYear,
    day.month,
    day.day,
  ).difference(DateTime.utc(_leapYear)).inDays;

  int on(DateTime day) => minutes[indexOf(day)];
}
