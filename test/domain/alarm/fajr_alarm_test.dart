import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/alarm/alarm_platform.dart';
import 'package:quran_app/domain/alarm/fajr_alarm.dart';
import 'package:quran_app/domain/alarm/fajr_time.dart';
import 'package:quran_app/domain/alarm/wake_tasks.dart';

void main() {
  // Monday.
  final now = DateTime(2026, 1, 5, 9);
  const at5 = FajrAlarm(id: 1, minutes: 300, atFajr: false);

  group('nextRing', () {
    test('is tomorrow once today has passed', () {
      expect(at5.nextRing(now, null), DateTime(2026, 1, 6, 5));
      expect(
        at5.nextRing(DateTime(2026, 1, 5, 4, 59), null),
        DateTime(2026, 1, 5, 5),
      );
    });

    test('waits for a chosen weekday, up to a week', () {
      expect(
        at5.copyWith(days: {DateTime.friday}).nextRing(now, null),
        DateTime(2026, 1, 9, 5),
      );
      expect(
        at5.copyWith(days: {DateTime.monday}).nextRing(now, null),
        DateTime(2026, 1, 12, 5),
      );
    });

    test('follows Fajr', () {
      final fajr = FajrTable.from(
        const FajrCalculator((lat: 24.86, lng: 67.01)),
        now,
      );
      const alarm = FajrAlarm(id: 1, minutes: 0);
      final ring = alarm.nextRing(now, fajr);
      expect(ring.day, 6);
      expect(ring.hour * 60 + ring.minute, fajr.on(ring));
    });
  });

  test('an alarm that rings once is over after it has rung', () {
    final once = at5.copyWith(days: {}).switchedOn(now, null);
    expect(once.onceAt, DateTime(2026, 1, 6, 5));
    expect(once.isOn(now), isTrue);
    expect(once.isOn(DateTime(2026, 1, 6, 5, 1)), isFalse);
  });

  test('is the same after being saved and read', () {
    final alarm = at5
        .copyWith(
          days: {},
          task: WakeTask.ayah,
          sound: AlarmSound.bell,
          snoozeMinutes: 15,
        )
        .switchedOn(now, null);
    expect(FajrAlarm.fromJson(alarm.toJson()).toJson(), alarm.toJson());
    expect(() => FajrAlarm.fromJson({'id': 1}), throwsFormatException);
  });

  test('the plan for the phone leaves out alarms that are off', () {
    final plan = AndroidAlarms.planJson(
      [at5, at5.copyWith(id: 2, enabled: false), at5.copyWith(snooze: false)],
      fajr: null,
      texts: (channel: 'c', title: 't', body: 'b', snoozed: 's'),
    );
    final alarms = plan['alarms']! as List<Map<String, Object?>>;
    expect([for (final a in alarms) a['id']], [1, 1]);
    expect(alarms.first['minutes'], 300);
    expect([for (final a in alarms) a['snooze']], [10, 0]);
  });

  test('a phrase forgives capitals and punctuation, not mistakes', () {
    final check = PhraseCheck('Prayer is better than sleep.');
    expect(check.isOnTrack('prayer is be'), isTrue);
    expect(check.isOnTrack('prayer iz'), isFalse);
    expect(check.isComplete('prayer is better than sleep'), isTrue);
    expect(check.isComplete('prayer is better than slee'), isFalse);
  });

  test('a phrase fills in as far as it is right', () {
    final check = PhraseCheck('My Lord, increase me');
    expect(check.matched(''), 0);
    expect(check.phrase.substring(0, check.matched('my l')), 'My L');
    expect(check.phrase.substring(0, check.matched('my lord i')), 'My Lord, i');
    // Up to the mistake.
    expect(check.phrase.substring(0, check.matched('my lxx')), 'My L');
    expect(check.matched('my lord increase me'), check.phrase.length);
  });

  test('every alarm sound is sound only, as Android needs', () {
    final sounds = Directory('android/app/src/main/res/raw')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ogg'))
        .toList();
    expect(sounds, hasLength(AlarmSound.values.length - 1));
    for (final sound in sounds) {
      final start = latin1.decode(sound.readAsBytesSync().sublist(0, 4096));
      expect(start, contains('vorbis'), reason: sound.path);
      expect(start, isNot(contains('theora')), reason: sound.path);
    }
  });

  test('a swing of the arm is one shake', () {
    final shakes = ShakeCounter(target: 2);
    DateTime at(int ms) => now.add(Duration(milliseconds: ms));
    expect(shakes.add(0, 0, 9.8, at(0)), isFalse);
    expect(shakes.add(25, 0, 0, at(10)), isTrue);
    expect(shakes.add(25, 0, 0, at(60)), isFalse);
    expect(shakes.add(25, 0, 0, at(400)), isTrue);
    expect(shakes.isDone, isTrue);
  });

  test('words are tapped in order, and are never shown in order', () {
    for (var seed = 0; seed < 50; seed++) {
      expect(WordOrder(['a', 'b'], Random(seed)).shuffled, [1, 0]);
    }
    final order = WordOrder(['a', 'b', 'a'], Random(1));
    expect(order.tap(1), isFalse);
    // Either "a" will do.
    expect(order.tap(2), isTrue);
    expect(order.tap(1), isTrue);
    expect(order.tap(0), isTrue);
    expect(order.isDone, isTrue);
  });
}
