import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// The 10-year variant (5 years either side of its release, ~0.2 MB smaller
// than the full one): reminders are planned at most a month ahead, and each
// app update brings newer data.
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/calendar/hijri_date.dart';
import '../../data/quran_repository.dart';
import '../../domain/daily/daily_content.dart';
import '../../domain/daily/daily_selector.dart';
import '../../domain/models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/l10n_labels.dart';
import '../daily/daily_providers.dart';
import '../settings/settings_controller.dart';

/// One day's reminder: the Ayah or Hadith of the Day, as a notification.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.at,
    required this.title,
    required this.body,
  });

  /// Local time.
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => 'PlannedReminder($at, $title)';
}

/// One day's Ayah or Hadith, as plain text: for the notification and the
/// home screen widget.
@immutable
class DailyText {
  const DailyText({
    required this.day,
    required this.label,
    required this.reference,
    required this.text,
  });

  /// Midnight of the day it is for.
  final DateTime day;

  /// "Ayah of the Day" or "Hadith of the Day".
  final String label;

  /// "Al-Baqara 2:255" or "Sahih al-Bukhari 5027".
  final String reference;

  /// In Urdu where there is Urdu.
  final String text;
}

/// Works out the next days' reminders: the same entry the home screen's
/// daily card shows on each of those days, in Urdu where there is Urdu.
///
/// The daily pick depends only on the date, so the reminders can be written
/// days ahead and shown with no network and without opening the app.
class ReminderPlanner {
  const ReminderPlanner({
    required this.catalogue,
    required this.quran,
    required this.l10n,
    this.selector = const DailySelector(),
  });

  final DailyCatalogue catalogue;
  final QuranRepository quran;
  final AppLocalizations l10n;
  final DailySelector selector;

  /// How many days ahead are scheduled. Opening the app moves the window
  /// on, so reminders keep coming for this long without it.
  static const days = 30;

  Future<List<PlannedReminder>> plan({
    required DateTime now,
    required AppSettings settings,
    int count = days,
  }) async {
    final hour = settings.reminderMinutes ~/ 60;
    final minute = settings.reminderMinutes % 60;
    final reminders = <PlannedReminder>[];
    for (var i = 0; reminders.length < count && i <= count; i++) {
      final at = DateTime(now.year, now.month, now.day + i, hour, minute);
      if (!at.isAfter(now)) continue;
      final daily = await textFor(at, settings);
      if (daily != null) {
        reminders.add(
          PlannedReminder(
            at: at,
            title: '${daily.label} · ${daily.reference}',
            body: daily.text,
          ),
        );
      }
    }
    return reminders;
  }

  /// [count] days of daily text from [from]'s date.
  Future<List<DailyText>> texts({
    required DateTime from,
    required AppSettings settings,
    required int count,
  }) async => [
    for (var i = 0; i < count; i++)
      ?await textFor(DateTime(from.year, from.month, from.day + i), settings),
  ];

  /// The daily card's entry on [date]'s day.
  Future<DailyText?> textFor(DateTime date, AppSettings settings) async {
    final day = DateTime(date.year, date.month, date.day);
    final entry = selector.pick(catalogue, (
      date: day,
      hijri: HijriDate.fromGregorian(
        day,
        adjustmentDays: settings.hijriAdjustment,
      ),
    ), mode: settings.dailyContentMode);
    switch (entry) {
      case null:
        return null;
      case DailyHadithEntry(:final hadith):
        return DailyText(
          day: day,
          label: l10n.hadithOfTheDay,
          reference:
              '${l10n.hadithCollection(hadith.collection)} ${hadith.number}',
          text: hadith.translationFor(const ['ur', 'en']).text,
        );
      case DailyAyahEntry(:final surah, :final fromAyah, :final toAyah):
        final (meta, ayahs) = await (
          quran.surah(surah),
          quran.passage(
            surah,
            fromAyah,
            toAyah,
            translationIds: settings.translationIds,
          ),
        ).wait;
        if (meta == null || ayahs.isEmpty) return null;
        // Urdu first, then any chosen translation, else the Arabic itself.
        String textOf(int i) {
          final translations = ayahs[i].translations;
          for (final t in translations) {
            if (t.language == 'ur') return t.text;
          }
          return translations.isEmpty
              ? ayahs[i].displayText
              : translations.first.text;
        }

        return DailyText(
          day: day,
          label: l10n.ayahOfTheDay,
          reference: '${meta.nameSimple} ${entry.key}',
          text: [for (var i = 0; i < ayahs.length; i++) textOf(i)].join(' '),
        );
    }
  }
}

/// Shows the reminders. An interface so tests need no platform plugin.
abstract interface class ReminderScheduler {
  /// Asks to show notifications (Android 13+). True when allowed.
  Future<bool> requestPermission();

  /// Whether they may be shown, without asking.
  Future<bool> isAllowed();

  /// Replaces every reminder scheduled before with [reminders].
  Future<void> replace(
    List<PlannedReminder> reminders, {
    required String channelName,
  });

  /// Removes every scheduled reminder.
  Future<void> cancel();
}

/// [ReminderScheduler] on flutter_local_notifications: one inexact alarm a
/// day (no exact-alarm permission), kept across reboots by the plugin.
class LocalNotificationScheduler implements ReminderScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  static const _channelId = 'daily_reminder';

  /// Reminders use ids from here; nothing else in the app does. Cancelling
  /// by id (never cancelAll) leaves the recitation notification alone.
  static const _firstId = 7000;

  Future<void> _init() => _ready ??= () async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // An unknown zone name: UTC times still fire, a little off at worst.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_recitation'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// The request on screen, if one is: a second tap while Android's prompt
  /// is still up gets the same answer instead of a second request (which
  /// Android refuses with `permissionRequestInProgress`).
  Future<bool>? _asking;

  @override
  Future<bool> requestPermission() =>
      _asking ??= _requestPermission().whenComplete(() => _asking = null);

  Future<bool> _requestPermission() async {
    try {
      return await _askPlatform();
    } on PlatformException {
      // Refused or interrupted: notifications stay off for now.
      return false;
    }
  }

  Future<bool> _askPlatform() async {
    await _init();
    final android = _android;
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return true;
  }

  @override
  Future<bool> isAllowed() async {
    await _init();
    if (_android case final android?) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return ios == null || ((await ios.checkPermissions())?.isEnabled ?? false);
  }

  @override
  Future<void> replace(
    List<PlannedReminder> reminders, {
    required String channelName,
  }) async {
    await cancel();
    for (var i = 0; i < reminders.length; i++) {
      final r = reminders[i];
      await _plugin.zonedSchedule(
        id: _firstId + i,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime(
          tz.local,
          r.at.year,
          r.at.month,
          r.at.day,
          r.at.hour,
          r.at.minute,
        ),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            styleInformation: BigTextStyleInformation(r.body),
            color: const Color(0xFF1F6650),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancel() async {
    await _init();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= _firstId && pending.id < _firstId + 1000) {
        await _plugin.cancel(id: pending.id);
      }
    }
  }
}

/// The platform scheduler. Overridden in tests.
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalNotificationScheduler(),
);

/// Whether the phone shows the app's notifications. Invalidate after asking,
/// or after a visit to the system settings.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(reminderSchedulerProvider).isAllowed(),
);

/// Asks once to show notifications, for the daily reminder, which is on
/// unless it was turned off. The reminders are scheduled either way, so they
/// start whenever notifications are allowed.
final reminderPermissionProvider = FutureProvider<void>((ref) async {
  const asked = 'notifications.asked';
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(asked) ?? false) return;
  if (!ref.read(settingsControllerProvider).dailyReminder) return;
  await prefs.setBool(asked, true);
  await ref.read(reminderSchedulerProvider).requestPermission();
  ref.invalidate(notificationsAllowedProvider);
});

/// Keeps the scheduled reminders in step with the settings: rewritten when
/// the reminder, its time, or what the daily card shows changes, and each
/// time the app starts (moving the window on). Watched by the app shell.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final settings = ref.watch(
    settingsControllerProvider.select(
      (s) => (
        on: s.dailyReminder,
        minutes: s.reminderMinutes,
        mode: s.dailyContentMode,
        hijri: s.hijriAdjustment,
        translations: s.translationIds,
        language: s.languageCode,
      ),
    ),
  );
  // Today moves on at midnight: the window moves with it.
  ref.watch(todayProvider);
  final scheduler = ref.watch(reminderSchedulerProvider);
  if (!settings.on) {
    await scheduler.cancel();
    return;
  }
  final l10n = lookupAppLocalizations(appLocaleFor(settings.language));
  final planner = ReminderPlanner(
    catalogue: await ref.read(dailyContentRepositoryProvider).catalogue(),
    quran: ref.read(quranRepositoryProvider),
    l10n: l10n,
  );
  final reminders = await planner.plan(
    now: ref.read(clockProvider)(),
    settings: ref.read(settingsControllerProvider),
  );
  await scheduler.replace(reminders, channelName: l10n.dailyReminder);
});

/// The app's language: the chosen one, else the device's if the app has it.
Locale appLocaleFor(String? code) {
  if (code != null) return Locale(code);
  final device = WidgetsBinding.instance.platformDispatcher.locale;
  return AppLocalizations.supportedLocales.any(
        (l) => l.languageCode == device.languageCode,
      )
      ? Locale(device.languageCode)
      : const Locale('en');
}
