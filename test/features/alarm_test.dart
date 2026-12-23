import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/alarm/alarm_platform.dart';
import 'package:quran_app/domain/alarm/fajr_alarm.dart';
import 'package:quran_app/features/alarm/alarm_screen.dart';
import 'package:quran_app/features/alarm/ring_screen.dart';
import 'package:quran_app/features/alarm/tasks/shake_task.dart';

import '../helpers/test_app.dart';

const _karachi = {'qibla.latitude': 24.86, 'qibla.longitude': 67.01};

void main() {
  Finder key(String name) => find.byKey(ValueKey(name));

  testWidgets('set up on one screen, switched on, changed and switched off', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, prefs: _karachi);
    await tester.tap(key('tool-alarm'));
    await app.settle(tester);
    expect(find.byType(AlarmScreen), findsOneWidget);
    expect(find.text('Alarm is off'), findsOneWidget);
    // The place is known from the Qibla compass: at Fajr.
    expect(key('fajr-time'), findsOneWidget);

    // While it is off, choosing does not switch it on.
    await tester.ensureVisible(key('alarm-day-7'));
    await tester.tap(key('alarm-day-7'));
    await app.settle(tester);
    expect(app.alarms.scheduled.single.enabled, isFalse);

    await tester.tap(key('alarm-turn-on'));
    await app.settle(tester);
    var alarm = app.alarms.scheduled.single;
    expect(alarm.enabled, isTrue);
    expect(alarm.atFajr, isTrue);
    expect(alarm.days, {1, 2, 3, 4, 5, 6});
    expect(app.reminders.permissionRequests, greaterThan(0));
    expect(key('alarm-turn-on'), findsNothing);

    // Changes count at once.
    await tester.ensureVisible(key('task-shake'));
    await tester.tap(key('task-shake'));
    await app.settle(tester);
    await tester.scrollUntilVisible(
      key('alarm-snooze-minutes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await app.settle(tester);
    await tester.drag(key('alarm-snooze-minutes'), const Offset(0, -38));
    await app.settle(tester);
    alarm = app.alarms.scheduled.single;
    expect(alarm.enabled, isTrue);
    expect(alarm.task, WakeTask.shake);
    expect(alarm.snoozeMinutes, 15);

    await tester.scrollUntilVisible(
      key('alarm-switch'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await app.settle(tester);
    await tester.tap(key('alarm-switch'));
    await app.settle(tester);
    expect(app.alarms.scheduled.single.enabled, isFalse);
    await app.dispose(tester);
  });

  testWidgets('a set time replaces Fajr, starting from it', (tester) async {
    final app = await TestApp.pump(tester, location: '/alarm', prefs: _karachi);
    final fajr = tester.widget<Text>(key('alarm-rings-at')).data;
    await tester.tap(find.text('Set time'));
    await app.settle(tester);
    expect(key('alarm-time'), findsOneWidget);
    expect(tester.widget<Text>(key('alarm-rings-at')).data, fajr);
    expect(app.alarms.scheduled.single.atFajr, isFalse);
    await app.dispose(tester);
  });

  testWidgets('a sound is heard when chosen, and stops with the sheet', (
    tester,
  ) async {
    final app = await TestApp.pump(tester, location: '/alarm', prefs: _karachi);
    await tester.scrollUntilVisible(
      key('alarm-sound'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await app.settle(tester);
    await tester.tap(key('alarm-sound'));
    await app.settle(tester);
    await tester.tap(key('sound-bell'));
    await tester.pump();
    expect(app.alarms.playing, AlarmSound.bell);
    await tester.tap(find.byTooltip('Close').last);
    await app.settle(tester);
    expect(app.alarms.playing, isNull);
    expect(app.alarms.scheduled.single.sound, AlarmSound.bell);
    await app.dispose(tester);
  });

  testWidgets('asks for exact alarms when the phone does not allow them', (
    tester,
  ) async {
    final app = await TestApp.pump(
      tester,
      location: '/alarm',
      prefs: _karachi,
      alarms: FakeAlarms()..needs = [AlarmNeed.exactAlarms],
    );
    await tester.tap(key('alarm-turn-on'));
    await app.settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Allow'));
    await app.settle(tester);
    expect(app.alarms.opened, [AlarmNeed.exactAlarms]);
    expect(key('alarm-need-exactAlarms'), findsOneWidget);
    await app.dispose(tester);
  });

  for (final language in ['en', 'ur', 'ar']) {
    testWidgets('fits a small phone with large text: $language', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await TestApp.pump(
        tester,
        location: '/alarm',
        size: const Size(320, 640),
        prefs: {..._karachi, 'settings.language': language},
      );
      await tester.scrollUntilVisible(
        key('alarm-snooze'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await app.settle(tester);
      expect(tester.takeException(), isNull);
      await app.dispose(tester);
    });
  }

  group('ringing', () {
    Map<String, Object> withTask(WakeTask task) => {
      ..._karachi,
      'alarm.fajr': jsonEncode(FajrAlarm(minutes: 300, task: task)),
    };

    testWidgets('snooze closes it', (tester) async {
      final app = await TestApp.pump(tester);
      app.alarms.ring(1);
      await app.settle(tester);
      expect(find.byType(RingScreen), findsOneWidget);
      await tester.tap(key('ring-snooze'));
      await app.settle(tester);
      expect(app.alarms.snoozes, 1);
      expect(find.byType(RingScreen), findsNothing);
      await app.dispose(tester);
    });

    testWidgets('Back does not close it; the phrases do', (tester) async {
      final app = await TestApp.pump(tester, prefs: withTask(WakeTask.phrase));
      app.alarms.ring(1);
      await app.settle(tester);
      await tester.binding.handlePopRoute();
      await app.settle(tester);
      expect(find.byType(RingScreen), findsOneWidget);

      await tester.tap(key('ring-turn-off'));
      await app.settle(tester);
      for (var i = 0; i < 3; i++) {
        final phrase = tester
            .widget<Text>(key('phrase'))
            .textSpan!
            .toPlainText();
        await tester.enterText(key('phrase-field'), phrase);
        await tester.pump();
      }
      await app.settle(tester);
      expect(find.byType(RingScreen), findsNothing);
      await app.dispose(tester);
    });

    testWidgets('the words of the verses, in order, close it', (tester) async {
      final app = await TestApp.pump(tester, prefs: withTask(WakeTask.ayah));
      app.alarms.ring(1);
      await app.settle(tester);
      await tester.tap(key('ring-turn-off'));
      await app.settle(tester);
      for (var round = 0; round < 3; round++) {
        for (var word = 0; key('word-$word').evaluate().isNotEmpty; word++) {
          final title = tester.widget<Text>(key('task-title')).data;
          await tester.ensureVisible(key('word-$word'));
          await tester.tap(key('word-$word'));
          await tester.pump(const Duration(milliseconds: 300));
          final after = key('task-title').evaluate();
          if (after.isEmpty || (after.single.widget as Text).data != title) {
            break;
          }
        }
      }
      await app.settle(tester);
      expect(find.byType(RingScreen), findsNothing);
      await app.dispose(tester);
    });

    testWidgets('a phone that feels no movement asks for the phrases', (
      tester,
    ) async {
      final app = await TestApp.pump(
        tester,
        prefs: withTask(WakeTask.shake),
        overrides: [
          accelerometerProvider.overrideWithValue(
            () => Stream.error(StateError('no sensor')),
          ),
        ],
      );
      app.alarms.ring(1);
      await app.settle(tester);
      await tester.tap(key('ring-turn-off'));
      await app.settle(tester);
      expect(key('phrase'), findsOneWidget);
      await app.dispose(tester);
    });
  });
}
