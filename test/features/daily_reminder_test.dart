import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/calendar/hijri_date.dart';
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/data/daily_content_repository.dart';
import 'package:quran_app/data/quran_repository.dart';
import 'package:quran_app/domain/daily/daily_content.dart';
import 'package:quran_app/domain/daily/daily_selector.dart';
import 'package:quran_app/domain/models/app_settings.dart';
import 'package:quran_app/features/reminder/daily_reminders.dart';
import 'package:quran_app/features/settings/settings_controller.dart';
import 'package:quran_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import '../helpers/test_databases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReminderPlanner', () {
    late ContentDatabase db;
    late DailyCatalogue catalogue;
    late ReminderPlanner planner;
    const selector = DailySelector();

    setUpAll(() async {
      db = await openBundledContentDb();
      catalogue = await DailyContentRepository(rootBundle).catalogue();
      planner = ReminderPlanner(
        catalogue: catalogue,
        quran: QuranRepository(db),
        l10n: lookupAppLocalizations(const Locale('en')),
      );
    });
    tearDownAll(() => db.close());

    // After the default 9:00.
    final morning = DateTime(2026, 1, 5, 10);
    const settings = AppSettings(dailyReminder: true);

    test("a month ahead, at the chosen time, from tomorrow once today's "
        'has passed', () async {
      final reminders = await planner.plan(now: morning, settings: settings);
      expect(reminders, hasLength(ReminderPlanner.days));
      for (var i = 0; i < reminders.length; i++) {
        expect(reminders[i].at, DateTime(2026, 1, 6 + i, 9));
      }
    });

    test("before the time, today's comes first", () async {
      final reminders = await planner.plan(
        now: DateTime(2026, 1, 5, 8, 59),
        settings: settings,
        count: 2,
      );
      expect(reminders.map((r) => r.at), [
        DateTime(2026, 1, 5, 9),
        DateTime(2026, 1, 6, 9),
      ]);
    });

    test("each day's reminder is that day's card, in Urdu", () async {
      final reminders = await planner.plan(now: morning, settings: settings);
      var ayahs = 0;
      var hadiths = 0;
      for (final reminder in reminders) {
        final day = DateTime(
          reminder.at.year,
          reminder.at.month,
          reminder.at.day,
        );
        final entry = selector.pick(catalogue, (
          date: day,
          hijri: HijriDate.fromGregorian(day),
        ), mode: DailyContentMode.both);
        // Urdu script throughout.
        expect(reminder.body, matches(RegExp('[؀-ۿ]')));
        switch (entry) {
          case DailyHadithEntry(:final hadith):
            hadiths++;
            expect(reminder.title, startsWith('Hadith of the Day · '));
            expect(reminder.title, endsWith(' ${hadith.number}'));
            expect(reminder.body, hadith.translationFor(['ur']).text);
          case DailyAyahEntry(:final key):
            ayahs++;
            expect(reminder.title, startsWith('Ayah of the Day · '));
            expect(reminder.title, endsWith(' $key'));
          case null:
            fail('no entry on $day');
        }
      }
      expect(ayahs, greaterThan(0));
      expect(hadiths, greaterThan(0));
    });

    test('follows what the daily card is set to show', () async {
      final reminders = await planner.plan(
        now: morning,
        settings: const AppSettings(
          dailyReminder: true,
          dailyContentMode: DailyContentMode.ayahOnly,
        ),
        count: 7,
      );
      expect(
        reminders.map((r) => r.title),
        everyElement(startsWith('Ayah of the Day')),
      );
    });
  });

  group('Settings', () {
    Future<void> showReminder(WidgetTester tester, TestApp app) async {
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('reminder-time')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await app.settle(tester);
    }

    testWidgets('it is on once notifications are allowed, asked for once', (
      tester,
    ) async {
      final app = await TestApp.pump(tester, location: '/settings');
      // Reminders are kept in step from a few seconds after launch.
      await tester.pump(const Duration(seconds: 5));
      await app.settle(tester);
      await showReminder(tester, app);
      expect(app.reminders.permissionRequests, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('notifications.asked'), isTrue);
      expect(app.reminders.scheduled, hasLength(ReminderPlanner.days));
      expect(app.reminders.channelName, 'Daily reminder');
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const ValueKey('daily-reminder')),
            )
            .value,
        isTrue,
      );
      expect(find.text('9:00 AM'), findsOneWidget);

      // A new time moves every reminder.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      await container
          .read(settingsControllerProvider.notifier)
          .setReminderMinutes(20 * 60 + 30);
      await app.settle(tester);
      expect(find.text('8:30 PM'), findsOneWidget);
      expect(
        app.reminders.scheduled.map((r) => (r.at.hour, r.at.minute)).toSet(),
        {(20, 30)},
      );

      // Off again: nothing left scheduled.
      await tester.tap(find.byKey(const ValueKey('daily-reminder')));
      await app.settle(tester);
      expect(app.reminders.scheduled, isEmpty);
      await app.dispose(tester);
    });

    testWidgets('with notifications refused, it stays off and says why', (
      tester,
    ) async {
      final app = await TestApp.pump(
        tester,
        location: '/settings',
        reminders: FakeReminderScheduler(allowed: false),
      );
      await tester.pump(const Duration(seconds: 5));
      await app.settle(tester);
      await showReminder(tester, app);
      await tester.tap(find.byKey(const ValueKey('daily-reminder')));
      await app.settle(tester);
      expect(find.textContaining('Notifications are off'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('settings.daily.reminder'), isNull);
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey('reminder-time')))
            .enabled,
        isFalse,
      );
      await app.dispose(tester);
    });
  });
}
