import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/app.dart';
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/data/alarm/alarm_platform.dart';
import 'package:quran_app/data/daily_content_repository.dart';
import 'package:quran_app/data/divine_names_repository.dart';
import 'package:quran_app/data/duas_repository.dart';
import 'package:quran_app/domain/alarm/fajr_alarm.dart';
import 'package:quran_app/domain/alarm/fajr_time.dart';
import 'package:quran_app/features/alarm/alarm_providers.dart';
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

  TestApp._(
    this.content,
    this.user,
    this.reminders,
    this.homeWidget,
    this.alarms,
  );

  final ContentDatabase content;
  final UserDatabase user;

  /// What the daily reminder scheduled.
  final FakeReminderScheduler reminders;

  /// What the home screen widget was given, and taps on it.
  final FakeHomeWidget homeWidget;

  /// The phone's side of the Fajr alarm.
  final FakeAlarms alarms;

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
    FakeAlarms? alarms,
  }) async {
    final phoneAlarms = alarms ?? FakeAlarms();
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
            temporaryDirectory('quran_translations_'),
          ),
          hadithStoreDirectoryProvider.overrideWithValue(
            temporaryDirectory('quran_hadith_'),
          ),
          audioStoreDirectoryProvider.overrideWithValue(
            temporaryDirectory('quran_audio_'),
          ),
          semanticStoreDirectoryProvider.overrideWithValue(
            temporaryDirectory('quran_semantic_'),
          ),
          clockProvider.overrideWithValue(clock ?? () => now ?? defaultNow),
          // A bundle per app: rootBundle caches each asset's Future, and one
          // completed inside an earlier test's zone never resolves in a later
          // test.
          dailyContentRepositoryProvider.overrideWithValue(
            DailyContentRepository(PlatformAssetBundle()),
          ),
          divineNamesRepositoryProvider.overrideWithValue(
            DivineNamesRepository(PlatformAssetBundle()),
          ),
          duasRepositoryProvider.overrideWithValue(
            DuasRepository(PlatformAssetBundle()),
          ),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          // Never on Wi-Fi: no test downloads smart search by itself, and
          // no test needs the connectivity plugin.
          networkStatusProvider.overrideWithValue(const _OffWifi()),
          homeWidgetBridgeProvider.overrideWithValue(homeWidget),
          alarmSchedulerProvider.overrideWithValue(phoneAlarms),
          alarmAccessProvider.overrideWithValue(phoneAlarms),
          alarmRingerProvider.overrideWithValue(phoneAlarms),
          soundPreviewProvider.overrideWithValue(phoneAlarms),
          ...overrides,
        ],
        child: QuranApp(initialLocation: location),
      ),
    );
    final app = TestApp._(content, user, scheduler, homeWidget, phoneAlarms);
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
  bool _granted = false;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return _granted = allowed;
  }

  @override
  Future<bool> isAllowed() async => _granted;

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

/// A phone that records its alarms; the test makes them ring.
class FakeAlarms
    implements AlarmScheduler, AlarmAccess, AlarmRinger, SoundPreview {
  List<FajrAlarm> scheduled = const [];
  List<AlarmNeed> needs = const [];
  final opened = <AlarmNeed>[];
  AlarmSound? playing;
  int snoozes = 0;
  int? _ringing;
  final _changes = StreamController<int?>.broadcast();

  void ring(int? id) {
    _ringing = id;
    _changes.add(id);
  }

  @override
  Future<void> schedule(
    List<FajrAlarm> alarms, {
    required FajrTable? fajr,
    required AlarmTexts texts,
  }) async => scheduled = alarms;

  @override
  Future<List<AlarmNeed>> missing() async => needs;

  @override
  Future<void> openSettings(AlarmNeed need) async => opened.add(need);

  @override
  Future<int?> ringing() async => _ringing;

  @override
  Stream<int?> get changes => _changes.stream;

  @override
  Future<void> turnOff() async => ring(null);

  @override
  Future<void> snooze() async {
    snoozes++;
    ring(null);
  }

  @override
  Future<void> play(AlarmSound sound) async => playing = sound;

  @override
  Future<void> stop() async => playing = null;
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
