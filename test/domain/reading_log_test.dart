import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/stats/reading_log.dart';

void main() {
  final jan10 = DateTime(2026, 1, 10, 20);
  DateTime day(int d) => DateTime(2026, 1, d);

  ReadingLog readOn(List<int> days, {int seconds = 300}) {
    var log = ReadingLog.empty;
    for (final d in days) {
      log = log.add(day(d), seconds);
    }
    return log;
  }

  test('a day counts from a minute of reading', () {
    final log = ReadingLog.empty.add(day(10), 59);
    expect(log.readOn(day(10)), isFalse);
    expect(log.add(day(10), 1).readOn(day(10)), isTrue);
    expect(ReadingLog.empty.markRead(day(10)).readOn(day(10)), isTrue);
    // Marking a day already read changes nothing.
    final read = readOn([10]);
    expect(read.markRead(day(10)), same(read));
  });

  test('the streak: days in a row, still standing until today is over', () {
    expect(readOn([7, 8, 9, 10]).streakOn(jan10), 4);
    // Today not read yet: yesterday's streak stands.
    expect(readOn([7, 8, 9]).streakOn(jan10), 3);
    // A day missed breaks it.
    expect(readOn([6, 8, 9, 10]).streakOn(jan10), 3);
    expect(readOn([7, 8]).streakOn(jan10), 0);
    expect(ReadingLog.empty.streakOn(jan10), 0);
  });

  test('the best streak, across months', () {
    var log = ReadingLog.empty;
    for (final d in [
      DateTime(2025, 12, 30),
      DateTime(2025, 12, 31),
      DateTime(2026, 1, 1),
      DateTime(2026, 1, 2),
      DateTime(2026, 1, 5),
    ]) {
      log = log.add(d, 120);
    }
    expect(log.bestStreak, 4);
    expect(log.daysRead, 5);
  });

  test('the week ends today, oldest first', () {
    final log = readOn([4, 10], seconds: 600).add(day(9), 30);
    expect(log.week(jan10), [600, 0, 0, 0, 0, 30, 600]);
  });

  test('only a little over a year is kept', () {
    final log = ReadingLog.empty.add(DateTime(2024, 1, 1), 300).add(jan10, 300);
    expect(log.seconds.keys, ['2026-01-10']);
  });

  test('saved form round trip; malformed is empty', () {
    final log = readOn([9, 10]).withKhatams(2);
    final again = ReadingLog.fromJson(log.toJson());
    expect(again.seconds, log.seconds);
    expect(again.khatams, 2);
    expect(ReadingLog.fromJson('x').isEmpty, isTrue);
    expect(
      ReadingLog.fromJson({
        'seconds': {'bad': 5, '2026-01-01': -3, '2026-01-02': 70},
        'khatams': -1,
      }).seconds,
      {'2026-01-02': 70},
    );
  });
}
