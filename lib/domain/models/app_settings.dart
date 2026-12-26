import 'package:meta/meta.dart';

import '../daily/daily_content.dart';
import '../quick_access.dart';
import 'reciter.dart';

/// The reader's appearance choice.
enum AppThemeMode { system, light, dark, sepia }

/// The bundled fonts for Quranic text. Each one draws every character of the
/// text it is paired with (checked by test/core/quran_fonts_test.dart).
///
/// A saved name that is no longer listed (a font since removed) loads as the
/// default.
enum QuranFont { kfgqpcNastaleeq, indoPakNastaleeq, scheherazadeNew }

/// How Urdu translations are drawn: Nastaliq, the script Urdu readers learn
/// and print in, or the device's Naskh font.
enum UrduFont { nastaliq, naskh }

/// The UI languages the app ships. `null` in [AppSettings.languageCode] means
/// "follow the device".
abstract final class AppLanguages {
  static const List<String> supported = ['en', 'ur', 'ar'];
}

/// Every user preference, immutable. Persisted by `SettingsRepository`.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.quranFont = QuranFont.indoPakNastaleeq,
    this.urduFont = UrduFont.naskh,
    this.languageCode,
    this.arabicFontSize = 30,
    this.translationFontSize = 18,
    this.mushafFontSize = 24,
    this.showTranslation = true,
    this.showMarkers = true,
    this.keepScreenAwake = true,
    this.translationIds = const ['ur.maududi'],
    this.recitationMode = RecitationMode.arabicThenUrdu,
    this.reciterId = Reciters.defaultArabicId,
    this.urduReciterId = Reciters.defaultUrduId,
    this.showDailyCard = true,
    this.dailyContentMode = DailyContentMode.both,
    this.showHadithArabic = false,
    this.hijriAdjustment = 0,
    this.playbackSpeed = 1,
    this.downloadOnWifiOnly = false,
    this.dailyReminder = true,
    this.reminderMinutes = 9 * 60,
    this.hadithArabic = true,
    this.hadithUrdu = true,
    this.hadithEnglish = false,
    this.autoDownloadSmartSearch = true,
    this.quickAccess = QuickAccessItem.defaults,
    this.voiceLanguage,
  });

  /// The defaults, for "Reset to default".
  static const defaults = AppSettings();

  /// Recitation speeds offered in the player.
  static const List<double> playbackSpeeds = [0.75, 1, 1.25, 1.5];

  /// How far the Hijri date may be moved to match local moon sighting.
  static const int maxHijriAdjustment = 2;

  static const double minArabicFontSize = 20;
  static const double maxArabicFontSize = 44;
  static const double minTranslationFontSize = 13;
  static const double maxTranslationFontSize = 26;

  final AppThemeMode themeMode;

  /// Font for Quranic text (IndoPak Nastaleeq by default).
  final QuranFont quranFont;

  /// Font for Urdu translations and hadith.
  final UrduFont urduFont;

  /// One of [AppLanguages.supported], or null to follow the device.
  final String? languageCode;

  final double arabicFontSize;
  final double translationFontSize;

  /// The mushaf view's Arabic, set apart from the readers': a page reads
  /// best smaller, as printed. Same range as [arabicFontSize].
  final double mushafFontSize;

  /// False is "Arabic only" mode.
  final bool showTranslation;

  /// Juz / hizb / page markers in the readers.
  final bool showMarkers;

  final bool keepScreenAwake;

  /// Selected translation editions, in display order.
  final List<String> translationIds;

  /// What the audio player recites: Arabic, Urdu, or both per verse.
  final RecitationMode recitationMode;

  /// The Arabic reciter ([Reciters.arabic]) and the Urdu translation
  /// recording ([Reciters.urdu]).
  final String reciterId;
  final String urduReciterId;

  /// The Ayah / Hadith of the Day card on the home screen.
  final bool showDailyCard;
  final DailyContentMode dailyContentMode;

  /// The hadith's Arabic matn above its translation. Off by default: most
  /// readers read the translation, and the card stays short.
  final bool showHadithArabic;

  /// Days added to the calculated Hijri date, -[maxHijriAdjustment] to
  /// +[maxHijriAdjustment], so it matches the local moon sighting.
  final int hijriAdjustment;

  /// Recitation speed, one of [playbackSpeeds].
  final double playbackSpeed;

  /// Recitation downloads wait for Wi-Fi (or Ethernet) when true.
  final bool downloadOnWifiOnly;

  /// A notification each day with the Ayah / Hadith of the Day.
  final bool dailyReminder;

  /// When it comes, in minutes after midnight, local time.
  final int reminderMinutes;

  /// Which texts of a hadith the Hadith tab shows. At least one is on.
  final bool hadithArabic;
  final bool hadithUrdu;
  final bool hadithEnglish;

  /// Smart search's pack is fetched in the background, on Wi-Fi only.
  final bool autoDownloadSmartSearch;

  /// The home screen's shortcuts, in the reader's own order.
  final List<QuickAccessItem> quickAccess;

  /// The language spoken to voice search, one of [AppLanguages.supported];
  /// null until it is first used.
  final String? voiceLanguage;

  Reciter get reciter => Reciters.arabicById(reciterId);
  Reciter get urduReciter => Reciters.urduById(urduReciterId);

  /// The recordings [recitationMode] plays, in order.
  List<Reciter> get activeReciters => [
    if (recitationMode.includesArabic) reciter,
    if (recitationMode.includesUrdu) urduReciter,
  ];

  /// The editions actually rendered: none in Arabic-only mode.
  List<String> get visibleTranslationIds =>
      showTranslation ? translationIds : const [];

  AppSettings copyWith({
    AppThemeMode? themeMode,
    QuranFont? quranFont,
    UrduFont? urduFont,
    String? Function()? languageCode,
    double? arabicFontSize,
    double? translationFontSize,
    double? mushafFontSize,
    bool? showTranslation,
    bool? showMarkers,
    bool? keepScreenAwake,
    List<String>? translationIds,
    RecitationMode? recitationMode,
    String? reciterId,
    String? urduReciterId,
    bool? showDailyCard,
    DailyContentMode? dailyContentMode,
    bool? showHadithArabic,
    int? hijriAdjustment,
    double? playbackSpeed,
    bool? downloadOnWifiOnly,
    bool? dailyReminder,
    int? reminderMinutes,
    bool? hadithArabic,
    bool? hadithUrdu,
    bool? hadithEnglish,
    bool? autoDownloadSmartSearch,
    List<QuickAccessItem>? quickAccess,
    String? voiceLanguage,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    quranFont: quranFont ?? this.quranFont,
    urduFont: urduFont ?? this.urduFont,
    languageCode: languageCode != null ? languageCode() : this.languageCode,
    arabicFontSize: arabicFontSize ?? this.arabicFontSize,
    translationFontSize: translationFontSize ?? this.translationFontSize,
    mushafFontSize: mushafFontSize ?? this.mushafFontSize,
    showTranslation: showTranslation ?? this.showTranslation,
    showMarkers: showMarkers ?? this.showMarkers,
    keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    translationIds: translationIds ?? this.translationIds,
    recitationMode: recitationMode ?? this.recitationMode,
    reciterId: reciterId ?? this.reciterId,
    urduReciterId: urduReciterId ?? this.urduReciterId,
    showDailyCard: showDailyCard ?? this.showDailyCard,
    dailyContentMode: dailyContentMode ?? this.dailyContentMode,
    showHadithArabic: showHadithArabic ?? this.showHadithArabic,
    hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
    playbackSpeed: playbackSpeed ?? this.playbackSpeed,
    downloadOnWifiOnly: downloadOnWifiOnly ?? this.downloadOnWifiOnly,
    dailyReminder: dailyReminder ?? this.dailyReminder,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    hadithArabic: hadithArabic ?? this.hadithArabic,
    hadithUrdu: hadithUrdu ?? this.hadithUrdu,
    hadithEnglish: hadithEnglish ?? this.hadithEnglish,
    autoDownloadSmartSearch:
        autoDownloadSmartSearch ?? this.autoDownloadSmartSearch,
    quickAccess: quickAccess ?? this.quickAccess,
    voiceLanguage: voiceLanguage ?? this.voiceLanguage,
  );
}
