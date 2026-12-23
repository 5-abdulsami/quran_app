// What the alarm needs of the phone. The ringing itself is native (Android's
// kotlin/.../alarm), so that it works with the app closed. Each interface is
// one job, so that a screen depends on no more than it uses and tests need
// no platform.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

import '../../domain/alarm/fajr_alarm.dart';
import '../../domain/alarm/fajr_time.dart';

/// The alarm notifications' wording.
typedef AlarmTexts = ({
  String channel,
  String title,
  String body,

  /// Before the time: "Snoozed until".
  String snoozed,
});

/// Something the phone must allow for the alarm to ring as it should.
enum AlarmNeed {
  exactAlarms,
  notifications,

  /// To open over the lock screen.
  fullScreen,

  /// The phone's alarm volume is at zero.
  volume,

  /// Some makers have a switch of their own for the lock screen, which an
  /// app cannot read.
  lockScreen,
}

/// Sets the alarms to ring.
abstract interface class AlarmScheduler {
  /// Replaces everything set before with [alarms].
  Future<void> schedule(
    List<FajrAlarm> alarms, {
    required FajrTable? fajr,
    required AlarmTexts texts,
  });
}

/// What the phone allows.
abstract interface class AlarmAccess {
  /// What is missing, the most important first.
  Future<List<AlarmNeed>> missing();

  /// Opens the system settings page for [need].
  Future<void> openSettings(AlarmNeed need);
}

/// The alarm that is ringing.
abstract interface class AlarmRinger {
  /// Its id, or null when none is.
  Future<int?> ringing();

  /// [ringing], each time it changes.
  Stream<int?> get changes;

  Future<void> turnOff();
  Future<void> snooze();
}

/// Lets the reader hear a sound before choosing it.
abstract interface class SoundPreview {
  Future<void> play(AlarmSound sound);
  Future<void> stop();
}

/// All of it, over the "quran_app/alarm" channel (AlarmBridge.kt).
class AndroidAlarms
    implements AlarmScheduler, AlarmAccess, AlarmRinger, SoundPreview {
  AndroidAlarms() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'ringing') _changes.add(call.arguments as int?);
    });
  }

  static const _channel = MethodChannel('quran_app/alarm');
  final _changes = StreamController<int?>.broadcast();

  @override
  Future<void> schedule(
    List<FajrAlarm> alarms, {
    required FajrTable? fajr,
    required AlarmTexts texts,
  }) => _channel.invokeMethod(
    'schedule',
    jsonEncode(planJson(alarms, fajr: fajr, texts: texts)),
  );

  /// The plan as AlarmPlan.kt reads it. One that rings once is sent even
  /// after its time, so that it can still be snoozed.
  @visibleForTesting
  static Map<String, Object?> planJson(
    List<FajrAlarm> alarms, {
    required FajrTable? fajr,
    required AlarmTexts texts,
  }) => {
    'alarms': [
      for (final a in alarms)
        if (a.enabled)
          {
            'id': a.id,
            'minutes': a.atFajr && fajr != null ? null : a.minutes,
            'days': a.days.toList()..sort(),
            'onceAt': a.repeats ? null : a.onceAt?.millisecondsSinceEpoch,
            'sound': a.sound.name,
            'snooze': a.snooze ? a.snoozeMinutes : 0,
          },
    ],
    'fajr': fajr?.minutes ?? const <int>[],
    'texts': {
      'channel': texts.channel,
      'title': texts.title,
      'body': texts.body,
      'snoozed': texts.snoozed,
    },
  };

  @override
  Future<List<AlarmNeed>> missing() async {
    final access = await _channel.invokeMapMethod<String, bool>('access');
    bool has(String key) => access?[key] ?? true;
    return [
      if (!has('exactAlarms')) AlarmNeed.exactAlarms,
      if (!has('notifications')) AlarmNeed.notifications,
      if (!has('fullScreen')) AlarmNeed.fullScreen,
      if (!has('volume')) AlarmNeed.volume,
      if (access?['restrictsLockScreen'] ?? false) AlarmNeed.lockScreen,
    ];
  }

  @override
  Future<void> openSettings(AlarmNeed need) =>
      _channel.invokeMethod('openSettings', need.name);

  @override
  Future<int?> ringing() => _channel.invokeMethod<int>('ringing');

  @override
  Stream<int?> get changes => _changes.stream;

  @override
  Future<void> turnOff() => _channel.invokeMethod('turnOff');

  @override
  Future<void> snooze() => _channel.invokeMethod('snooze');

  @override
  Future<void> play(AlarmSound sound) =>
      _channel.invokeMethod('preview', sound.name);

  @override
  Future<void> stop() => _channel.invokeMethod('stopPreview');
}
