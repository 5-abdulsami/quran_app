import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/quran/references.dart';
import 'package:quran_app/domain/khatam/khatam_plan.dart';

void main() {
  final jan1 = DateTime(2026, 1, 1);

  group('the split', () {
    test('every length reads each page once, in order, evenly', () {
      for (var days = KhatamPlan.minDays; days <= KhatamPlan.maxDays; days++) {
        final portions = KhatamPlan(start: jan1, days: days).portions;
        expect(portions, hasLength(days));
        expect(portions.first.fromPage, 1);
        expect(portions.last.toPage, mushafPageCount);
        for (var i = 1; i < portions.length; i++) {
          expect(portions[i].fromPage, portions[i - 1].toPage + 1);
        }
        final sizes = portions.map((p) => p.pageCount);
        expect(sizes.reduce((a, b) => a < b ? a : b), greaterThanOrEqualTo(1));
        expect(
          sizes.reduce((a, b) => a > b ? a : b) -
              sizes.reduce((a, b) => a < b ? a : b),
          lessThanOrEqualTo(1),
          reason: '$days days',
        );
      }
    });

    test('30 days: about 20 pages a day, a juz each', () {
      final plan = KhatamPlan(start: jan1, days: 30);
      expect(
        plan.portion(0),
        const KhatamPortion(index: 0, fromPage: 1, toPage: 20),
      );
      expect(plan.portion(29).toPage, 604);
      expect(plan.end, DateTime(2026, 1, 30));
    });
  });

  group('progress', () {
    test('the next reading is the first not ticked off', () {
      final plan = KhatamPlan(start: jan1, days: 10, done: {0, 1, 3});
      expect(plan.next?.index, 2);
      expect(plan.completed, 3);
      expect(plan.toggled(2).next?.index, 4);
      expect(plan.toggled(0).next?.index, 0);
    });

    test('all ticked off is finished', () {
      final plan = KhatamPlan(start: jan1, days: 2, done: {0, 1});
      expect(plan.finished, isTrue);
      expect(plan.next, isNull);
      expect(plan.progress, 1);
    });

    test('pace: today still has today', () {
      KhatamPace pace(int done, DateTime today) => KhatamPlan(
        start: jan1,
        days: 30,
        done: {for (var i = 0; i < done; i++) i},
      ).paceOn(today);

      expect(pace(0, jan1), isA<KhatamOnTrack>());
      expect(pace(1, jan1), isA<KhatamOnTrack>());
      expect(
        pace(3, jan1),
        isA<KhatamAhead>().having((p) => p.days, 'days', 2),
      );
      expect(
        pace(0, DateTime(2026, 1, 2)),
        isA<KhatamBehind>().having((p) => p.days, 'days', 1),
      );
      expect(
        pace(2, DateTime(2026, 1, 5, 23, 59)),
        isA<KhatamBehind>().having((p) => p.days, 'days', 2),
      );
      expect(plan30(jan1).dayOn(DateTime(2026, 3, 1)), 30);
    });
  });

  group('saved form', () {
    test('round trip', () {
      final plan = KhatamPlan(
        start: DateTime(2026, 3, 1, 15),
        days: 20,
        done: {4, 0},
      );
      final again = KhatamPlan.fromJson(plan.toJson());
      expect(again, plan);
      expect(again!.start, DateTime(2026, 3, 1));
    });

    test('malformed is null', () {
      for (final bad in [
        null,
        'x',
        {'start': 'no', 'days': 30, 'done': <int>[]},
        {'start': '2026-01-01', 'days': 0, 'done': <int>[]},
        {'start': '2026-01-01', 'days': 400, 'done': <int>[]},
        {'start': '2026-01-01', 'days': 30},
      ]) {
        expect(KhatamPlan.fromJson(bad), isNull, reason: '$bad');
      }
    });

    test('out-of-range ticks are dropped', () {
      final plan = KhatamPlan.fromJson({
        'start': '2026-01-01',
        'days': 5,
        'done': [0, 7, -1, 'a'],
      });
      expect(plan!.done, {0});
    });
  });
}

KhatamPlan plan30(DateTime start) => KhatamPlan(start: start, days: 30);
