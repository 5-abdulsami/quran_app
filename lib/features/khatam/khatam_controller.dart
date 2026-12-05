import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/khatam/khatam_plan.dart';
import '../../domain/models/ayah.dart';
import '../../providers.dart';
import '../daily/daily_providers.dart';
import '../stats/reading_stats.dart';

/// Keeps the Khatam plan in SharedPreferences, as JSON.
class KhatamRepository {
  KhatamRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'khatam.plan';

  KhatamPlan? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return KhatamPlan.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  Future<void> save(KhatamPlan? plan) => plan == null
      ? _prefs.remove(_key)
      : _prefs.setString(_key, jsonEncode(plan.toJson()));
}

final khatamRepositoryProvider = Provider<KhatamRepository>(
  (ref) => KhatamRepository(ref.watch(sharedPreferencesProvider)),
);

/// The current plan, or null when none is running.
class KhatamController extends Notifier<KhatamPlan?> {
  @override
  KhatamPlan? build() => ref.watch(khatamRepositoryProvider).load();

  Future<void> _set(KhatamPlan? plan) async {
    state = plan;
    await ref.read(khatamRepositoryProvider).save(plan);
  }

  /// A new plan from today, replacing any other.
  Future<void> start(int days) => _set(
    KhatamPlan(
      start: ref.read(todayProvider),
      days: days.clamp(KhatamPlan.minDays, KhatamPlan.maxDays),
    ),
  );

  Future<void> toggle(int index) async {
    final plan = state;
    if (plan == null) return;
    final next = plan.toggled(index);
    await _set(next);
    final log = ref.read(readingLogProvider.notifier);
    // A reading ticked off is a day read; the last one, a Khatam.
    if (next.done.contains(index)) await log.markReadToday();
    if (next.finished != plan.finished) {
      await log.countKhatam(next.finished ? 1 : -1);
    }
  }

  /// Ticks off the next reading.
  Future<void> markNextRead() async {
    final next = state?.next;
    if (next != null) await toggle(next.index);
  }

  Future<void> end() => _set(null);
}

final khatamControllerProvider =
    NotifierProvider<KhatamController, KhatamPlan?>(KhatamController.new);

/// Where a reading begins and ends: its first and last verse.
final khatamPortionVersesProvider = FutureProvider.autoDispose
    .family<(Ayah, Ayah)?, (int, int)>((ref, pages) async {
      final quran = ref.watch(quranRepositoryProvider);
      final (first, last) = await (
        quran.pageAyahs(pages.$1),
        quran.pageAyahs(pages.$2),
      ).wait;
      if (first.isEmpty || last.isEmpty) return null;
      return (first.first, last.last);
    });
