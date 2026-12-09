import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/app.dart';
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/data/daily_content_repository.dart';
import 'package:quran_app/features/audio/network_status.dart';
import 'package:quran_app/features/home_widget/home_widget_sync.dart';
import 'package:quran_app/features/reminder/daily_reminders.dart';
import 'package:quran_app/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_databases.dart';

/// The real app, wired to a private copy of the bundled content database and
/// an in-memory user database.
///
/// The clock is pinned, so the home screen's daily card shows the same entry
/// whatever day the tests run.
class TestApp {
  /// An ordinary weekday: not a Friday, and not in Ramadan or Dhu al-Hijjah.
  static final defaultNow = DateTime(2026, 1, 5, 9);

  TestApp._(this.content, this.user, this.reminders, this.homeWidget);

  final ContentDatabase content;
  final UserDatabase user;

  /// What the daily reminder scheduled.
  final FakeReminderScheduler reminders;

  /// What the home screen widget was given, and taps on it.
  final FakeHomeWidget homeWidget;

  /// Pumps the app at [location] and waits until it has finished loading.
  static Future<TestApp> pump(
    WidgetTester tester, {
    String location = '/',
    Map<String, Object> prefs = const {},
    Size size = const Size(420, 900),
    DateTime? now,

    /// A clock the test moves on; overrides [now].
    DateTime Function()? clock,
    List<Override> overrides = const [],
    FakeReminderScheduler? reminders,
  }) async {
    final scheduler = reminders ?? FakeReminderScheduler();
    final homeWidget = FakeHomeWidget();
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);

    final content = (await tester.runAsync(openBundledContentDb))!;
    final user = inMemoryUserDb();
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          contentDatabaseProvider.overrideWithValue(content),
          userDatabaseProvider.overrideWithValue(user),
          translationStoreDirectoryProvider.overrideWithValue(
            Directory.systemTemp.createTempSync('quran_translations_'),
          ),
          hadithStoreDirectoryProvider.overrideWithValue(
            Directory.systemTemp.createTempSync('quran_hadith_'),
          ),
          audioStoreDirectoryProvider.overrideWithValue(
            Directory.systemTemp.createTempSync('quran_audio_'),
          ),
          semanticStoreDirectoryProvider.overrideWithValue(
            Directory.systemTemp.createTempSync('quran_semantic_'),
          ),
          clockProvider.overrideWithValue(clock ?? () => now ?? defaultNow),
          // A bundle per app: rootBundle caches each asset's Future, and one
          // completed inside an earlier test's zone never resolves in a later
          // test.
          dailyContentRepositoryProvider.overrideWithValue(
            DailyContentRepository(PlatformAssetBundle()),
          ),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          // Never on Wi-Fi: no test downloads smart search by itself, and
          // no test needs the connectivity plugin.
          networkStatusProvider.overrideWithValue(const _OffWifi()),
          homeWidgetBridgeProvider.overrideWithValue(homeWidget),
          ...overrides,
        ],
        child: QuranApp(initialLocation: location),
      ),
    );
    final app = TestApp._(content, user, scheduler, homeWidget);
    await app.settle(tester);
    return app;
  }

  /// Lets database futures and animations finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  /// Unmounts the app and closes the databases (call at the end of a test).
  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.runAsync(() async {
      await content.close();
      await user.close();
    });
  }
}

/// Records what would be scheduled, with no platform plugin.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.allowed = true});

  /// What the user answers when asked to allow notifications.
  bool allowed;
  List<PlannedReminder> scheduled = const [];
  String? channelName;
  int permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<void> replace(
    List<PlannedReminder> reminders, {
    required String channelName,
  }) async {
    scheduled = reminders;
    this.channelName = channelName;
  }

  @override
  Future<void> cancel() async => scheduled = const [];
}

/// Records what the home screen widget is given; taps are sent by the test.
class FakeHomeWidget implements HomeWidgetBridge {
  Map<String, String> data = const {};
  List<DateTime> refreshAt = const [];
  Uri? launchedWith;
  final _taps = StreamController<Uri?>.broadcast();

  void tap(Uri uri) => _taps.add(uri);

  @override
  Future<void> publish(
    Map<String, String> data, {
    required List<DateTime> refreshAt,
  }) async {
    this.data = data;
    this.refreshAt = refreshAt;
  }

  @override
  Future<Uri?> initialLaunch() async => launchedWith;

  @override
  Stream<Uri?> get taps => _taps.stream;
}

/// A connection that is never unmetered and never changes.
class _OffWifi implements NetworkStatus {
  const _OffWifi();

  @override
  Future<bool> isUnmetered() async => false;

  @override
  Stream<void> get changes => const Stream.empty();
}
