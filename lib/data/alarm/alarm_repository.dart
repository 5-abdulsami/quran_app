import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/alarm/fajr_alarm.dart';

/// Keeps the Fajr alarm in SharedPreferences.
class AlarmRepository {
  AlarmRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _alarmKey = 'alarm.fajr';
  static const _lockScreenTipKey = 'alarm.lockScreenTip.done';

  /// The alarm as last saved; null before the first time.
  FajrAlarm? load() {
    final raw = _prefs.getString(_alarmKey);
    if (raw == null) return null;
    try {
      return FajrAlarm.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  Future<void> save(FajrAlarm alarm) =>
      _prefs.setString(_alarmKey, jsonEncode(alarm.toJson()));

  /// Whether the reader has dealt with the lock screen tip.
  bool get lockScreenTipDone => _prefs.getBool(_lockScreenTipKey) ?? false;

  Future<void> setLockScreenTipDone() =>
      _prefs.setBool(_lockScreenTipKey, true);
}
