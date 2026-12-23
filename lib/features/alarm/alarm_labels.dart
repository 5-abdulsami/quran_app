import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/alarm/alarm_platform.dart';
import '../../domain/alarm/fajr_alarm.dart';
import '../../l10n/generated/app_localizations.dart';

/// Localised labels and icons for the alarm's choices.
extension AlarmLabels on AppLocalizations {
  String wakeTask(WakeTask task) => switch (task) {
    WakeTask.phrase => alarmTaskPhrase,
    WakeTask.shake => alarmTaskShake,
    WakeTask.ayah => alarmTaskAyah,
  };

  String wakeTaskHint(WakeTask task) => switch (task) {
    WakeTask.phrase => alarmTaskPhraseHint,
    WakeTask.shake => alarmTaskShakeHint,
    WakeTask.ayah => alarmTaskAyahHint,
  };

  String sound(AlarmSound sound) => switch (sound) {
    AlarmSound.adhan => soundAdhan,
    AlarmSound.chimes => soundChimes,
    AlarmSound.sunrise => soundSunrise,
    AlarmSound.marimba => soundMarimba,
    AlarmSound.bell => soundBell,
    AlarmSound.beep => soundBeep,
    AlarmSound.phone => soundPhone,
  };

  String alarmNeed(AlarmNeed need) => switch (need) {
    AlarmNeed.exactAlarms => alarmNeedExact,
    AlarmNeed.notifications => alarmNeedNotifications,
    AlarmNeed.fullScreen => alarmNeedFullScreen,
    AlarmNeed.volume => alarmNeedVolume,
    AlarmNeed.lockScreen => alarmNeedLockScreen,
  };

  /// "Mon", for [DateTime.monday].
  String weekday(int day) =>
      // 1 January 2024 was a Monday.
      DateFormat.E(localeName).format(DateTime(2024, 1, day));

  /// "Monday", for [DateTime.monday].
  String weekdayName(int day) =>
      DateFormat.EEEE(localeName).format(DateTime(2024, 1, day));

  /// "Every day", "Once" or "Mon, Tue, Fri".
  String repeat(Set<int> days) => switch (days.length) {
    0 => alarmOnce,
    7 => alarmEveryDay,
    _ => (days.toList()..sort()).map(weekday).join(', '),
  };

  /// How long until [ring].
  String ringsIn(DateTime ring, DateTime now) {
    // Up to the next minute, as a clock without seconds shows it.
    final minutes = (ring.difference(now).inSeconds / 60).ceil();
    return alarmRingsIn(minutes ~/ 60, minutes % 60);
  }
}

IconData wakeTaskIcon(WakeTask task) => switch (task) {
  WakeTask.phrase => Icons.keyboard_outlined,
  WakeTask.shake => Icons.vibration,
  WakeTask.ayah => Icons.auto_stories_outlined,
};

/// [minutes] after midnight, as the phone shows times.
String formatMinutes(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
