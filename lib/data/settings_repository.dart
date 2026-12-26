import 'package:shared_preferences/shared_preferences.dart';

import '../domain/daily/daily_content.dart';
import '../domain/models/app_settings.dart';
import '../domain/models/reciter.dart';
import '../domain/quick_access.dart';

/// Reads and writes [AppSettings] in SharedPreferences.
///
/// Every value is read defensively: a missing or malformed key falls back to
/// the default rather than failing app start.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _theme = 'settings.theme';
  static const _quranFont = 'settings.quranFont';
  static const _urduFont = 'settings.urduFont';
  static const _language = 'settings.language';
  static const _arabicSize = 'settings.arabicFontSize';
  static const _translationSize = 'settings.translationFontSize';
  static const _mushafSize = 'settings.mushafFontSize';
  static const _showTranslation = 'settings.showTranslation';
  static const _showMarkers = 'settings.showMarkers';
  static const _keepAwake = 'settings.keepScreenAwake';
  static const _translations = 'settings.translationIds';
  static const _recitationMode = 'settings.recitationMode';
  static const _reciter = 'settings.reciter';
  static const _urduReciter = 'settings.urduReciter';
  static const _showDailyCard = 'settings.daily.show';
  static const _dailyContentMode = 'settings.daily.content';
  static const _showHadithArabic = 'settings.daily.hadithArabic';
  static const _hijriAdjustment = 'settings.hijriAdjustment';
  static const _playbackSpeed = 'settings.recitation.speed';
  static const _wifiOnly = 'settings.recitation.wifiOnly';
  static const _reminder = 'settings.daily.reminder';
  static const _reminderMinutes = 'settings.daily.reminderMinutes';
  static const _hadithArabic = 'settings.hadith.arabic';
  static const _hadithUrdu = 'settings.hadith.urdu';
  static const _hadithEnglish = 'settings.hadith.english';
  static const _autoSmartSearch = 'settings.smartSearch.autoDownload';
  static const _quickAccess = 'settings.quickAccess';
  static const _voiceLanguage = 'settings.voiceLanguage';
  static const _recentSearches = 'search.recent';

  static const int maxRecentSearches = 10;

  AppSettings load() {
    const defaults = AppSettings.defaults;
    final language = _prefs.getString(_language);
    final voice = _prefs.getString(_voiceLanguage);
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_theme),
        orElse: () => defaults.themeMode,
      ),
      quranFont: QuranFont.values.firstWhere(
        (f) => f.name == _prefs.getString(_quranFont),
        orElse: () => defaults.quranFont,
      ),
      urduFont: UrduFont.values.firstWhere(
        (f) => f.name == _prefs.getString(_urduFont),
        orElse: () => defaults.urduFont,
      ),
      languageCode: AppLanguages.supported.contains(language) ? language : null,
      arabicFontSize: (_prefs.getDouble(_arabicSize) ?? defaults.arabicFontSize)
          .clamp(AppSettings.minArabicFontSize, AppSettings.maxArabicFontSize),
      translationFontSize:
          (_prefs.getDouble(_translationSize) ?? defaults.translationFontSize)
              .clamp(
                AppSettings.minTranslationFontSize,
                AppSettings.maxTranslationFontSize,
              ),
      mushafFontSize: (_prefs.getDouble(_mushafSize) ?? defaults.mushafFontSize)
          .clamp(AppSettings.minArabicFontSize, AppSettings.maxArabicFontSize),
      showTranslation:
          _prefs.getBool(_showTranslation) ?? defaults.showTranslation,
      showMarkers: _prefs.getBool(_showMarkers) ?? defaults.showMarkers,
      keepScreenAwake: _prefs.getBool(_keepAwake) ?? defaults.keepScreenAwake,
      translationIds:
          _prefs.getStringList(_translations) ?? defaults.translationIds,
      recitationMode: RecitationMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_recitationMode),
        orElse: () => defaults.recitationMode,
      ),
      // Unknown ids (a reciter since removed) fall back to the default.
      reciterId: Reciters.arabicById(
        _prefs.getString(_reciter) ?? defaults.reciterId,
      ).id,
      urduReciterId: Reciters.urduById(
        _prefs.getString(_urduReciter) ?? defaults.urduReciterId,
      ).id,
      showDailyCard: _prefs.getBool(_showDailyCard) ?? defaults.showDailyCard,
      dailyContentMode: DailyContentMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_dailyContentMode),
        orElse: () => defaults.dailyContentMode,
      ),
      showHadithArabic:
          _prefs.getBool(_showHadithArabic) ?? defaults.showHadithArabic,
      hijriAdjustment:
          (_prefs.getInt(_hijriAdjustment) ?? defaults.hijriAdjustment).clamp(
            -AppSettings.maxHijriAdjustment,
            AppSettings.maxHijriAdjustment,
          ),
      playbackSpeed:
          AppSettings.playbackSpeeds.contains(_prefs.getDouble(_playbackSpeed))
          ? _prefs.getDouble(_playbackSpeed)!
          : defaults.playbackSpeed,
      downloadOnWifiOnly:
          _prefs.getBool(_wifiOnly) ?? defaults.downloadOnWifiOnly,
      dailyReminder: _prefs.getBool(_reminder) ?? defaults.dailyReminder,
      reminderMinutes:
          (_prefs.getInt(_reminderMinutes) ?? defaults.reminderMinutes).clamp(
            0,
            24 * 60 - 1,
          ),
      hadithArabic: _prefs.getBool(_hadithArabic) ?? defaults.hadithArabic,
      hadithUrdu: _prefs.getBool(_hadithUrdu) ?? defaults.hadithUrdu,
      hadithEnglish: _prefs.getBool(_hadithEnglish) ?? defaults.hadithEnglish,
      autoDownloadSmartSearch:
          _prefs.getBool(_autoSmartSearch) ?? defaults.autoDownloadSmartSearch,
      quickAccess: _loadQuickAccess() ?? defaults.quickAccess,
      voiceLanguage: AppLanguages.supported.contains(voice) ? voice : null,
    );
  }

  /// The saved shortcuts, less any this version does not know; null when
  /// the reader never changed them.
  List<QuickAccessItem>? _loadQuickAccess() {
    final ids = _prefs.getStringList(_quickAccess);
    if (ids == null) return null;
    return List.unmodifiable({
      for (final id in ids) ?QuickAccessItem.tryParse(id),
    });
  }

  /// Persists [settings]. With [previous], only the values that differ are
  /// written: a slider drag then costs one write per step, not one per
  /// setting.
  Future<void> save(AppSettings settings, {AppSettings? previous}) async {
    bool changed<T>(T Function(AppSettings s) value) =>
        previous == null || value(previous) != value(settings);

    if (changed((s) => s.themeMode)) {
      await _prefs.setString(_theme, settings.themeMode.name);
    }
    if (changed((s) => s.quranFont)) {
      await _prefs.setString(_quranFont, settings.quranFont.name);
    }
    if (changed((s) => s.urduFont)) {
      await _prefs.setString(_urduFont, settings.urduFont.name);
    }
    if (changed((s) => s.languageCode)) {
      final language = settings.languageCode;
      if (language == null) {
        await _prefs.remove(_language);
      } else {
        await _prefs.setString(_language, language);
      }
    }
    if (changed((s) => s.arabicFontSize)) {
      await _prefs.setDouble(_arabicSize, settings.arabicFontSize);
    }
    if (changed((s) => s.translationFontSize)) {
      await _prefs.setDouble(_translationSize, settings.translationFontSize);
    }
    if (changed((s) => s.mushafFontSize)) {
      await _prefs.setDouble(_mushafSize, settings.mushafFontSize);
    }
    if (changed((s) => s.showTranslation)) {
      await _prefs.setBool(_showTranslation, settings.showTranslation);
    }
    if (changed((s) => s.showMarkers)) {
      await _prefs.setBool(_showMarkers, settings.showMarkers);
    }
    if (changed((s) => s.keepScreenAwake)) {
      await _prefs.setBool(_keepAwake, settings.keepScreenAwake);
    }
    // Lists compare by identity; copyWith keeps the same list when unchanged.
    if (changed((s) => s.translationIds)) {
      await _prefs.setStringList(_translations, settings.translationIds);
    }
    if (changed((s) => s.recitationMode)) {
      await _prefs.setString(_recitationMode, settings.recitationMode.name);
    }
    if (changed((s) => s.reciterId)) {
      await _prefs.setString(_reciter, settings.reciterId);
    }
    if (changed((s) => s.urduReciterId)) {
      await _prefs.setString(_urduReciter, settings.urduReciterId);
    }
    if (changed((s) => s.showDailyCard)) {
      await _prefs.setBool(_showDailyCard, settings.showDailyCard);
    }
    if (changed((s) => s.dailyContentMode)) {
      await _prefs.setString(_dailyContentMode, settings.dailyContentMode.name);
    }
    if (changed((s) => s.showHadithArabic)) {
      await _prefs.setBool(_showHadithArabic, settings.showHadithArabic);
    }
    if (changed((s) => s.hijriAdjustment)) {
      await _prefs.setInt(_hijriAdjustment, settings.hijriAdjustment);
    }
    if (changed((s) => s.playbackSpeed)) {
      await _prefs.setDouble(_playbackSpeed, settings.playbackSpeed);
    }
    if (changed((s) => s.downloadOnWifiOnly)) {
      await _prefs.setBool(_wifiOnly, settings.downloadOnWifiOnly);
    }
    if (changed((s) => s.dailyReminder)) {
      await _prefs.setBool(_reminder, settings.dailyReminder);
    }
    if (changed((s) => s.reminderMinutes)) {
      await _prefs.setInt(_reminderMinutes, settings.reminderMinutes);
    }
    if (changed((s) => s.hadithArabic)) {
      await _prefs.setBool(_hadithArabic, settings.hadithArabic);
    }
    if (changed((s) => s.hadithUrdu)) {
      await _prefs.setBool(_hadithUrdu, settings.hadithUrdu);
    }
    if (changed((s) => s.hadithEnglish)) {
      await _prefs.setBool(_hadithEnglish, settings.hadithEnglish);
    }
    if (changed((s) => s.autoDownloadSmartSearch)) {
      await _prefs.setBool(_autoSmartSearch, settings.autoDownloadSmartSearch);
    }
    if (settings.voiceLanguage case final voice?
        when changed((s) => s.voiceLanguage)) {
      await _prefs.setString(_voiceLanguage, voice);
    }
    if (changed((s) => s.quickAccess)) {
      await _prefs.setStringList(_quickAccess, [
        for (final item in settings.quickAccess) item.id,
      ]);
    }
  }

  /// Most recent first.
  List<String> recentSearches() =>
      _prefs.getStringList(_recentSearches) ?? const [];

  Future<List<String>> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return recentSearches();
    final updated = [
      trimmed,
      ...recentSearches().where((q) => q != trimmed),
    ].take(maxRecentSearches).toList();
    await _prefs.setStringList(_recentSearches, updated);
    return updated;
  }

  Future<void> clearRecentSearches() => _prefs.remove(_recentSearches);
}
