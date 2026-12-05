import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../core/quran/references.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../bookmarks/bookmark_providers.dart';
import '../daily/daily_providers.dart';
import '../reminder/daily_reminders.dart';
import '../settings/settings_controller.dart';

/// The app's link to its home screen widget. An interface so tests and
/// platforms without widgets need no plugin.
abstract interface class HomeWidgetBridge {
  /// Hands the widget its data and redraws it.
  Future<void> publish(
    Map<String, String> data, {
    required List<DateTime> refreshAt,
  });

  /// A widget tap that started the app, if one did.
  Future<Uri?> initialLaunch();

  /// Widget taps while the app is running.
  Stream<Uri?> get taps;
}

/// Android's widget (android/app/src/main/kotlin/.../DailyWidgetProvider.kt).
class AndroidHomeWidget implements HomeWidgetBridge {
  static const _provider = 'DailyWidgetProvider';

  @override
  Future<void> publish(
    Map<String, String> data, {
    required List<DateTime> refreshAt,
  }) async {
    for (final MapEntry(:key, :value) in data.entries) {
      await HomeWidget.saveWidgetData<String>(key, value);
    }
    await HomeWidget.updateWidget(androidName: _provider);
    // Redrawn just after each midnight, so the widget turns the page on its
    // own even if the app is not opened.
    await HomeWidget.scheduleWidgetUpdates(refreshAt, androidName: _provider);
  }

  @override
  Future<Uri?> initialLaunch() => HomeWidget.initiallyLaunchedFromHomeWidget();

  @override
  Stream<Uri?> get taps => HomeWidget.widgetClicked;
}

/// Does nothing: no home screen widget here.
class NoHomeWidget implements HomeWidgetBridge {
  const NoHomeWidget();

  @override
  Future<void> publish(
    Map<String, String> data, {
    required List<DateTime> refreshAt,
  }) async {}

  @override
  Future<Uri?> initialLaunch() async => null;

  @override
  Stream<Uri?> get taps => const Stream.empty();
}

final homeWidgetBridgeProvider = Provider<HomeWidgetBridge>(
  (ref) => Platform.isAndroid ? AndroidHomeWidget() : const NoHomeWidget(),
);

/// How many days of the daily text the widget carries.
const homeWidgetDays = 14;

/// The scheme of the widget's links into the app.
const homeWidgetScheme = 'quranurdu';

/// A widget link that opens [location] in the app.
Uri homeWidgetLink(String location) => Uri(
  scheme: homeWidgetScheme,
  host: 'open',
  queryParameters: {'to': location},
);

/// Where a widget link leads, or null for one that just opens the app.
String? homeWidgetTarget(Uri? uri) {
  if (uri == null || uri.scheme != homeWidgetScheme || uri.host != 'open') {
    return null;
  }
  final to = uri.queryParameters['to'];
  return to != null && to.startsWith('/') ? to : null;
}

/// What the widget shows, keyed as DailyWidgetProvider reads it.
Map<String, String> homeWidgetData({
  required AppLocalizations l10n,
  required List<DailyText> days,
  required ReadingPosition? position,
  required List<Surah> surahs,
}) {
  final verse = position == null ? null : parseVerseKey(position.verseKey);
  final surah = verse == null ? null : surahs.elementAtOrNull(verse.surah - 1);
  final String place;
  final String location;
  if (position != null && verse != null && surah != null) {
    place = '${surah.nameSimple} · ${position.verseKey}';
    location = switch (position.mode) {
      ReadingMode.surah => AppRoutes.surah(verse.surah, ayah: verse.ayah),
      ReadingMode.juz => AppRoutes.juz(
        position.ref,
        verseKey: position.verseKey,
      ),
      ReadingMode.page => AppRoutes.mushaf(
        page: position.ref,
        verseKey: position.verseKey,
      ),
    };
  } else {
    place = surahs.isEmpty ? '' : surahs.first.nameSimple;
    location = AppRoutes.surah(1);
  }

  String date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  return {
    'daily.entries': jsonEncode([
      for (final d in days)
        {
          'date': date(d.day),
          'label': d.label,
          'ref': d.reference,
          'text': d.text,
        },
    ]),
    'continue.title': l10n.continueReading,
    'continue.place': place,
    'continue.link': homeWidgetLink(location).toString(),
    'empty.text': l10n.appTitle,
  };
}

/// Keeps the widget in step with the daily card and the place last read.
/// Listened to at the app root.
final homeWidgetSyncProvider = FutureProvider<void>((ref) async {
  final settings = ref.watch(
    settingsControllerProvider.select(
      (s) => (
        mode: s.dailyContentMode,
        hijri: s.hijriAdjustment,
        translations: s.translationIds,
        language: s.languageCode,
      ),
    ),
  );
  final today = ref.watch(todayProvider);
  final position = await ref.watch(mostRecentPositionProvider.future);
  final surahs = await ref.watch(surahsProvider.future);
  final l10n = lookupAppLocalizations(appLocaleFor(settings.language));
  final planner = ReminderPlanner(
    catalogue: await ref.read(dailyContentRepositoryProvider).catalogue(),
    quran: ref.read(quranRepositoryProvider),
    l10n: l10n,
  );
  final days = await planner.texts(
    from: today,
    settings: ref.read(settingsControllerProvider),
    count: homeWidgetDays,
  );
  await ref
      .read(homeWidgetBridgeProvider)
      .publish(
        homeWidgetData(
          l10n: l10n,
          days: days,
          position: position,
          surahs: surahs,
        ),
        refreshAt: [
          for (var i = 1; i <= homeWidgetDays; i++)
            DateTime(today.year, today.month, today.day + i, 0, 1),
        ],
      );
});
