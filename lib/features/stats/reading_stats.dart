import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/stats/reading_log.dart';
import '../../providers.dart';

/// Keeps the [ReadingLog] in SharedPreferences, as JSON.
class ReadingLogRepository {
  ReadingLogRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'stats.readingLog';

  ReadingLog load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return ReadingLog.empty;
    try {
      return ReadingLog.fromJson(jsonDecode(raw));
    } on FormatException {
      return ReadingLog.empty;
    }
  }

  Future<void> save(ReadingLog log) =>
      _prefs.setString(_key, jsonEncode(log.toJson()));
}

final readingLogRepositoryProvider = Provider<ReadingLogRepository>(
  (ref) => ReadingLogRepository(ref.watch(sharedPreferencesProvider)),
);

/// The reader's log: time spent reading, days read, Khatams completed.
class ReadingLogController extends Notifier<ReadingLog> {
  @override
  ReadingLog build() => ref.watch(readingLogRepositoryProvider).load();

  Future<void> _set(ReadingLog log) async {
    if (identical(log, state)) return;
    state = log;
    await ref.read(readingLogRepositoryProvider).save(log);
  }

  DateTime get _now => ref.read(clockProvider)();

  /// [seconds] more reading, today.
  Future<void> addReading(int seconds) => _set(state.add(_now, seconds));

  /// Today counted as a day read (a Khatam reading ticked off).
  Future<void> markReadToday() => _set(state.markRead(_now));

  /// One more (or, if a reading is unticked again, one fewer) Khatam.
  Future<void> countKhatam(int change) =>
      _set(state.withKhatams(state.khatams + change));

  Future<void> clear() => _set(ReadingLog.empty);
}

final readingLogProvider = NotifierProvider<ReadingLogController, ReadingLog>(
  ReadingLogController.new,
);

/// Counts the time a reading screen is open, while the app is in front, in
/// the [ReadingLog]: noted every [_flushEvery] and when the screen closes.
mixin TimesReading<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Read once: `ref` can no longer be used in dispose.
  late final ProviderContainer _logContainer = ProviderScope.containerOf(
    context,
    listen: false,
  );
  AppLifecycleListener? _lifecycle;
  Timer? _flush;
  DateTime? _since;

  static const _flushEvery = Duration(seconds: 30);

  DateTime get _now => _logContainer.read(clockProvider)();

  @override
  void initState() {
    super.initState();
    _logContainer; // Resolved now, for dispose.
    _since = _now;
    _flush = Timer.periodic(_flushEvery, (_) => _note());
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          _since ??= _now;
        } else {
          // Hidden or paused: what was read so far counts; the rest waits.
          _note(stop: true);
        }
      },
    );
  }

  void _note({bool stop = false}) {
    final since = _since;
    if (since == null) return;
    final now = _now;
    _since = stop ? null : now;
    final seconds = now.difference(since).inSeconds;
    if (seconds > 0) {
      // Not now: this can run while the widget tree is building or being
      // torn down (dispose), when Riverpod forbids changing a provider. The
      // container outlives the screen, so the note lands a moment later.
      final log = _logContainer.read(readingLogProvider.notifier);
      Future(() => log.addReading(seconds)).ignore();
    }
  }

  @override
  void dispose() {
    _note(stop: true);
    _flush?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }
}
