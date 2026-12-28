// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dar ul Haq';

  @override
  String get navHome => 'Home';

  @override
  String get navSurahs => 'Surahs';

  @override
  String get navJuz => 'Juz';

  @override
  String get navQuran => 'Quran';

  @override
  String get navHadith => 'Hadith';

  @override
  String get compilerBukhari => 'Imam Muhammad ibn Ismail al-Bukhari';

  @override
  String get compilerMuslim => 'Imam Muslim ibn al-Hajjaj';

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hadith',
      one: '1 hadith',
    );
    return '$_temp0';
  }

  @override
  String hadithDownloadSize(String size) {
    return 'Download · $size';
  }

  @override
  String hadithDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get hadithPreparing => 'Preparing…';

  @override
  String get hadithDownloadOffline =>
      'No internet connection. Connect and try again.';

  @override
  String get hadithDownloadUnavailable =>
      'This collection is not available to download right now. Please try again later.';

  @override
  String get hadithDownloadDamaged =>
      'The download did not complete. Please try again.';

  @override
  String get hadithRemove => 'Remove download';

  @override
  String hadithRemoveConfirm(String name) {
    return 'Remove $name from this device? You can download it again any time.';
  }

  @override
  String hadithBookNumber(int number) {
    return 'Book $number';
  }

  @override
  String get goToHadith => 'Go to hadith';

  @override
  String get goToHadithHint => 'Hadith number, e.g. 1 or 8a';

  @override
  String hadithNotFound(String name) {
    return 'No hadith with that number in $name.';
  }

  @override
  String get hadithSearchHint => 'Bukhari 2559, Muslim 812a, or words';

  @override
  String get hadithSearchEmpty => 'No hadith found.';

  @override
  String get hadithSearchNeedsDownload =>
      'Download a collection to search its hadith.';

  @override
  String get hadithNoUrdu =>
      'An Urdu translation of this narration is not available yet.';

  @override
  String hadithNotDownloaded(String name) {
    return 'Download $name to read it here.';
  }

  @override
  String get hadithTexts => 'Texts';

  @override
  String get gradeSahih => 'Sahih';

  @override
  String get gradeHasan => 'Hasan';

  @override
  String get gradeDaif => 'Da‘if';

  @override
  String get bookmarkHadith => 'Bookmark hadith';

  @override
  String get noHadithBookmarks =>
      'No bookmarked hadith yet. Tap the bookmark on any hadith to keep it here.';

  @override
  String get hadithChapter => 'Chapter';

  @override
  String get hadithCollectionsCredit =>
      'Sahih al-Bukhari and Sahih Muslim: Arabic text and English translations (Muhammad Muhsin Khan; Abdul Hamid Siddiqui) from sunnah.com; Urdu translations (Maulana Muhammad Dawood Raz; Sultan Mahmood Jalalpuri) via hadith-api. Downloaded on request.';

  @override
  String get navSearch => 'Search';

  @override
  String get navBookmarks => 'Bookmarks';

  @override
  String get navSaved => 'Saved';

  @override
  String get settings => 'Settings';

  @override
  String get search => 'Search';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get share => 'Share';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get imageStyleGreen => 'Green';

  @override
  String get imageStyleCream => 'Cream';

  @override
  String get imageStyleNight => 'Night';

  @override
  String get shareImageFailed => 'Could not make the image. Please try again.';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get seeAll => 'See all';

  @override
  String get loading => 'Loading…';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get reset => 'Reset';

  @override
  String get tryAgain => 'Try again';

  @override
  String get qibla => 'Qibla';

  @override
  String get qiblaFacing => 'You are facing the Qibla';

  @override
  String qiblaTurnRight(String degrees) {
    return 'Turn right $degrees°';
  }

  @override
  String qiblaTurnLeft(String degrees) {
    return 'Turn left $degrees°';
  }

  @override
  String qiblaBearing(String degrees) {
    return 'Qibla: $degrees° from North';
  }

  @override
  String qiblaDistance(String km) {
    return '$km km to Makkah';
  }

  @override
  String get qiblaLocating => 'Finding your location…';

  @override
  String get qiblaNeedsLocation =>
      'Allow location to find the Qibla. Your location stays on this phone.';

  @override
  String get qiblaLocationOff => 'Turn on location to find the Qibla.';

  @override
  String get qiblaAllow => 'Allow location';

  @override
  String get qiblaOpenSettings => 'Open settings';

  @override
  String qiblaNoCompass(String degrees) {
    return 'This phone has no compass sensor. Face $degrees° from North (clockwise).';
  }

  @override
  String get qiblaCalibrate =>
      'Hold your phone flat, away from metal and magnets. If the direction seems off, move it in a figure 8.';

  @override
  String get hijriCalendar => 'Islamic calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarNote =>
      'Dates follow the tabular Islamic calendar and can differ by a day from the local moon sighting. Adjust them below.';

  @override
  String get eventNewYear => 'Islamic New Year';

  @override
  String get eventAshura => 'Day of Ashura';

  @override
  String get eventRamadan => 'Ramadan begins';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventArafah => 'Day of Arafah';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get goHome => 'Go to the homepage';

  @override
  String get notFound => 'We could not find that page.';

  @override
  String get genericError => 'Something went wrong.';

  @override
  String get quranTitle => 'The Quran';

  @override
  String get surah => 'Surah';

  @override
  String get surahs => 'Surahs';

  @override
  String get juz => 'Juz';

  @override
  String get page => 'Page';

  @override
  String get hizb => 'Hizb';

  @override
  String get ruku => 'Ruku';

  @override
  String get manzil => 'Manzil';

  @override
  String get verse => 'Verse';

  @override
  String get ayah => 'Ayah';

  @override
  String get translation => 'Translation';

  @override
  String get translations => 'Translations';

  @override
  String get makkah => 'Revealed in Makkah';

  @override
  String get madinah => 'Revealed in Madinah';

  @override
  String get makki => 'Makki';

  @override
  String get madani => 'Madani';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get searchPlaceholder => 'Search Quran & Hadith';

  @override
  String get voiceSearch => 'Voice search';

  @override
  String get voiceSearchLanguage => 'Voice search language';

  @override
  String get voiceSearchPrompt => 'Say a surah, verse or hadith';

  @override
  String get voiceSearchUnavailable =>
      'Voice search isn\'t available on this phone.';

  @override
  String get noTranslationSelected => 'No translation selected';

  @override
  String get selectTranslation => 'Choose a translation';

  @override
  String get showArabic => 'Show Arabic';

  @override
  String get showTranslation => 'Show translation';

  @override
  String get arabicOnly => 'Arabic only';

  @override
  String get fontSizeArabic => 'Arabic text size';

  @override
  String get fontSizeTranslation => 'Translation text size';

  @override
  String get preview => 'Preview';

  @override
  String get copyVerse => 'Copy verse';

  @override
  String get bookmarkVerse => 'Bookmark this verse';

  @override
  String get sajdahRecommended => 'Recommended prostration';

  @override
  String get sajdahObligatory => 'Obligatory prostration';

  @override
  String translatedBy(String name) {
    return 'Translated by $name';
  }

  @override
  String juzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Hizb $number';
  }

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String continuingSurah(String name, int ayah) {
    return 'Continuing Surah $name from ayah $ayah';
  }

  @override
  String verseSemantics(String surah, int ayah) {
    return 'Surah $surah, verse $ayah';
  }

  @override
  String surahSemantics(int number, String name) {
    return 'Surah $number, $name';
  }

  @override
  String get basmalahSemantics => 'Bismillah';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get resumeReading => 'Resume';

  @override
  String get startReading => 'Start reading';

  @override
  String get continueReadingEmpty =>
      'Start reading and your place will be kept here.';

  @override
  String get goToVerse => 'Go to verse';

  @override
  String get goToVerseHint => 'e.g. 2:255, Yaseen, juz 30';

  @override
  String get goToVerseOrHadith => 'Go to a verse or hadith, or ask';

  @override
  String get goToVerseOrHadithHint => 'e.g. 2:255, Bukhari 2559, who is Jesus?';

  @override
  String get goToAyah => 'Go to ayah';

  @override
  String ayahNumberRange(int max) {
    return 'Ayah number (1–$max)';
  }

  @override
  String get invalidReference => 'That reference does not exist in the Quran.';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get quickAccessAdd => 'Add to Quick access';

  @override
  String get quickAccessRemove => 'Remove from Quick access';

  @override
  String get quickAccessAdded => 'Added to Quick access';

  @override
  String get quickAccessRemoved => 'Removed from Quick access';

  @override
  String get ayatAlKursi => 'Ayat al-Kursi';

  @override
  String get sort => 'Sort';

  @override
  String get recentBookmarks => 'Recent bookmarks';

  @override
  String get readBySurah => 'Read by surah';

  @override
  String get readByJuz => 'Read by juz';

  @override
  String get previousJuz => 'Previous juz';

  @override
  String get nextJuz => 'Next juz';

  @override
  String get previousSurah => 'Previous surah';

  @override
  String get nextSurah => 'Next surah';

  @override
  String progressRead(int percent) {
    return '$percent% read';
  }

  @override
  String get filterSurahs => 'Filter by number or name';

  @override
  String get filterAll => 'All';

  @override
  String get wordByWord => 'Word by word';

  @override
  String get wordMeaningsCredit => 'Urdu word meanings: Quran.com';

  @override
  String get copyArabic => 'Copy Arabic';

  @override
  String get copyTranslation => 'Copy translation';

  @override
  String get copyBoth => 'Copy Arabic and translation';

  @override
  String get copyWithBasmalah => 'Copy with basmalah';

  @override
  String get copyVerseKey => 'Copy verse key';

  @override
  String get openDetail => 'Open verse details';

  @override
  String get readInContext => 'Read in context';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get bookmarkAdded => 'Bookmark saved';

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get verseActions => 'Verse actions';

  @override
  String get searchTry => 'Try';

  @override
  String get goTo => 'Go to';

  @override
  String get versesSection => 'Verses';

  @override
  String noResults(String query) {
    return 'No verses matched “$query”.';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clear => 'Clear';

  @override
  String get scopeArabic => 'Arabic';

  @override
  String get scopeTranslation => 'Translation';

  @override
  String get scopeBoth => 'Both';

  @override
  String get anySurah => 'Any surah';

  @override
  String get anyJuz => 'Any juz';

  @override
  String get loadMore => 'Load more';

  @override
  String get bookmarksEmpty =>
      'No bookmarks yet. Tap ⋯ on any verse to bookmark it.';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortMushaf => 'Mushaf order';

  @override
  String get addNote => 'Add note';

  @override
  String get editNote => 'Edit note';

  @override
  String get note => 'Note';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'Urdu';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get reading => 'Reading';

  @override
  String get keepScreenAwake => 'Keep screen awake while reading';

  @override
  String get showMarkers => 'Show juz, hizb and page markers';

  @override
  String get manageTranslations => 'Choose and order translations';

  @override
  String get yourData => 'Your data';

  @override
  String get resetProgress => 'Reset reading progress';

  @override
  String get resetProgressConfirm =>
      'This clears every saved reading position. Bookmarks are kept.';

  @override
  String get progressReset => 'Reading progress cleared';

  @override
  String get exportBookmarks => 'Export bookmarks';

  @override
  String get importBookmarks => 'Import bookmarks';

  @override
  String importedBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count bookmarks',
      one: 'Imported 1 bookmark',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'That file is not a valid bookmarks export.';

  @override
  String get installed => 'Installed';

  @override
  String get availableToDownload => 'Available to download';

  @override
  String get bundled => 'Bundled';

  @override
  String get download => 'Download';

  @override
  String get downloading => 'Downloading…';

  @override
  String get downloadFailed =>
      'Download failed. Check your connection and try again.';

  @override
  String get loadEditionsFailed =>
      'Could not load the list of translations. Check your connection.';

  @override
  String get translationOrderHint =>
      'Checked translations are shown in the reader, in this order. Drag to reorder.';

  @override
  String get atLeastOneTranslation =>
      'Keep at least one translation selected, or use Arabic only mode.';

  @override
  String get aboutSources => 'About & Sources';

  @override
  String get arabicText => 'Arabic text';

  @override
  String get font => 'Font';

  @override
  String get fontCredit =>
      'Quran fonts: KFGQPC Nastaleeq by King Fahd Glorious Quran Printing Complex, free to use and distribute; IndoPak Nastaleeq by QuranWBW (Ayman Siddiqui), based on Al Qalam Quran Majeed, with verse numbers from KFGQPC; Scheherazade New by SIL Global; Amiri Quran by The Amiri Project Authors. Urdu: Noto Nastaliq Urdu by The Noto Project Authors. The rest are under the SIL Open Font License 1.1.';

  @override
  String get quranFont => 'Quran font';

  @override
  String get viewLicences => 'View licences';

  @override
  String get appVersion => 'App version';

  @override
  String get dataVersion => 'Data version';

  @override
  String get aboutBody =>
      'The Quranic text is shown exactly as supplied by its source, in Uthmani orthography, and is never edited by this app. Translations are the work of the translators named below.';

  @override
  String get preparingQuran => 'Preparing the Quran for offline reading…';

  @override
  String get dbErrorTitle => 'The Quran database could not be opened';

  @override
  String get dbErrorBody =>
      'Your bookmarks are stored separately and are safe. Try again, or restore the Quran database from the app package.';

  @override
  String get restoreDatabase => 'Restore the Quran database';

  @override
  String get recitation => 'Recitation';

  @override
  String get recitationSettingsHint =>
      'Reciter, Urdu translation audio, downloads';

  @override
  String get playFromHere => 'Play from this verse';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get stopPlayback => 'Stop';

  @override
  String get nextVerse => 'Next verse';

  @override
  String get previousVerse => 'Previous verse';

  @override
  String get listenTo => 'Listen to';

  @override
  String get modeArabic => 'Arabic';

  @override
  String get modeUrdu => 'Urdu';

  @override
  String get modeArabicUrdu => 'Arabic + Urdu';

  @override
  String get reciter => 'Reciter';

  @override
  String get urduTranslationAudio => 'Urdu translation audio';

  @override
  String get offlineAudio => 'Offline audio';

  @override
  String get offlineAudioHint =>
      'Audio streams over the internet. Download surahs to listen without a connection.';

  @override
  String get deleteAllDownloads => 'Delete all downloads';

  @override
  String get audioPlayFailed =>
      'Couldn\'t play the recitation. Check your connection, or download this surah.';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get recitationCredit =>
      'Verse-by-verse recitations and Urdu translation audio are streamed from EveryAyah.com.';

  @override
  String audioStorageUsed(String size) {
    return 'Using $size';
  }

  @override
  String get ayahOfTheDay => 'Ayah of the Day';

  @override
  String get hadithOfTheDay => 'Hadith of the Day';

  @override
  String get hadith => 'Hadith';

  @override
  String get sahihBukhari => 'Sahih al-Bukhari';

  @override
  String get sahihMuslim => 'Sahih Muslim';

  @override
  String get sahihGrade => 'Sahih';

  @override
  String get verifySource => 'Verify source';

  @override
  String get hideArabic => 'Hide Arabic';

  @override
  String get openLinkFailed => 'Couldn\'t open the link.';

  @override
  String get followUs => 'Follow us';

  @override
  String get dailyCardSettings => 'Ayah & Hadith of the Day';

  @override
  String get dailyCardShow => 'Show on the home screen';

  @override
  String get dailyContentBoth => 'Both';

  @override
  String get dailyContentHint =>
      'Alternates daily between an ayah and a sahih hadith from Bukhari and Muslim.';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get dailyReminderHint =>
      'A notification each day with the Ayah or Hadith of the Day';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get notificationsBlocked =>
      'Notifications are off for Dar ul Haq. Turn them on in your phone\'s settings.';

  @override
  String get jumuahMubarak => 'Jumu‘ah Mubarak';

  @override
  String get fridayKahfHint => 'Reading Surah Al-Kahf on Friday is a Sunnah.';

  @override
  String get readKahf => 'Read Al-Kahf';

  @override
  String get listen => 'Listen';

  @override
  String kahfProgress(String verseKey) {
    return 'Al-Kahf · $verseKey · continue';
  }

  @override
  String get yourReading => 'Your reading';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get noStreak => 'Read today to start a streak';

  @override
  String minutesThisWeek(int minutes) {
    return '$minutes min this week';
  }

  @override
  String get bestStreak => 'Best streak';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get daysRead => 'Days read';

  @override
  String get khatamsCompleted => 'Khatams completed';

  @override
  String get thisWeek => 'This week';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get readingStatsHint =>
      'A day counts once you read for a minute, or tick off a Khatam reading.';

  @override
  String get khatamPlanner => 'Khatam planner';

  @override
  String get khatamPromo =>
      'Finish the whole Quran in 30 days, or in as many days as you like.';

  @override
  String get khatamSetupTitle => 'Finish the Quran in';

  @override
  String khatamDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String khatamPagesPerDay(int pages) {
    return 'About $pages pages a day';
  }

  @override
  String get khatamStart => 'Start plan';

  @override
  String khatamStartsToday(String date) {
    return 'Starts today, ends $date';
  }

  @override
  String khatamDayOf(int day, int days) {
    return 'Day $day of $days';
  }

  @override
  String get khatamOnTrack => 'On track';

  @override
  String khatamBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days behind',
      one: '1 day behind',
    );
    return '$_temp0';
  }

  @override
  String khatamAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ahead',
      one: '1 day ahead',
    );
    return '$_temp0';
  }

  @override
  String get khatamNextReading => 'Next reading';

  @override
  String khatamDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String khatamPages(int from, int to) {
    return 'Pages $from–$to';
  }

  @override
  String khatamOnePage(int page) {
    return 'Page $page';
  }

  @override
  String get khatamRead => 'Read';

  @override
  String get khatamMarkRead => 'Mark as read';

  @override
  String khatamReadCount(int done, int total) {
    return '$done of $total readings done';
  }

  @override
  String khatamFinishBy(String date) {
    return 'Ends $date';
  }

  @override
  String get khatamComplete => 'Khatam complete';

  @override
  String get khatamCompleteBody =>
      'MashaAllah! You have read the whole Quran. May Allah accept it from you.';

  @override
  String get khatamNewPlan => 'Start a new plan';

  @override
  String get khatamEnd => 'End plan';

  @override
  String get khatamEndConfirm => 'End this plan? Its progress will be cleared.';

  @override
  String get khatamAllReadings => 'All readings';

  @override
  String get hadithArabicSetting => 'Arabic text of the hadith';

  @override
  String get hijriAdjustment => 'Hijri date adjustment';

  @override
  String get hijriAdjustmentNone => 'No adjustment';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Muharram',
      '2': 'Safar',
      '3': 'Rabi al-Awwal',
      '4': 'Rabi al-Thani',
      '5': 'Jumada al-Ula',
      '6': 'Jumada al-Akhirah',
      '7': 'Rajab',
      '8': 'Sha\'ban',
      '9': 'Ramadan',
      '10': 'Shawwal',
      '11': 'Dhu al-Qa\'dah',
      '12': 'Dhu al-Hijjah',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year AH';
  }

  @override
  String get hadithCredit =>
      'Hadith text and English translations from sunnah.com. Urdu translations from HadeethEnc.com where it has the same wording, used unmodified; otherwise from the standard Urdu translations of Sahih al-Bukhari by Maulana Muhammad Dawood Raz and of Sahih Muslim by Sultan Mahmood Jalalpuri, beginning at the Companion. Only Sahih al-Bukhari and Sahih Muslim are quoted, and each hadith links to its sunnah.com page with its full chain of narrators.';

  @override
  String get backToStart => 'Back to start';

  @override
  String get mushafView => 'Mushaf view';

  @override
  String get translationView => 'Translation view';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get goToPage => 'Go to page';

  @override
  String pageNumberRange(int max) {
    return 'Page number (1–$max)';
  }

  @override
  String get addToCollection => 'Add to collection';

  @override
  String get changeCollection => 'Change collection';

  @override
  String get collection => 'Collection';

  @override
  String get newCollection => 'New collection';

  @override
  String get newCollectionHint => 'e.g. Memorise';

  @override
  String get noCollection => 'No collection';

  @override
  String get searchBookmarks => 'Search bookmarks and notes';

  @override
  String get bookmarksNoMatch => 'No bookmarks or notes match your search.';

  @override
  String get browseSurahs => 'Browse surahs';

  @override
  String get audioStalled =>
      'Couldn\'t play this verse. Check your connection.';

  @override
  String get display => 'Display';

  @override
  String get downloadQueued => 'Added to downloads';

  @override
  String get downloadWholeQuran => 'Download the whole Quran';

  @override
  String downloadWholeQuranConfirm(String size) {
    return 'This saves every surah for offline listening: about $size with the current recitation settings. Downloads continue while you use the app.';
  }

  @override
  String get downloadWifiOnly => 'Download over Wi-Fi only';

  @override
  String get downloadsPaused => 'Downloads paused. Check your connection.';

  @override
  String get waitingForWifi => 'Waiting for Wi-Fi to download';

  @override
  String downloadsInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count items',
      one: 'Downloading 1 item',
    );
    return '$_temp0';
  }

  @override
  String aboutSize(String size) {
    return 'About $size';
  }

  @override
  String get fromAyah => 'From ayah';

  @override
  String get toAyah => 'To ayah';

  @override
  String get goToRecitedVerse => 'Open this verse in the reader';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'yesterday',
    );
    return '$_temp0';
  }

  @override
  String onDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get loopSelection => 'Loop';

  @override
  String get loopSelectionHint => 'Start the selection again when it ends';

  @override
  String get moreOptions => 'More options';

  @override
  String get playRange => 'Play a range';

  @override
  String get playRangeHint => 'Choose the first and last ayah';

  @override
  String get playbackSpeed => 'Speed';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get repeatEachVerse => 'Repeat each verse';

  @override
  String get repeatOff => 'Once';

  @override
  String repeatTimes(int count) {
    return '$count×';
  }

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportProblemHint => 'Opens an email with the app version';

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String get showLess => 'Show less';

  @override
  String get showMore => 'Show more';

  @override
  String get sleepEndOfSurah => 'End of surah';

  @override
  String get sleepOff => 'Off';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String sleepTimeLeft(int count) {
    return 'Pauses in $count min';
  }

  @override
  String get sourceDetails => 'Source details';

  @override
  String get textSize => 'Text size';

  @override
  String get urduFont => 'Urdu font';

  @override
  String get urduFontNastaliq => 'Nastaliq';

  @override
  String get urduFontNaskh => 'Naskh';

  @override
  String get smartSearch => 'Smart search';

  @override
  String get smartSearchIntro =>
      'Ask in your own words, like “who is Jesus?”, and find the verses and hadith that speak to it.';

  @override
  String smartSearchOffline(String size) {
    return 'Works offline after a one-time download of $size.';
  }

  @override
  String get smartSearchHint => 'Ask a question…';

  @override
  String get smartSearchSearching => 'Searching…';

  @override
  String get smartSearchDisclaimer =>
      'Found by meaning, not exact words. Read each in its context.';

  @override
  String smartSearchHadithMissing(String names) {
    return 'Download $names in the Hadith tab to include them.';
  }

  @override
  String get smartSearchUnavailable =>
      'Smart search is not available to download right now. Please try again later.';

  @override
  String smartSearchAsk(String query) {
    return 'Find verses and hadith about “$query” by meaning';
  }

  @override
  String get smartSearchAutoDownload => 'Download smart search automatically';

  @override
  String get smartSearchAutoDownloadHint =>
      'On Wi-Fi only, about 52 MB, so asking questions works offline.';

  @override
  String get searchShowingResultsFor => 'Showing results for';

  @override
  String get downloadNoSpace =>
      'Not enough free space on this phone. Free some space and try again.';

  @override
  String get fajrAlarm => 'Fajr alarm';

  @override
  String get fajrAlarmHint => 'Wake up for Fajr, with the adhan or a ringtone';

  @override
  String get calendar => 'Calendar';

  @override
  String get namesOfAllah => '99 Names of Allah';

  @override
  String get namesShort => '99 Names';

  @override
  String get namesSource => 'As listed in Jami at-Tirmidhi 3507';

  @override
  String get namesCredit =>
      'List and meanings: the asmaulhusna project (MIT licence), with some meanings corrected against other published lists. Order as in Jami at-Tirmidhi 3507.';

  @override
  String get fajrToday => 'Fajr today';

  @override
  String get fajrTomorrow => 'Fajr tomorrow';

  @override
  String get fajrNeedsLocation =>
      'Allow location to work out Fajr where you are. Your location stays on this phone.';

  @override
  String get fajrLocationOff => 'Turn on location to work out Fajr.';

  @override
  String get fajrLocationFailed => 'Could not find your location. Try again.';

  @override
  String get alarmAtFajr => 'At Fajr';

  @override
  String get alarmAtFajrHint => 'Follows Fajr as it changes through the year';

  @override
  String get alarmSetTime => 'Set time';

  @override
  String get alarmOff => 'Alarm is off';

  @override
  String get alarmTurnOn => 'Turn on alarm';

  @override
  String get alarmRepeat => 'Repeat';

  @override
  String get alarmEveryDay => 'Every day';

  @override
  String get alarmOnce => 'Once';

  @override
  String get alarmTask => 'How to turn off';

  @override
  String get alarmTaskPhrase => 'Phrase';

  @override
  String get alarmTaskPhraseHint => 'Type 3 short phrases without mistakes';

  @override
  String get alarmTaskShake => 'Shake';

  @override
  String get alarmTaskShakeHint => 'Shake the phone 20 times';

  @override
  String get alarmTaskAyah => 'Ayah';

  @override
  String get alarmTaskAyahHint => 'Tap the words of 3 short ayahs in order';

  @override
  String get alarmTaskTry => 'Try it';

  @override
  String get alarmSound => 'Sound';

  @override
  String get alarmSoundHint =>
      'Tap a sound to hear it, at your phone\'s alarm volume.';

  @override
  String get soundAdhan => 'Adhan';

  @override
  String get soundChimes => 'Morning chimes';

  @override
  String get soundSunrise => 'Sunrise';

  @override
  String get soundMarimba => 'Marimba';

  @override
  String get soundBell => 'Alarm bell';

  @override
  String get soundBeep => 'Digital beep';

  @override
  String get soundPhone => 'Phone\'s alarm sound';

  @override
  String get alarmSnooze => 'Snooze';

  @override
  String get alarmSnoozeFor => 'Snooze for';

  @override
  String alarmSnoozeButton(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String get alarmSnoozedUntil => 'Snoozed until';

  @override
  String get alarmTurnOff => 'Turn off';

  @override
  String get alarmNotificationBody => 'Tap to turn it off';

  @override
  String alarmRingsIn(int hours, int minutes) {
    return 'Rings in $hours h $minutes min';
  }

  @override
  String alarmPhraseOf(int n, int total) {
    return 'Phrase $n of $total';
  }

  @override
  String get alarmPhraseTypeHere => 'Type it here';

  @override
  String get alarmPhraseOnTrack => 'No mistakes so far';

  @override
  String get alarmPhraseMistake =>
      'There is a mistake. Check the last letters.';

  @override
  String get alarmPhrase1 => 'Prayer is better than sleep';

  @override
  String get alarmPhrase2 => 'Praise be to Allah who gave us life';

  @override
  String get alarmPhrase3 => 'My Lord, increase me in knowledge';

  @override
  String get alarmShakePrompt => 'Shake your phone';

  @override
  String alarmAyahOf(int n, int total) {
    return 'Ayah $n of $total';
  }

  @override
  String get alarmAyahPrompt => 'Tap the words in order, from the right';

  @override
  String get alarmAyahWrong => 'Another word comes next';

  @override
  String get alarmNeedExact => 'Allow alarms, so it rings on time.';

  @override
  String get alarmNeedNotifications =>
      'Allow notifications, so the alarm can show.';

  @override
  String get alarmNeedFullScreen =>
      'Allow full-screen notifications, so it opens over the lock screen.';

  @override
  String get alarmNeedVolume =>
      'Your phone\'s alarm volume is off. Turn it up.';

  @override
  String get alarmNeedLockScreen =>
      'On this phone, also turn on “Show on Lock screen” and “Autostart” for the app.';

  @override
  String get alarmAllow => 'Allow';

  @override
  String get alarmDone => 'Done';

  @override
  String get alarmNotSet => 'The alarm could not be set. Try again.';

  @override
  String get alarmSoundCredit =>
      'The adhan is from assabile.com. The ringtones were made for this app.';

  @override
  String get duas => 'Duas';

  @override
  String get duasSource => 'From the Quran and authentic hadith';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duas',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String duaTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'Once',
    );
    return '$_temp0';
  }

  @override
  String get duaCounterRestart => 'Start again';

  @override
  String get duaQuran => 'Quran';

  @override
  String get duaAbuDawud => 'Sunan Abi Dawud';

  @override
  String get duaTirmidhi => 'Jami at-Tirmidhi';

  @override
  String get duaIbnMajah => 'Sunan Ibn Majah';

  @override
  String get duaNasaiKubra => 'An-Nasa\'i, as-Sunan al-Kubra';

  @override
  String get duaIbnHibban => 'Sahih Ibn Hibban';

  @override
  String get duasCredit =>
      'Arabic text from the Quran and from the hadith cited under each dua, with their gradings, from sunnah.com. Only hadith graded Sahih are included. Urdu mostly from the published translations via hadith-api, the rest and the English written plainly for this app. Verses: Sahih International and Maududi.';
}
