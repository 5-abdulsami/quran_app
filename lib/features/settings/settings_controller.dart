import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/daily/daily_content.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/reciter.dart';
import '../../domain/quick_access.dart';
import '../../providers.dart';

/// Holds the current [AppSettings] and persists every change.
class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> _update(AppSettings next) async {
    final previous = state;
    state = next;
    await ref.read(settingsRepositoryProvider).save(next, previous: previous);
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  Future<void> setQuranFont(QuranFont font) =>
      _update(state.copyWith(quranFont: font));

  Future<void> setUrduFont(UrduFont font) =>
      _update(state.copyWith(urduFont: font));

  Future<void> setLanguage(String? code) =>
      _update(state.copyWith(languageCode: () => code));

  Future<void> setArabicFontSize(double size) => _update(
    state.copyWith(
      arabicFontSize: size.clamp(
        AppSettings.minArabicFontSize,
        AppSettings.maxArabicFontSize,
      ),
    ),
  );

  Future<void> setTranslationFontSize(double size) => _update(
    state.copyWith(
      translationFontSize: size.clamp(
        AppSettings.minTranslationFontSize,
        AppSettings.maxTranslationFontSize,
      ),
    ),
  );

  Future<void> setMushafFontSize(double size) => _update(
    state.copyWith(
      mushafFontSize: size.clamp(
        AppSettings.minArabicFontSize,
        AppSettings.maxArabicFontSize,
      ),
    ),
  );

  /// The Arabic and the translation of the readers together, as a pinch does.
  /// The state stays the same object when neither size changes.
  Future<void> setReaderFontSizes({
    required double arabic,
    required double translation,
  }) async {
    final next = state.copyWith(
      arabicFontSize: arabic.clamp(
        AppSettings.minArabicFontSize,
        AppSettings.maxArabicFontSize,
      ),
      translationFontSize: translation.clamp(
        AppSettings.minTranslationFontSize,
        AppSettings.maxTranslationFontSize,
      ),
    );
    if (next.arabicFontSize == state.arabicFontSize &&
        next.translationFontSize == state.translationFontSize) {
      return;
    }
    await _update(next);
  }

  /// Restores the translation size and the Arabic size of the readers, or
  /// of the mushaf when [mushaf], to their defaults.
  Future<void> resetTextSizes({bool mushaf = false}) => _update(
    mushaf
        ? state.copyWith(
            mushafFontSize: AppSettings.defaults.mushafFontSize,
            translationFontSize: AppSettings.defaults.translationFontSize,
          )
        : state.copyWith(
            arabicFontSize: AppSettings.defaults.arabicFontSize,
            translationFontSize: AppSettings.defaults.translationFontSize,
          ),
  );

  Future<void> setVoiceLanguage(String code) =>
      _update(state.copyWith(voiceLanguage: code));

  Future<void> setShowTranslation({required bool show}) =>
      _update(state.copyWith(showTranslation: show));

  Future<void> setShowMarkers({required bool show}) =>
      _update(state.copyWith(showMarkers: show));

  Future<void> setKeepScreenAwake({required bool keepAwake}) =>
      _update(state.copyWith(keepScreenAwake: keepAwake));

  Future<void> setRecitationMode(RecitationMode mode) =>
      _update(state.copyWith(recitationMode: mode));

  Future<void> setReciter(Reciter reciter) => _update(
    reciter.language == 'ur'
        ? state.copyWith(urduReciterId: reciter.id)
        : state.copyWith(reciterId: reciter.id),
  );

  Future<void> setShowDailyCard({required bool show}) =>
      _update(state.copyWith(showDailyCard: show));

  Future<void> setDailyContentMode(DailyContentMode mode) =>
      _update(state.copyWith(dailyContentMode: mode));

  Future<void> setShowHadithArabic({required bool show}) =>
      _update(state.copyWith(showHadithArabic: show));

  Future<void> setHijriAdjustment(int days) => _update(
    state.copyWith(
      hijriAdjustment: days.clamp(
        -AppSettings.maxHijriAdjustment,
        AppSettings.maxHijriAdjustment,
      ),
    ),
  );

  Future<void> setPlaybackSpeed(double speed) => _update(
    state.copyWith(
      playbackSpeed: AppSettings.playbackSpeeds.contains(speed)
          ? speed
          : AppSettings.defaults.playbackSpeed,
    ),
  );

  Future<void> setDownloadOnWifiOnly({required bool wifiOnly}) =>
      _update(state.copyWith(downloadOnWifiOnly: wifiOnly));

  Future<void> setAutoDownloadSmartSearch({required bool on}) =>
      _update(state.copyWith(autoDownloadSmartSearch: on));

  Future<void> setDailyReminder({required bool on}) =>
      _update(state.copyWith(dailyReminder: on));

  /// Shows or hides one of a hadith's texts; the last one shown stays.
  Future<void> setHadithTexts({bool? arabic, bool? urdu, bool? english}) {
    final next = state.copyWith(
      hadithArabic: arabic,
      hadithUrdu: urdu,
      hadithEnglish: english,
    );
    if (!next.hadithArabic && !next.hadithUrdu && !next.hadithEnglish) {
      return Future.value();
    }
    return _update(next);
  }

  /// [minutes] after midnight.
  Future<void> setReminderMinutes(int minutes) =>
      _update(state.copyWith(reminderMinutes: minutes.clamp(0, 24 * 60 - 1)));

  /// Hides every translation ("Arabic only"); the selection is kept.
  Future<void> showArabicOnly() =>
      _update(state.copyWith(showTranslation: false));

  /// Ticks or unticks one translation. Unticking the last one switches to
  /// Arabic only; ticking one from Arabic only shows exactly that one.
  Future<void> toggleTranslation(String id) {
    final ids = state.translationIds;
    if (!state.showTranslation) {
      return _update(
        state.copyWith(
          translationIds: List.unmodifiable([id]),
          showTranslation: true,
        ),
      );
    }
    if (!ids.contains(id)) {
      return _update(
        state.copyWith(translationIds: List.unmodifiable([...ids, id])),
      );
    }
    if (ids.length == 1) return showArabicOnly();
    return _update(
      state.copyWith(
        translationIds: List.unmodifiable(ids.where((e) => e != id)),
      ),
    );
  }

  /// Adds [item] at the front of quick access, where it is seen, or removes
  /// it.
  Future<void> toggleQuickAccess(QuickAccessItem item) {
    final items = state.quickAccess;
    return _update(
      state.copyWith(
        quickAccess: List.unmodifiable(
          items.contains(item)
              ? items.where((e) => e != item)
              : [item, ...items],
        ),
      ),
    );
  }

  /// Moves the quick-access item at [from] so that it ends up at [to].
  Future<void> moveQuickAccess(int from, int to) {
    final items = [...state.quickAccess];
    items.insert(to, items.removeAt(from));
    return _update(state.copyWith(quickAccess: List.unmodifiable(items)));
  }

  /// Replaces the ordered list of selected translation editions.
  Future<void> setTranslationIds(List<String> ids) =>
      _update(state.copyWith(translationIds: List.unmodifiable(ids)));
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
