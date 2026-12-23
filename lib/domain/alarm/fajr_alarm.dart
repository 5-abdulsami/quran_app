import 'package:meta/meta.dart';

import 'fajr_time.dart';

/// What has to be done to turn the alarm off.
enum WakeTask {
  /// Type a phrase without a mistake.
  phrase,

  /// Shake the phone.
  shake,

  /// Tap the words of an ayah in order.
  ayah;

  static WakeTask byName(Object? name) =>
      values.where((t) => t.name == name).firstOrNull ?? phrase;
}

/// What the alarm plays. The Android side has the sounds themselves
/// (AlarmPlayer.kt), under these names.
enum AlarmSound {
  adhan,
  chimes,
  sunrise,
  marimba,
  bell,
  beep,

  /// The phone's own alarm sound.
  phone;

  static AlarmSound byName(Object? name) =>
      values.where((s) => s.name == name).firstOrNull ?? adhan;
}

/// One alarm: when it rings, how it sounds and how it is turned off.
@immutable
class FajrAlarm {
  const FajrAlarm({
    required this.minutes,
    this.id = 1,
    this.enabled = true,
    this.atFajr = true,
    this.days = everyDay,
    this.task = WakeTask.phrase,
    this.sound = AlarmSound.adhan,
    this.snooze = true,
    this.snoozeMinutes = 10,
    this.onceAt,
  });

  /// From [toJson]. Throws a [FormatException] for anything else.
  factory FajrAlarm.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'minutes': final int minutes,
      'enabled': final bool enabled,
      'atFajr': final bool atFajr,
      'days': final List<Object?> days,
      'snooze': final bool snooze,
      'snoozeMinutes': final int snoozeMinutes,
    }) {
      final onceAt = json['onceAt'];
      return FajrAlarm(
        id: id,
        minutes: minutes.clamp(0, 1439),
        enabled: enabled,
        atFajr: atFajr,
        days: days.whereType<int>().where(everyDay.contains).toSet(),
        task: WakeTask.byName(json['task']),
        sound: AlarmSound.byName(json['sound']),
        snooze: snooze,
        snoozeMinutes: snoozeMinutes,
        onceAt: onceAt is int
            ? DateTime.fromMillisecondsSinceEpoch(onceAt)
            : null,
      );
    }
    throw const FormatException('Not an alarm');
  }

  /// [DateTime.monday] to [DateTime.sunday].
  static const everyDay = {1, 2, 3, 4, 5, 6, 7};
  static const snoozeChoices = [5, 10, 15, 20];

  final int id;

  /// After midnight. With [atFajr], used only while Fajr is not known.
  final int minutes;

  /// Switched on. One that rings once is over after [onceAt]: see [isOn].
  final bool enabled;

  /// Rings when Fajr begins, whenever that is each day.
  final bool atFajr;

  /// The weekdays it rings on; none for once only.
  final Set<int> days;
  final WakeTask task;
  final AlarmSound sound;
  final bool snooze;
  final int snoozeMinutes;

  /// When an alarm that does not repeat rings: set as it is switched on.
  final DateTime? onceAt;

  bool get repeats => days.isNotEmpty;

  /// Whether it will still ring.
  bool isOn(DateTime now) =>
      enabled && (repeats || (onceAt?.isAfter(now) ?? false));

  /// The time it rings on [day]'s date.
  int minutesOn(DateTime day, FajrTable? fajr) =>
      atFajr && fajr != null ? fajr.on(day) : minutes;

  /// When it next rings after [now], were it switched on now. The Android
  /// side works out the same (AlarmPlan.kt).
  DateTime nextRing(DateTime now, FajrTable? fajr) {
    for (var i = 0; ; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      if (repeats && !days.contains(day.weekday)) continue;
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        0,
        minutesOn(day, fajr),
      );
      if (at.isAfter(now)) return at;
    }
  }

  /// Switched on, to ring next after [now].
  FajrAlarm switchedOn(DateTime now, FajrTable? fajr) => copyWith(
    enabled: true,
    onceAt: () => repeats ? null : nextRing(now, fajr),
  );

  FajrAlarm copyWith({
    int? id,
    int? minutes,
    bool? enabled,
    bool? atFajr,
    Set<int>? days,
    WakeTask? task,
    AlarmSound? sound,
    bool? snooze,
    int? snoozeMinutes,
    DateTime? Function()? onceAt,
  }) => FajrAlarm(
    id: id ?? this.id,
    minutes: minutes ?? this.minutes,
    enabled: enabled ?? this.enabled,
    atFajr: atFajr ?? this.atFajr,
    days: days ?? this.days,
    task: task ?? this.task,
    sound: sound ?? this.sound,
    snooze: snooze ?? this.snooze,
    snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    onceAt: onceAt == null ? this.onceAt : onceAt(),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'minutes': minutes,
    'enabled': enabled,
    'atFajr': atFajr,
    'days': days.toList()..sort(),
    'task': task.name,
    'sound': sound.name,
    'snooze': snooze,
    'snoozeMinutes': snoozeMinutes,
    'onceAt': onceAt?.millisecondsSinceEpoch,
  };
}
