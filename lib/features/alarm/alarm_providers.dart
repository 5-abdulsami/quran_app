import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/alarm/alarm_platform.dart';
import '../../data/alarm/alarm_repository.dart';
import '../../domain/alarm/fajr_alarm.dart';
import '../../domain/alarm/fajr_time.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../daily/daily_providers.dart';
import '../location/place_provider.dart';
import '../reminder/daily_reminders.dart' show appLocaleFor;
import '../settings/settings_controller.dart';

// --- The phone. Overridden in tests -------------------------------------------

/// Whether this phone can run the alarm. Only Android lets an app ring until
/// a task is done; elsewhere the alarm is not offered at all.
final alarmSupportedProvider = Provider<bool>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
);

final _androidAlarmsProvider = Provider<AndroidAlarms>(
  (ref) => AndroidAlarms(),
);

final alarmSchedulerProvider = Provider<AlarmScheduler>(
  (ref) => ref.watch(_androidAlarmsProvider),
);
final alarmAccessProvider = Provider<AlarmAccess>(
  (ref) => ref.watch(_androidAlarmsProvider),
);
final alarmRingerProvider = Provider<AlarmRinger>(
  (ref) => ref.watch(_androidAlarmsProvider),
);
final soundPreviewProvider = Provider<SoundPreview>(
  (ref) => ref.watch(_androidAlarmsProvider),
);

final alarmRepositoryProvider = Provider<AlarmRepository>(
  (ref) => AlarmRepository(ref.watch(sharedPreferencesProvider)),
);

// --- Fajr ---------------------------------------------------------------------

/// Fajr for the coming year, or null until the place is known.
final fajrTableProvider = Provider<FajrTable?>((ref) {
  final place = ref.watch(placeProvider);
  if (place == null) return null;
  return FajrTable.from(FajrCalculator(place), ref.watch(todayProvider));
});

// --- The alarm -----------------------------------------------------------------

/// The Fajr alarm. Kept as it is changed: there is nothing to save by hand.
class AlarmNotifier extends Notifier<FajrAlarm> {
  /// Before the first time: off, at Fajr if that is known (the reader has
  /// used the Qibla compass), else at five.
  @override
  FajrAlarm build() =>
      ref.watch(alarmRepositoryProvider).load() ??
      FajrAlarm(
        enabled: false,
        minutes: 5 * 60,
        atFajr: ref.read(fajrTableProvider) != null,
      );

  DateTime get _now => ref.read(clockProvider)();

  /// Changes how it rings. On stays on, and off stays off.
  Future<void> change(FajrAlarm alarm) => _set(
    state.isOn(_now)
        ? alarm.switchedOn(_now, ref.read(fajrTableProvider))
        : alarm.copyWith(enabled: false),
  );

  /// Switches it on. Returns when it will ring.
  Future<DateTime> switchOn() async {
    final now = _now;
    final fajr = ref.read(fajrTableProvider);
    await _set(state.switchedOn(now, fajr));
    return state.nextRing(now, fajr);
  }

  Future<void> switchOff() => _set(state.copyWith(enabled: false));

  Future<void> _set(FajrAlarm alarm) async {
    state = alarm;
    await ref.read(alarmRepositoryProvider).save(alarm);
  }
}

final alarmProvider = NotifierProvider<AlarmNotifier, FajrAlarm>(
  AlarmNotifier.new,
);

/// Keeps the phone's alarm in step with [alarmProvider], with Fajr and
/// with the app's language. Watched while the app runs.
final alarmSyncProvider = FutureProvider<void>((ref) async {
  if (!ref.watch(alarmSupportedProvider)) return;
  final alarm = ref.watch(alarmProvider);
  final fajr = ref.watch(fajrTableProvider);
  final language = ref.watch(
    settingsControllerProvider.select((s) => s.languageCode),
  );
  final l10n = lookupAppLocalizations(appLocaleFor(language));
  await ref
      .watch(alarmSchedulerProvider)
      .schedule(
        [alarm],
        fajr: fajr,
        texts: (
          channel: l10n.fajrAlarm,
          title: l10n.fajrAlarm,
          body: l10n.alarmNotificationBody,
          snoozed: l10n.alarmSnoozedUntil,
        ),
      );
});

/// What the phone still has to allow. Invalidate after a visit to the
/// system settings.
final alarmNeedsProvider = FutureProvider.autoDispose<List<AlarmNeed>>((
  ref,
) async {
  final needs = await ref.watch(alarmAccessProvider).missing();
  return [
    for (final need in needs)
      if (need != AlarmNeed.lockScreen ||
          !ref.read(alarmRepositoryProvider).lockScreenTipDone)
        need,
  ];
});

// --- Ringing ------------------------------------------------------------------

/// The id of the alarm that is ringing, or null.
class RingingNotifier extends Notifier<int?> {
  @override
  int? build() {
    if (!ref.watch(alarmSupportedProvider)) return null;
    final changes = ref
        .watch(alarmRingerProvider)
        .changes
        .listen((id) => state = id);
    ref.onDispose(changes.cancel);
    refresh();
    return null;
  }

  /// Asks the phone: an alarm may have started the app, or rung while it
  /// was in the background.
  Future<void> refresh() async {
    if (!ref.read(alarmSupportedProvider)) return;
    try {
      final id = await ref.read(alarmRingerProvider).ringing();
      if (ref.mounted) state = id;
    } on PlatformException {
      // Nothing to show; the notification is still there.
    } on MissingPluginException {
      // A platform without the alarm's native side (tests).
    }
  }

  Future<void> turnOff() => ref.read(alarmRingerProvider).turnOff();
  Future<void> snooze() => ref.read(alarmRingerProvider).snooze();
}

final ringingAlarmProvider = NotifierProvider<RingingNotifier, int?>(
  RingingNotifier.new,
);
