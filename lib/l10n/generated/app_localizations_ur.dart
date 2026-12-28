// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'دار الحق';

  @override
  String get navHome => 'صفحۂ اول';

  @override
  String get navSurahs => 'سورتیں';

  @override
  String get navJuz => 'پارے';

  @override
  String get navQuran => 'قرآن';

  @override
  String get navHadith => 'حدیث';

  @override
  String get compilerBukhari => 'امام محمد بن اسماعیل بخاری';

  @override
  String get compilerMuslim => 'امام مسلم بن حجاج';

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count احادیث',
    );
    return '$_temp0';
  }

  @override
  String hadithDownloadSize(String size) {
    return 'ڈاؤن لوڈ · $size';
  }

  @override
  String hadithDownloading(int percent) {
    return 'ڈاؤن لوڈ ہو رہا ہے… $percent%';
  }

  @override
  String get hadithPreparing => 'تیاری ہو رہی ہے…';

  @override
  String get hadithDownloadOffline =>
      'انٹرنیٹ دستیاب نہیں۔ انٹرنیٹ سے جڑ کر دوبارہ کوشش کریں۔';

  @override
  String get hadithDownloadUnavailable =>
      'یہ مجموعہ ابھی ڈاؤن لوڈ کے لیے دستیاب نہیں۔ کچھ دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get hadithDownloadDamaged =>
      'ڈاؤن لوڈ مکمل نہیں ہوا۔ دوبارہ کوشش کریں۔';

  @override
  String get hadithRemove => 'ڈاؤن لوڈ ہٹائیں';

  @override
  String hadithRemoveConfirm(String name) {
    return '$name اس فون سے ہٹا دیں؟ آپ اسے کبھی بھی دوبارہ ڈاؤن لوڈ کر سکتے ہیں۔';
  }

  @override
  String hadithBookNumber(int number) {
    return 'کتاب $number';
  }

  @override
  String get goToHadith => 'حدیث پر جائیں';

  @override
  String get goToHadithHint => 'حدیث نمبر، مثلاً 1 یا 8a';

  @override
  String hadithNotFound(String name) {
    return '$name میں اس نمبر کی کوئی حدیث نہیں۔';
  }

  @override
  String get hadithSearchHint => 'بخاری 2559، مسلم 812a، یا الفاظ';

  @override
  String get hadithSearchEmpty => 'کوئی حدیث نہیں ملی۔';

  @override
  String get hadithSearchNeedsDownload =>
      'احادیث تلاش کرنے کے لیے کوئی مجموعہ ڈاؤن لوڈ کریں۔';

  @override
  String get hadithNoUrdu => 'اس روایت کا اردو ترجمہ ابھی دستیاب نہیں۔';

  @override
  String hadithNotDownloaded(String name) {
    return 'یہاں پڑھنے کے لیے $name ڈاؤن لوڈ کریں۔';
  }

  @override
  String get hadithTexts => 'متن';

  @override
  String get gradeSahih => 'صحیح';

  @override
  String get gradeHasan => 'حسن';

  @override
  String get gradeDaif => 'ضعیف';

  @override
  String get bookmarkHadith => 'حدیث محفوظ کریں';

  @override
  String get noHadithBookmarks =>
      'ابھی کوئی حدیث محفوظ نہیں۔ کسی بھی حدیث پر بک مارک دبا کر اسے یہاں رکھیں۔';

  @override
  String get hadithChapter => 'باب';

  @override
  String get hadithCollectionsCredit =>
      'صحیح بخاری اور صحیح مسلم: عربی متن اور انگریزی تراجم (محمد محسن خان؛ عبدالحمید صدیقی) sunnah.com سے؛ اردو تراجم (مولانا محمد داؤد راز؛ سلطان محمود جلالپوری) hadith-api کے ذریعے۔ آپ کے کہنے پر ڈاؤن لوڈ ہوتے ہیں۔';

  @override
  String get navSearch => 'تلاش';

  @override
  String get navBookmarks => 'محفوظ شدہ';

  @override
  String get navSaved => 'محفوظ';

  @override
  String get settings => 'ترتیبات';

  @override
  String get search => 'تلاش';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get close => 'بند کریں';

  @override
  String get copy => 'نقل کریں';

  @override
  String get copied => 'نقل ہو گیا';

  @override
  String get share => 'شیئر کریں';

  @override
  String get shareAsImage => 'تصویر کے طور پر شیئر کریں';

  @override
  String get imageStyleGreen => 'سبز';

  @override
  String get imageStyleCream => 'کریم';

  @override
  String get imageStyleNight => 'رات';

  @override
  String get shareImageFailed => 'تصویر نہیں بن سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get back => 'واپس';

  @override
  String get next => 'اگلا';

  @override
  String get previous => 'پچھلا';

  @override
  String get seeAll => 'سب دیکھیں';

  @override
  String get loading => 'لوڈ ہو رہا ہے…';

  @override
  String get delete => 'حذف کریں';

  @override
  String get undo => 'واپس لیں';

  @override
  String get pressBackAgainToExit => 'باہر نکلنے کے لیے دوبارہ واپس دبائیں';

  @override
  String get reset => 'ری سیٹ';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get qibla => 'قبلہ';

  @override
  String get qiblaFacing => 'آپ کا رخ قبلہ کی طرف ہے';

  @override
  String qiblaTurnRight(String degrees) {
    return 'دائیں مڑیں $degrees°';
  }

  @override
  String qiblaTurnLeft(String degrees) {
    return 'بائیں مڑیں $degrees°';
  }

  @override
  String qiblaBearing(String degrees) {
    return 'قبلہ: شمال سے $degrees°';
  }

  @override
  String qiblaDistance(String km) {
    return 'مکہ مکرمہ تک $km کلومیٹر';
  }

  @override
  String get qiblaLocating => 'آپ کا مقام معلوم کیا جا رہا ہے…';

  @override
  String get qiblaNeedsLocation =>
      'قبلہ معلوم کرنے کے لیے مقام کی اجازت دیں۔ آپ کا مقام اسی فون پر رہتا ہے۔';

  @override
  String get qiblaLocationOff => 'قبلہ معلوم کرنے کے لیے لوکیشن آن کریں۔';

  @override
  String get qiblaAllow => 'اجازت دیں';

  @override
  String get qiblaOpenSettings => 'سیٹنگز کھولیں';

  @override
  String qiblaNoCompass(String degrees) {
    return 'اس فون میں کمپاس سینسر نہیں۔ شمال سے $degrees° (گھڑی کی سمت) رخ کریں۔';
  }

  @override
  String get qiblaCalibrate =>
      'فون کو سیدھا رکھیں، دھات اور مقناطیس سے دور۔ اگر سمت درست نہ لگے تو فون کو 8 کی شکل میں گھمائیں۔';

  @override
  String get hijriCalendar => 'اسلامی کیلنڈر';

  @override
  String get calendarToday => 'آج';

  @override
  String get calendarNote =>
      'تاریخیں حسابی اسلامی کیلنڈر کے مطابق ہیں اور مقامی رؤیتِ ہلال سے ایک دن مختلف ہو سکتی ہیں۔ نیچے درست کریں۔';

  @override
  String get eventNewYear => 'اسلامی نیا سال';

  @override
  String get eventAshura => 'یومِ عاشورہ';

  @override
  String get eventRamadan => 'رمضان کا آغاز';

  @override
  String get eventEidFitr => 'عید الفطر';

  @override
  String get eventArafah => 'یومِ عرفہ';

  @override
  String get eventEidAdha => 'عید الاضحیٰ';

  @override
  String get previousMonth => 'پچھلا مہینہ';

  @override
  String get nextMonth => 'اگلا مہینہ';

  @override
  String get goHome => 'صفحۂ اول پر جائیں';

  @override
  String get notFound => 'یہ صفحہ نہیں مل سکا۔';

  @override
  String get genericError => 'کچھ خرابی ہو گئی۔';

  @override
  String get quranTitle => 'قرآن مجید';

  @override
  String get surah => 'سورت';

  @override
  String get surahs => 'سورتیں';

  @override
  String get juz => 'پارہ';

  @override
  String get page => 'صفحہ';

  @override
  String get hizb => 'حزب';

  @override
  String get ruku => 'رکوع';

  @override
  String get manzil => 'منزل';

  @override
  String get verse => 'آیت';

  @override
  String get ayah => 'آیت';

  @override
  String get translation => 'ترجمہ';

  @override
  String get translations => 'تراجم';

  @override
  String get makkah => 'مکی';

  @override
  String get madinah => 'مدنی';

  @override
  String get makki => 'مکی';

  @override
  String get madani => 'مدنی';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات',
      one: '1 آیت',
    );
    return '$_temp0';
  }

  @override
  String get searchPlaceholder => 'قرآن و حدیث میں تلاش';

  @override
  String get voiceSearch => 'آواز سے تلاش';

  @override
  String get voiceSearchLanguage => 'آواز سے تلاش کی زبان';

  @override
  String get voiceSearchPrompt => 'سورت، آیت یا حدیث بولیں';

  @override
  String get voiceSearchUnavailable => 'اس فون پر آواز سے تلاش دستیاب نہیں۔';

  @override
  String get noTranslationSelected => 'کوئی ترجمہ منتخب نہیں';

  @override
  String get selectTranslation => 'ترجمہ منتخب کریں';

  @override
  String get showArabic => 'عربی دکھائیں';

  @override
  String get showTranslation => 'ترجمہ دکھائیں';

  @override
  String get arabicOnly => 'صرف عربی';

  @override
  String get fontSizeArabic => 'عربی متن کا سائز';

  @override
  String get fontSizeTranslation => 'ترجمے کا سائز';

  @override
  String get preview => 'نمونہ';

  @override
  String get copyVerse => 'آیت نقل کریں';

  @override
  String get bookmarkVerse => 'یہ آیت محفوظ کریں';

  @override
  String get sajdahRecommended => 'مستحب سجدہ';

  @override
  String get sajdahObligatory => 'واجب سجدہ';

  @override
  String translatedBy(String name) {
    return 'ترجمہ: $name';
  }

  @override
  String juzNumber(int number) {
    return 'پارہ $number';
  }

  @override
  String hizbNumber(int number) {
    return 'حزب $number';
  }

  @override
  String pageNumber(int number) {
    return 'صفحہ $number';
  }

  @override
  String continuingSurah(String name, int ayah) {
    return 'سورۂ $name کا تسلسل، آیت $ayah سے';
  }

  @override
  String verseSemantics(String surah, int ayah) {
    return 'سورۂ $surah، آیت $ayah';
  }

  @override
  String surahSemantics(int number, String name) {
    return 'سورت $number، $name';
  }

  @override
  String get basmalahSemantics => 'بسم اللہ';

  @override
  String get continueReading => 'پڑھنا جاری رکھیں';

  @override
  String get resumeReading => 'جاری رکھیں';

  @override
  String get startReading => 'پڑھنا شروع کریں';

  @override
  String get continueReadingEmpty =>
      'پڑھنا شروع کریں، آپ کا مقام یہاں محفوظ رہے گا۔';

  @override
  String get goToVerse => 'آیت پر جائیں';

  @override
  String get goToVerseHint => 'مثلاً 2:255، یٰسین، پارہ 30';

  @override
  String get goToVerseOrHadith => 'آیت یا حدیث پر جائیں، یا سوال پوچھیں';

  @override
  String get goToVerseOrHadithHint =>
      'مثلاً 2:255، بخاری 2559، حضرت عیسیٰ کون ہیں؟';

  @override
  String get goToAyah => 'آیت پر جائیں';

  @override
  String ayahNumberRange(int max) {
    return 'آیت نمبر (1–$max)';
  }

  @override
  String get invalidReference => 'یہ حوالہ قرآن میں موجود نہیں۔';

  @override
  String get quickAccess => 'فوری رسائی';

  @override
  String get quickAccessAdd => 'فوری رسائی میں شامل کریں';

  @override
  String get quickAccessRemove => 'فوری رسائی سے ہٹائیں';

  @override
  String get quickAccessAdded => 'فوری رسائی میں شامل ہو گیا';

  @override
  String get quickAccessRemoved => 'فوری رسائی سے ہٹا دیا گیا';

  @override
  String get ayatAlKursi => 'آیت الکرسی';

  @override
  String get sort => 'ترتیب';

  @override
  String get recentBookmarks => 'حالیہ محفوظ شدہ';

  @override
  String get readBySurah => 'سورت کے مطابق پڑھیں';

  @override
  String get readByJuz => 'پارے کے مطابق پڑھیں';

  @override
  String get previousJuz => 'پچھلا پارہ';

  @override
  String get nextJuz => 'اگلا پارہ';

  @override
  String get previousSurah => 'پچھلی سورت';

  @override
  String get nextSurah => 'اگلی سورت';

  @override
  String progressRead(int percent) {
    return '$percent% پڑھا گیا';
  }

  @override
  String get filterSurahs => 'نمبر یا نام سے تلاش کریں';

  @override
  String get filterAll => 'تمام';

  @override
  String get wordByWord => 'لفظ بہ لفظ';

  @override
  String get wordMeaningsCredit => 'اردو لفظی معانی: Quran.com';

  @override
  String get copyArabic => 'عربی نقل کریں';

  @override
  String get copyTranslation => 'ترجمہ نقل کریں';

  @override
  String get copyBoth => 'عربی اور ترجمہ نقل کریں';

  @override
  String get copyWithBasmalah => 'بسم اللہ کے ساتھ نقل کریں';

  @override
  String get copyVerseKey => 'آیت کا حوالہ نقل کریں';

  @override
  String get openDetail => 'آیت کی تفصیل';

  @override
  String get readInContext => 'سیاق میں پڑھیں';

  @override
  String get removeBookmark => 'محفوظ شدہ سے ہٹائیں';

  @override
  String get bookmarkAdded => 'آیت محفوظ ہو گئی';

  @override
  String get bookmarkRemoved => 'محفوظ شدہ سے ہٹا دی گئی';

  @override
  String get verseActions => 'آیت کے اختیارات';

  @override
  String get searchTry => 'آزمائیں';

  @override
  String get goTo => 'جائیں';

  @override
  String get versesSection => 'آیات';

  @override
  String noResults(String query) {
    return '“$query” سے کوئی آیت نہیں ملی۔';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات',
      one: '1 آیت',
    );
    return '$_temp0';
  }

  @override
  String get recentSearches => 'حالیہ تلاشیں';

  @override
  String get clear => 'صاف کریں';

  @override
  String get scopeArabic => 'عربی';

  @override
  String get scopeTranslation => 'ترجمہ';

  @override
  String get scopeBoth => 'دونوں';

  @override
  String get anySurah => 'کوئی بھی سورت';

  @override
  String get anyJuz => 'کوئی بھی پارہ';

  @override
  String get loadMore => 'مزید دکھائیں';

  @override
  String get bookmarksEmpty =>
      'ابھی کوئی آیت محفوظ نہیں۔ کسی بھی آیت پر ⋯ دبا کر اسے محفوظ کریں۔';

  @override
  String get sortNewest => 'تازہ ترین پہلے';

  @override
  String get sortMushaf => 'مصحف کی ترتیب';

  @override
  String get addNote => 'نوٹ شامل کریں';

  @override
  String get editNote => 'نوٹ میں ترمیم';

  @override
  String get note => 'نوٹ';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'تاریک';

  @override
  String get themeSepia => 'سیپیا';

  @override
  String get language => 'زبان';

  @override
  String get languageEnglish => 'انگریزی';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get languageArabic => 'عربی';

  @override
  String get reading => 'مطالعہ';

  @override
  String get keepScreenAwake => 'پڑھتے وقت اسکرین روشن رکھیں';

  @override
  String get showMarkers => 'پارہ، حزب اور صفحہ کے نشانات دکھائیں';

  @override
  String get manageTranslations => 'تراجم منتخب اور مرتب کریں';

  @override
  String get yourData => 'آپ کا ڈیٹا';

  @override
  String get resetProgress => 'مطالعے کی پیش رفت ری سیٹ کریں';

  @override
  String get resetProgressConfirm =>
      'اس سے مطالعے کے تمام محفوظ مقامات صاف ہو جائیں گے۔ محفوظ شدہ آیات برقرار رہیں گی۔';

  @override
  String get progressReset => 'مطالعے کی پیش رفت صاف ہو گئی';

  @override
  String get exportBookmarks => 'محفوظ شدہ آیات برآمد کریں';

  @override
  String get importBookmarks => 'محفوظ شدہ آیات درآمد کریں';

  @override
  String importedBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آیات درآمد ہوئیں',
      one: '1 آیت درآمد ہوئی',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'یہ فائل درست برآمد شدہ فائل نہیں۔';

  @override
  String get installed => 'نصب شدہ';

  @override
  String get availableToDownload => 'ڈاؤن لوڈ کے لیے دستیاب';

  @override
  String get bundled => 'ساتھ شامل';

  @override
  String get download => 'ڈاؤن لوڈ';

  @override
  String get downloading => 'ڈاؤن لوڈ ہو رہا ہے…';

  @override
  String get downloadFailed =>
      'ڈاؤن لوڈ ناکام ہوا۔ کنکشن چیک کر کے دوبارہ کوشش کریں۔';

  @override
  String get loadEditionsFailed =>
      'تراجم کی فہرست لوڈ نہیں ہو سکی۔ کنکشن چیک کریں۔';

  @override
  String get translationOrderHint =>
      'منتخب تراجم اسی ترتیب سے دکھائے جاتے ہیں۔ ترتیب بدلنے کے لیے گھسیٹیں۔';

  @override
  String get atLeastOneTranslation =>
      'کم از کم ایک ترجمہ منتخب رکھیں، یا صرف عربی موڈ استعمال کریں۔';

  @override
  String get aboutSources => 'تعارف و مآخذ';

  @override
  String get arabicText => 'عربی متن';

  @override
  String get font => 'فونٹ';

  @override
  String get fontCredit =>
      'قرآنی خطوط: KFGQPC Nastaleeq از شاہ فہد قرآن کریم پرنٹنگ کمپلیکس، استعمال اور تقسیم کے لیے مفت؛ IndoPak Nastaleeq از QuranWBW (ایمن صدیقی)، Al Qalam Quran Majeed پر مبنی، آیات کے نمبر KFGQPC سے؛ Scheherazade New از SIL Global؛ Amiri Quran از The Amiri Project Authors۔ اردو: Noto Nastaliq Urdu از The Noto Project Authors۔ باقی سب SIL Open Font License 1.1 کے تحت۔';

  @override
  String get quranFont => 'قرآنی خط';

  @override
  String get viewLicences => 'لائسنس دیکھیں';

  @override
  String get appVersion => 'ایپ ورژن';

  @override
  String get dataVersion => 'ڈیٹا ورژن';

  @override
  String get aboutBody =>
      'قرآنی متن بالکل اسی طرح دکھایا جاتا ہے جیسے ماخذ نے فراہم کیا، رسمِ عثمانی میں، اور یہ ایپ اس میں کبھی کوئی ترمیم نہیں کرتی۔ تراجم نیچے درج مترجمین کا کام ہیں۔';

  @override
  String get preparingQuran =>
      'قرآن کو آف لائن مطالعے کے لیے تیار کیا جا رہا ہے…';

  @override
  String get dbErrorTitle => 'قرآن کا ڈیٹا بیس نہیں کھل سکا';

  @override
  String get dbErrorBody =>
      'آپ کی محفوظ شدہ آیات الگ محفوظ ہیں۔ دوبارہ کوشش کریں، یا ایپ سے قرآن کا ڈیٹا بیس بحال کریں۔';

  @override
  String get restoreDatabase => 'قرآن کا ڈیٹا بیس بحال کریں';

  @override
  String get recitation => 'تلاوت';

  @override
  String get recitationSettingsHint => 'قاری، اردو ترجمہ آڈیو، ڈاؤن لوڈ';

  @override
  String get playFromHere => 'اس آیت سے سنیں';

  @override
  String get play => 'چلائیں';

  @override
  String get pause => 'روکیں';

  @override
  String get stopPlayback => 'بند کریں';

  @override
  String get nextVerse => 'اگلی آیت';

  @override
  String get previousVerse => 'پچھلی آیت';

  @override
  String get listenTo => 'سنیں';

  @override
  String get modeArabic => 'عربی';

  @override
  String get modeUrdu => 'اردو';

  @override
  String get modeArabicUrdu => 'عربی + اردو';

  @override
  String get reciter => 'قاری';

  @override
  String get urduTranslationAudio => 'اردو ترجمہ (آڈیو)';

  @override
  String get offlineAudio => 'آف لائن آڈیو';

  @override
  String get offlineAudioHint =>
      'آڈیو انٹرنیٹ سے چلتی ہے۔ انٹرنیٹ کے بغیر سننے کے لیے سورتیں ڈاؤن لوڈ کریں۔';

  @override
  String get deleteAllDownloads => 'تمام ڈاؤن لوڈ حذف کریں';

  @override
  String get audioPlayFailed =>
      'تلاوت نہیں چل سکی۔ انٹرنیٹ چیک کریں، یا یہ سورت ڈاؤن لوڈ کریں۔';

  @override
  String get downloaded => 'ڈاؤن لوڈ شدہ';

  @override
  String get recitationCredit =>
      'آیت بہ آیت تلاوت اور اردو ترجمہ آڈیو EveryAyah.com سے چلائی جاتی ہیں۔';

  @override
  String audioStorageUsed(String size) {
    return '$size استعمال ہو رہی ہے';
  }

  @override
  String get ayahOfTheDay => 'آج کی آیت';

  @override
  String get hadithOfTheDay => 'آج کی حدیث';

  @override
  String get hadith => 'حدیث';

  @override
  String get sahihBukhari => 'صحیح بخاری';

  @override
  String get sahihMuslim => 'صحیح مسلم';

  @override
  String get sahihGrade => 'صحیح';

  @override
  String get verifySource => 'حوالہ دیکھیں';

  @override
  String get hideArabic => 'عربی چھپائیں';

  @override
  String get openLinkFailed => 'لنک نہیں کھل سکا۔';

  @override
  String get followUs => 'ہمیں فالو کریں';

  @override
  String get dailyCardSettings => 'آج کی آیت اور حدیث';

  @override
  String get dailyCardShow => 'ہوم اسکرین پر دکھائیں';

  @override
  String get dailyContentBoth => 'دونوں';

  @override
  String get dailyContentHint =>
      'ہر روز باری باری ایک آیت اور بخاری و مسلم سے ایک صحیح حدیث۔';

  @override
  String get dailyReminder => 'روزانہ یاد دہانی';

  @override
  String get dailyReminderHint => 'ہر روز آیت یا حدیث کی اطلاع';

  @override
  String get reminderTime => 'یاد دہانی کا وقت';

  @override
  String get notificationsBlocked =>
      'اس ایپ کی اطلاعات بند ہیں۔ فون کی سیٹنگز میں انہیں آن کریں۔';

  @override
  String get jumuahMubarak => 'جمعہ مبارک';

  @override
  String get fridayKahfHint => 'جمعہ کے دن سورۂ کہف پڑھنا سنت ہے۔';

  @override
  String get readKahf => 'سورۂ کہف پڑھیں';

  @override
  String get listen => 'سنیں';

  @override
  String kahfProgress(String verseKey) {
    return 'سورۂ کہف · $verseKey · جاری رکھیں';
  }

  @override
  String get yourReading => 'آپ کی تلاوت';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مسلسل $count دن',
    );
    return '$_temp0';
  }

  @override
  String get noStreak => 'سلسلہ شروع کرنے کے لیے آج تلاوت کریں';

  @override
  String minutesThisWeek(int minutes) {
    return 'اس ہفتے $minutes منٹ';
  }

  @override
  String get bestStreak => 'سب سے طویل سلسلہ';

  @override
  String get currentStreak => 'موجودہ سلسلہ';

  @override
  String get daysRead => 'تلاوت کے دن';

  @override
  String get khatamsCompleted => 'مکمل ختم';

  @override
  String get thisWeek => 'اس ہفتے';

  @override
  String get last30Days => 'پچھلے 30 دن';

  @override
  String get readingStatsHint =>
      'ایک منٹ تلاوت کرنے، یا ختم کی کوئی تلاوت مکمل کرنے سے دن شمار ہوتا ہے۔';

  @override
  String get khatamPlanner => 'ختمِ قرآن پلان';

  @override
  String get khatamPromo =>
      'پورا قرآن 30 دن میں، یا جتنے دن آپ چاہیں، مکمل کریں۔';

  @override
  String get khatamSetupTitle => 'قرآن مکمل کریں';

  @override
  String khatamDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
    );
    return '$_temp0';
  }

  @override
  String khatamPagesPerDay(int pages) {
    return 'روزانہ تقریباً $pages صفحات';
  }

  @override
  String get khatamStart => 'پلان شروع کریں';

  @override
  String khatamStartsToday(String date) {
    return 'آج سے شروع، $date کو مکمل';
  }

  @override
  String khatamDayOf(int day, int days) {
    return '$days میں سے دن $day';
  }

  @override
  String get khatamOnTrack => 'شیڈول کے مطابق';

  @override
  String khatamBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن پیچھے',
    );
    return '$_temp0';
  }

  @override
  String khatamAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن آگے',
    );
    return '$_temp0';
  }

  @override
  String get khatamNextReading => 'اگلی تلاوت';

  @override
  String khatamDayLabel(int day) {
    return 'دن $day';
  }

  @override
  String khatamPages(int from, int to) {
    return 'صفحات $from–$to';
  }

  @override
  String khatamOnePage(int page) {
    return 'صفحہ $page';
  }

  @override
  String get khatamRead => 'پڑھیں';

  @override
  String get khatamMarkRead => 'پڑھ لیا';

  @override
  String khatamReadCount(int done, int total) {
    return '$total میں سے $done مکمل';
  }

  @override
  String khatamFinishBy(String date) {
    return 'اختتام $date';
  }

  @override
  String get khatamComplete => 'ختمِ قرآن مکمل';

  @override
  String get khatamCompleteBody =>
      'ماشاءاللہ! آپ نے پورا قرآن پڑھ لیا۔ اللہ تعالیٰ قبول فرمائے۔';

  @override
  String get khatamNewPlan => 'نیا پلان شروع کریں';

  @override
  String get khatamEnd => 'پلان ختم کریں';

  @override
  String get khatamEndConfirm => 'یہ پلان ختم کریں؟ اس کی پیش رفت مٹ جائے گی۔';

  @override
  String get khatamAllReadings => 'تمام دن';

  @override
  String get hadithArabicSetting => 'حدیث کا عربی متن';

  @override
  String get hijriAdjustment => 'ہجری تاریخ میں ردوبدل';

  @override
  String get hijriAdjustmentNone => 'کوئی ردوبدل نہیں';

  @override
  String get decrease => 'کم کریں';

  @override
  String get increase => 'بڑھائیں';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'محرم',
      '2': 'صفر',
      '3': 'ربیع الاول',
      '4': 'ربیع الثانی',
      '5': 'جمادی الاول',
      '6': 'جمادی الثانی',
      '7': 'رجب',
      '8': 'شعبان',
      '9': 'رمضان',
      '10': 'شوال',
      '11': 'ذوالقعدہ',
      '12': 'ذوالحجہ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year ہجری';
  }

  @override
  String get hadithCredit =>
      'احادیث کا متن اور انگریزی ترجمہ sunnah.com سے لیا گیا ہے۔ اردو ترجمہ، جہاں الفاظ یکساں ہوں، HadeethEnc.com سے بغیر کسی تبدیلی کے؛ ورنہ صحیح بخاری کا ترجمہ مولانا محمد داؤد راز اور صحیح مسلم کا ترجمہ سلطان محمود جلالپوری کا ہے، صحابی کے ذکر سے شروع۔ صرف صحیح بخاری اور صحیح مسلم کی احادیث شامل ہیں؛ ہر حدیث sunnah.com پر اپنے صفحے سے منسلک ہے، جہاں مکمل سند موجود ہے۔';

  @override
  String get backToStart => 'شروع پر جائیں';

  @override
  String get mushafView => 'مصحف کی صورت میں';

  @override
  String get translationView => 'ترجمہ کے ساتھ';

  @override
  String get mushaf => 'مصحف';

  @override
  String get goToPage => 'صفحے پر جائیں';

  @override
  String pageNumberRange(int max) {
    return 'صفحہ نمبر (1–$max)';
  }

  @override
  String get addToCollection => 'مجموعے میں شامل کریں';

  @override
  String get changeCollection => 'مجموعہ تبدیل کریں';

  @override
  String get collection => 'مجموعہ';

  @override
  String get newCollection => 'نیا مجموعہ';

  @override
  String get newCollectionHint => 'مثلاً حفظ';

  @override
  String get noCollection => 'کوئی مجموعہ نہیں';

  @override
  String get searchBookmarks => 'محفوظ شدہ اور نوٹس میں تلاش کریں';

  @override
  String get bookmarksNoMatch =>
      'آپ کی تلاش سے کوئی محفوظ شدہ آیت، حدیث یا نوٹ نہیں ملا۔';

  @override
  String get browseSurahs => 'سورتیں دیکھیں';

  @override
  String get audioStalled => 'یہ آیت نہیں چل سکی۔ اپنا انٹرنیٹ کنکشن چیک کریں۔';

  @override
  String get display => 'ڈسپلے';

  @override
  String get downloadQueued => 'ڈاؤن لوڈز میں شامل کر دیا گیا';

  @override
  String get downloadWholeQuran => 'پورا قرآن ڈاؤن لوڈ کریں';

  @override
  String downloadWholeQuranConfirm(String size) {
    return 'اس سے ہر سورت آف لائن سننے کے لیے محفوظ ہو جائے گی: موجودہ تلاوت کی ترتیبات کے ساتھ تقریباً $size۔ ایپ استعمال کرتے ہوئے ڈاؤن لوڈ جاری رہے گا۔';
  }

  @override
  String get downloadWifiOnly => 'صرف Wi-Fi پر ڈاؤن لوڈ کریں';

  @override
  String get downloadsPaused => 'ڈاؤن لوڈ رک گئے ہیں۔ اپنا کنکشن چیک کریں۔';

  @override
  String get waitingForWifi => 'ڈاؤن لوڈ کے لیے Wi-Fi کا انتظار ہے';

  @override
  String downloadsInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count چیزیں ڈاؤن لوڈ ہو رہی ہیں',
      one: '1 چیز ڈاؤن لوڈ ہو رہی ہے',
    );
    return '$_temp0';
  }

  @override
  String aboutSize(String size) {
    return 'تقریباً $size';
  }

  @override
  String get fromAyah => 'آیت سے';

  @override
  String get toAyah => 'آیت تک';

  @override
  String get goToRecitedVerse => 'یہ آیت ریڈر میں کھولیں';

  @override
  String get justNow => 'ابھی ابھی';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ پہلے',
      one: '1 منٹ پہلے',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے پہلے',
      one: '1 گھنٹہ پہلے',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن پہلے',
      one: 'کل',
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
    return '$count منٹ';
  }

  @override
  String get loopSelection => 'بار بار چلائیں';

  @override
  String get loopSelectionHint => 'ختم ہونے پر انتخاب دوبارہ شروع کریں';

  @override
  String get moreOptions => 'مزید اختیارات';

  @override
  String get playRange => 'آیات کی حد چلائیں';

  @override
  String get playRangeHint => 'پہلی اور آخری آیت منتخب کریں';

  @override
  String get playbackSpeed => 'رفتار';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get repeatEachVerse => 'ہر آیت دہرائیں';

  @override
  String get repeatOff => 'ایک بار';

  @override
  String repeatTimes(int count) {
    return '$count×';
  }

  @override
  String get reportProblem => 'مسئلہ رپورٹ کریں';

  @override
  String get reportProblemHint => 'ایپ کے ورژن کے ساتھ ای میل کھلے گی';

  @override
  String get resetToDefault => 'ڈیفالٹ پر واپس کریں';

  @override
  String get showLess => 'کم دکھائیں';

  @override
  String get showMore => 'مزید دکھائیں';

  @override
  String get sleepEndOfSurah => 'سورت کے آخر میں';

  @override
  String get sleepOff => 'بند';

  @override
  String get sleepTimer => 'سلیپ ٹائمر';

  @override
  String sleepTimeLeft(int count) {
    return '$count منٹ میں رک جائے گا';
  }

  @override
  String get sourceDetails => 'ماخذ کی تفصیل';

  @override
  String get textSize => 'متن کا سائز';

  @override
  String get urduFont => 'اردو خط';

  @override
  String get urduFontNastaliq => 'نستعلیق';

  @override
  String get urduFontNaskh => 'نسخ';

  @override
  String get smartSearch => 'سمارٹ تلاش';

  @override
  String get smartSearchIntro =>
      'اپنے الفاظ میں پوچھیں، جیسے ”حضرت عیسیٰ کون ہیں؟“، اور اس سے متعلق آیات اور احادیث پائیں۔';

  @override
  String smartSearchOffline(String size) {
    return 'ایک بار $size ڈاؤن لوڈ کے بعد بغیر انٹرنیٹ کام کرتی ہے۔';
  }

  @override
  String get smartSearchHint => 'سوال پوچھیں…';

  @override
  String get smartSearchSearching => 'تلاش ہو رہی ہے…';

  @override
  String get smartSearchDisclaimer =>
      'نتائج معنی سے ملائے گئے ہیں، الفاظ سے نہیں۔ ہر ایک کو اس کے سیاق میں پڑھیں۔';

  @override
  String smartSearchHadithMissing(String names) {
    return 'انہیں شامل کرنے کے لیے حدیث کے ٹیب میں $names ڈاؤن لوڈ کریں۔';
  }

  @override
  String get smartSearchUnavailable =>
      'سمارٹ تلاش ابھی ڈاؤن لوڈ کے لیے دستیاب نہیں۔ براہ کرم بعد میں کوشش کریں۔';

  @override
  String smartSearchAsk(String query) {
    return '”$query“ سے متعلق آیات اور احادیث معنی سے تلاش کریں';
  }

  @override
  String get smartSearchAutoDownload => 'سمارٹ تلاش خودکار ڈاؤن لوڈ کریں';

  @override
  String get smartSearchAutoDownloadHint =>
      'صرف وائی فائی پر، تقریباً 52 MB، تاکہ سوال بغیر انٹرنیٹ پوچھے جا سکیں۔';

  @override
  String get searchShowingResultsFor => 'نتائج برائے';

  @override
  String get downloadNoSpace =>
      'فون میں کافی جگہ نہیں۔ کچھ جگہ خالی کر کے دوبارہ کوشش کریں۔';

  @override
  String get fajrAlarm => 'فجر الارم';

  @override
  String get fajrAlarmHint => 'فجر کے لیے جاگیں، اذان یا رنگ ٹون کے ساتھ';

  @override
  String get calendar => 'کیلنڈر';

  @override
  String get namesOfAllah => 'اللہ کے 99 نام';

  @override
  String get namesShort => '99 نام';

  @override
  String get namesSource => 'جامع ترمذی 3507 کی ترتیب کے مطابق';

  @override
  String get namesCredit =>
      'فہرست اور معانی: asmaulhusna پروجیکٹ (MIT لائسنس)، چند معانی دوسری شائع شدہ فہرستوں سے درست کیے گئے۔ ترتیب جامع ترمذی 3507 کے مطابق۔';

  @override
  String get fajrToday => 'آج فجر';

  @override
  String get fajrTomorrow => 'کل فجر';

  @override
  String get fajrNeedsLocation =>
      'آپ کے مقام پر فجر کا وقت معلوم کرنے کے لیے مقام کی اجازت دیں۔ آپ کا مقام اسی فون پر رہتا ہے۔';

  @override
  String get fajrLocationOff => 'فجر کا وقت معلوم کرنے کے لیے لوکیشن آن کریں۔';

  @override
  String get fajrLocationFailed =>
      'آپ کا مقام معلوم نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get alarmAtFajr => 'فجر کے وقت';

  @override
  String get alarmAtFajrHint => 'سال بھر فجر کے بدلتے وقت کے ساتھ چلتا ہے';

  @override
  String get alarmSetTime => 'وقت چنیں';

  @override
  String get alarmOff => 'الارم بند ہے';

  @override
  String get alarmTurnOn => 'الارم آن کریں';

  @override
  String get alarmRepeat => 'دہرائیں';

  @override
  String get alarmEveryDay => 'ہر روز';

  @override
  String get alarmOnce => 'ایک بار';

  @override
  String get alarmTask => 'بند کرنے کا طریقہ';

  @override
  String get alarmTaskPhrase => 'جملہ';

  @override
  String get alarmTaskPhraseHint => '3 مختصر جملے بغیر غلطی کے لکھیں';

  @override
  String get alarmTaskShake => 'ہلائیں';

  @override
  String get alarmTaskShakeHint => 'فون کو 20 بار ہلائیں';

  @override
  String get alarmTaskAyah => 'آیت';

  @override
  String get alarmTaskAyahHint => '3 مختصر آیات کے الفاظ ترتیب سے چھوئیں';

  @override
  String get alarmTaskTry => 'آزمائیں';

  @override
  String get alarmSound => 'آواز';

  @override
  String get alarmSoundHint =>
      'سننے کے لیے آواز کو چھوئیں۔ آواز فون کے الارم والیوم پر چلے گی۔';

  @override
  String get soundAdhan => 'اذان';

  @override
  String get soundChimes => 'صبح کی گھنٹیاں';

  @override
  String get soundSunrise => 'طلوع';

  @override
  String get soundMarimba => 'مارمبا';

  @override
  String get soundBell => 'الارم کی گھنٹی';

  @override
  String get soundBeep => 'ڈیجیٹل بیپ';

  @override
  String get soundPhone => 'فون کی الارم آواز';

  @override
  String get alarmSnooze => 'اسنوز';

  @override
  String get alarmSnoozeFor => 'اسنوز کا وقت';

  @override
  String alarmSnoozeButton(int minutes) {
    return '$minutes منٹ اسنوز';
  }

  @override
  String get alarmSnoozedUntil => 'اسنوز، دوبارہ وقت:';

  @override
  String get alarmTurnOff => 'بند کریں';

  @override
  String get alarmNotificationBody => 'بند کرنے کے لیے چھوئیں';

  @override
  String alarmRingsIn(int hours, int minutes) {
    return '$hours گھنٹے $minutes منٹ میں بجے گا';
  }

  @override
  String alarmPhraseOf(int n, int total) {
    return 'جملہ $n از $total';
  }

  @override
  String get alarmPhraseTypeHere => 'یہاں لکھیں';

  @override
  String get alarmPhraseOnTrack => 'ابھی تک کوئی غلطی نہیں';

  @override
  String get alarmPhraseMistake => 'کہیں غلطی ہے۔ آخری حروف دیکھیں۔';

  @override
  String get alarmPhrase1 => 'Namaz neend se behtar hai';

  @override
  String get alarmPhrase2 => 'Alhamdulillah jis ne hamein zindagi di';

  @override
  String get alarmPhrase3 => 'Ay mere Rab, mera ilm barha de';

  @override
  String get alarmShakePrompt => 'اپنا فون ہلائیں';

  @override
  String alarmAyahOf(int n, int total) {
    return 'آیت $n از $total';
  }

  @override
  String get alarmAyahPrompt => 'الفاظ کو دائیں طرف سے ترتیب سے چھوئیں';

  @override
  String get alarmAyahWrong => 'اگلا لفظ کوئی اور ہے';

  @override
  String get alarmNeedExact => 'الارم کی اجازت دیں تاکہ یہ وقت پر بجے۔';

  @override
  String get alarmNeedNotifications =>
      'اطلاعات کی اجازت دیں تاکہ الارم نظر آئے۔';

  @override
  String get alarmNeedFullScreen =>
      'فل اسکرین اطلاعات کی اجازت دیں تاکہ الارم لاک اسکرین پر کھلے۔';

  @override
  String get alarmNeedVolume => 'فون کا الارم والیوم بند ہے۔ اسے بڑھائیں۔';

  @override
  String get alarmNeedLockScreen =>
      'اس فون پر ایپ کے لیے “Show on Lock screen” اور “Autostart” بھی آن کریں۔';

  @override
  String get alarmAllow => 'اجازت دیں';

  @override
  String get alarmDone => 'ہو گیا';

  @override
  String get alarmNotSet => 'الارم نہیں لگ سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get alarmSoundCredit =>
      'اذان assabile.com سے لی گئی ہے۔ رنگ ٹونز اسی ایپ کے لیے بنائی گئی ہیں۔';

  @override
  String get duas => 'دعائیں';

  @override
  String get duasSource => 'قرآن اور صحیح احادیث سے';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعائیں',
      one: '1 دعا',
    );
    return '$_temp0';
  }

  @override
  String duaTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار',
      one: 'ایک بار',
    );
    return '$_temp0';
  }

  @override
  String get duaCounterRestart => 'دوبارہ شروع کریں';

  @override
  String get duaQuran => 'قرآن';

  @override
  String get duaAbuDawud => 'سنن ابو داؤد';

  @override
  String get duaTirmidhi => 'جامع ترمذی';

  @override
  String get duaIbnMajah => 'سنن ابن ماجہ';

  @override
  String get duaNasaiKubra => 'نسائی، السنن الکبریٰ';

  @override
  String get duaIbnHibban => 'صحیح ابن حبان';

  @override
  String get duasCredit =>
      'عربی متن قرآن اور ہر دعا کے نیچے درج حدیث سے، درجہ بندی سمیت sunnah.com سے۔ صرف صحیح احادیث شامل ہیں۔ اردو زیادہ تر شائع شدہ تراجم سے hadith-api کے ذریعے، باقی اردو اور انگریزی اس ایپ کے لیے سادہ الفاظ میں لکھی گئی۔ آیات: صحیح انٹرنیشنل اور مودودی۔';
}
