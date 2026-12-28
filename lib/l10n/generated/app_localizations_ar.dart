// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دار الحق';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSurahs => 'السور';

  @override
  String get navJuz => 'الأجزاء';

  @override
  String get navQuran => 'القرآن';

  @override
  String get navHadith => 'الحديث';

  @override
  String get compilerBukhari => 'الإمام محمد بن إسماعيل البخاري';

  @override
  String get compilerMuslim => 'الإمام مسلم بن الحجاج';

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حديثًا',
      few: '$count أحاديث',
      two: 'حديثان',
      one: 'حديث واحد',
    );
    return '$_temp0';
  }

  @override
  String hadithDownloadSize(String size) {
    return 'تنزيل · $size';
  }

  @override
  String hadithDownloading(int percent) {
    return 'جارٍ التنزيل… $percent%';
  }

  @override
  String get hadithPreparing => 'جارٍ التحضير…';

  @override
  String get hadithDownloadOffline =>
      'لا يوجد اتصال بالإنترنت. اتصل ثم حاول مرة أخرى.';

  @override
  String get hadithDownloadUnavailable =>
      'هذه المجموعة غير متاحة للتنزيل الآن. حاول لاحقًا.';

  @override
  String get hadithDownloadDamaged => 'لم يكتمل التنزيل. حاول مرة أخرى.';

  @override
  String get hadithRemove => 'حذف التنزيل';

  @override
  String hadithRemoveConfirm(String name) {
    return 'حذف $name من هذا الجهاز؟ يمكنك تنزيله مرة أخرى في أي وقت.';
  }

  @override
  String hadithBookNumber(int number) {
    return 'الكتاب $number';
  }

  @override
  String get goToHadith => 'الانتقال إلى حديث';

  @override
  String get goToHadithHint => 'رقم الحديث، مثل 1 أو 8a';

  @override
  String hadithNotFound(String name) {
    return 'لا يوجد حديث بهذا الرقم في $name.';
  }

  @override
  String get hadithSearchHint => 'البخاري 2559، مسلم 812a، أو كلمات';

  @override
  String get hadithSearchEmpty => 'لم يُعثر على أحاديث.';

  @override
  String get hadithSearchNeedsDownload => 'نزّل مجموعة للبحث في أحاديثها.';

  @override
  String get hadithNoUrdu => 'الترجمة الأردية لهذه الرواية غير متاحة بعد.';

  @override
  String hadithNotDownloaded(String name) {
    return 'نزّل $name لتقرأه هنا.';
  }

  @override
  String get hadithTexts => 'النصوص';

  @override
  String get gradeSahih => 'صحيح';

  @override
  String get gradeHasan => 'حسن';

  @override
  String get gradeDaif => 'ضعيف';

  @override
  String get bookmarkHadith => 'حفظ الحديث';

  @override
  String get noHadithBookmarks =>
      'لا أحاديث محفوظة بعد. اضغط علامة الحفظ على أي حديث ليظهر هنا.';

  @override
  String get hadithChapter => 'باب';

  @override
  String get hadithCollectionsCredit =>
      'صحيح البخاري وصحيح مسلم: النص العربي والترجمات الإنجليزية (محمد محسن خان؛ عبد الحميد صديقي) من sunnah.com؛ الترجمات الأردية (مولانا محمد داود راز؛ سلطان محمود جلالبوري) عبر hadith-api. تُنزَّل عند الطلب.';

  @override
  String get navSearch => 'بحث';

  @override
  String get navBookmarks => 'المحفوظات';

  @override
  String get navSaved => 'المحفوظات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get search => 'بحث';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get close => 'إغلاق';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get share => 'مشاركة';

  @override
  String get shareAsImage => 'مشاركة كصورة';

  @override
  String get imageStyleGreen => 'أخضر';

  @override
  String get imageStyleCream => 'كريمي';

  @override
  String get imageStyleNight => 'ليلي';

  @override
  String get shareImageFailed => 'تعذّر إنشاء الصورة. حاول مرة أخرى.';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get pressBackAgainToExit => 'اضغط رجوع مرة أخرى للخروج';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get qibla => 'القبلة';

  @override
  String get qiblaFacing => 'أنت تتجه نحو القبلة';

  @override
  String qiblaTurnRight(String degrees) {
    return 'استدر يمينًا $degrees°';
  }

  @override
  String qiblaTurnLeft(String degrees) {
    return 'استدر يسارًا $degrees°';
  }

  @override
  String qiblaBearing(String degrees) {
    return 'القبلة: $degrees° من الشمال';
  }

  @override
  String qiblaDistance(String km) {
    return '$km كم إلى مكة المكرمة';
  }

  @override
  String get qiblaLocating => 'جارٍ تحديد موقعك…';

  @override
  String get qiblaNeedsLocation =>
      'اسمح بالوصول إلى الموقع لتحديد القبلة. يبقى موقعك على هذا الهاتف.';

  @override
  String get qiblaLocationOff => 'شغّل خدمة الموقع لتحديد القبلة.';

  @override
  String get qiblaAllow => 'السماح بالموقع';

  @override
  String get qiblaOpenSettings => 'فتح الإعدادات';

  @override
  String qiblaNoCompass(String degrees) {
    return 'لا يحتوي هذا الهاتف على مستشعر بوصلة. اتجه $degrees° من الشمال (باتجاه عقارب الساعة).';
  }

  @override
  String get qiblaCalibrate =>
      'أمسك هاتفك بشكل مسطح بعيدًا عن المعادن والمغناطيس. إن بدا الاتجاه غير دقيق فحرّكه على شكل الرقم 8.';

  @override
  String get hijriCalendar => 'التقويم الهجري';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarNote =>
      'تتبع التواريخ التقويم الهجري الحسابي وقد تختلف بيوم عن رؤية الهلال المحلية. يمكنك تعديلها أدناه.';

  @override
  String get eventNewYear => 'رأس السنة الهجرية';

  @override
  String get eventAshura => 'يوم عاشوراء';

  @override
  String get eventRamadan => 'بداية رمضان';

  @override
  String get eventEidFitr => 'عيد الفطر';

  @override
  String get eventArafah => 'يوم عرفة';

  @override
  String get eventEidAdha => 'عيد الأضحى';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get goHome => 'الذهاب إلى الرئيسية';

  @override
  String get notFound => 'تعذّر العثور على هذه الصفحة.';

  @override
  String get genericError => 'حدث خطأ.';

  @override
  String get quranTitle => 'القرآن الكريم';

  @override
  String get surah => 'سورة';

  @override
  String get surahs => 'السور';

  @override
  String get juz => 'الجزء';

  @override
  String get page => 'الصفحة';

  @override
  String get hizb => 'الحزب';

  @override
  String get ruku => 'الركوع';

  @override
  String get manzil => 'المنزل';

  @override
  String get verse => 'آية';

  @override
  String get ayah => 'آية';

  @override
  String get translation => 'الترجمة';

  @override
  String get translations => 'الترجمات';

  @override
  String get makkah => 'مكية';

  @override
  String get madinah => 'مدنية';

  @override
  String get makki => 'مكية';

  @override
  String get madani => 'مدنية';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String get searchPlaceholder => 'ابحث في القرآن والحديث';

  @override
  String get voiceSearch => 'البحث الصوتي';

  @override
  String get voiceSearchLanguage => 'لغة البحث الصوتي';

  @override
  String get voiceSearchPrompt => 'قل اسم سورة أو آية أو حديث';

  @override
  String get voiceSearchUnavailable => 'البحث الصوتي غير متاح على هذا الهاتف.';

  @override
  String get noTranslationSelected => 'لم تُختر ترجمة';

  @override
  String get selectTranslation => 'اختر ترجمة';

  @override
  String get showArabic => 'إظهار العربية';

  @override
  String get showTranslation => 'إظهار الترجمة';

  @override
  String get arabicOnly => 'العربية فقط';

  @override
  String get fontSizeArabic => 'حجم النص العربي';

  @override
  String get fontSizeTranslation => 'حجم نص الترجمة';

  @override
  String get preview => 'معاينة';

  @override
  String get copyVerse => 'نسخ الآية';

  @override
  String get bookmarkVerse => 'حفظ هذه الآية';

  @override
  String get sajdahRecommended => 'سجدة مستحبة';

  @override
  String get sajdahObligatory => 'سجدة واجبة';

  @override
  String translatedBy(String name) {
    return 'ترجمة: $name';
  }

  @override
  String juzNumber(int number) {
    return 'الجزء $number';
  }

  @override
  String hizbNumber(int number) {
    return 'الحزب $number';
  }

  @override
  String pageNumber(int number) {
    return 'الصفحة $number';
  }

  @override
  String continuingSurah(String name, int ayah) {
    return 'تتمة سورة $name من الآية $ayah';
  }

  @override
  String verseSemantics(String surah, int ayah) {
    return 'سورة $surah، الآية $ayah';
  }

  @override
  String surahSemantics(int number, String name) {
    return 'السورة $number، $name';
  }

  @override
  String get basmalahSemantics => 'البسملة';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String get resumeReading => 'متابعة';

  @override
  String get startReading => 'ابدأ القراءة';

  @override
  String get continueReadingEmpty => 'ابدأ القراءة وسيُحفظ موضعك هنا.';

  @override
  String get goToVerse => 'الانتقال إلى آية';

  @override
  String get goToVerseHint => 'مثل 2:255 أو يس أو الجزء 30';

  @override
  String get goToVerseOrHadith => 'انتقل إلى آية أو حديث، أو اسأل';

  @override
  String get goToVerseOrHadithHint => 'مثل 2:255، البخاري 2559، من هو عيسى؟';

  @override
  String get goToAyah => 'الانتقال إلى آية';

  @override
  String ayahNumberRange(int max) {
    return 'رقم الآية (1–$max)';
  }

  @override
  String get invalidReference => 'هذا المرجع غير موجود في القرآن.';

  @override
  String get quickAccess => 'وصول سريع';

  @override
  String get quickAccessAdd => 'إضافة إلى الوصول السريع';

  @override
  String get quickAccessRemove => 'إزالة من الوصول السريع';

  @override
  String get quickAccessAdded => 'أُضيفت إلى الوصول السريع';

  @override
  String get quickAccessRemoved => 'أُزيلت من الوصول السريع';

  @override
  String get ayatAlKursi => 'آية الكرسي';

  @override
  String get sort => 'ترتيب';

  @override
  String get recentBookmarks => 'أحدث المحفوظات';

  @override
  String get readBySurah => 'القراءة حسب السورة';

  @override
  String get readByJuz => 'القراءة حسب الجزء';

  @override
  String get previousJuz => 'الجزء السابق';

  @override
  String get nextJuz => 'الجزء التالي';

  @override
  String get previousSurah => 'السورة السابقة';

  @override
  String get nextSurah => 'السورة التالية';

  @override
  String progressRead(int percent) {
    return 'قُرئ $percent%';
  }

  @override
  String get filterSurahs => 'ابحث بالرقم أو الاسم';

  @override
  String get filterAll => 'الكل';

  @override
  String get wordByWord => 'كلمة بكلمة';

  @override
  String get wordMeaningsCredit => 'المعاني الأردية للكلمات: Quran.com';

  @override
  String get copyArabic => 'نسخ النص العربي';

  @override
  String get copyTranslation => 'نسخ الترجمة';

  @override
  String get copyBoth => 'نسخ النص والترجمة';

  @override
  String get copyWithBasmalah => 'النسخ مع البسملة';

  @override
  String get copyVerseKey => 'نسخ رقم الآية';

  @override
  String get openDetail => 'تفاصيل الآية';

  @override
  String get readInContext => 'القراءة في السياق';

  @override
  String get removeBookmark => 'إزالة من المحفوظات';

  @override
  String get bookmarkAdded => 'حُفظت الآية';

  @override
  String get bookmarkRemoved => 'أُزيلت من المحفوظات';

  @override
  String get verseActions => 'خيارات الآية';

  @override
  String get searchTry => 'جرّب';

  @override
  String get goTo => 'انتقال إلى';

  @override
  String get versesSection => 'الآيات';

  @override
  String noResults(String query) {
    return 'لم تُطابق أي آية «$query».';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا آيات',
    );
    return '$_temp0';
  }

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String get clear => 'مسح';

  @override
  String get scopeArabic => 'العربية';

  @override
  String get scopeTranslation => 'الترجمة';

  @override
  String get scopeBoth => 'كلاهما';

  @override
  String get anySurah => 'أي سورة';

  @override
  String get anyJuz => 'أي جزء';

  @override
  String get loadMore => 'عرض المزيد';

  @override
  String get bookmarksEmpty => 'لا محفوظات بعد. اضغط ⋯ على أي آية لحفظها.';

  @override
  String get sortNewest => 'الأحدث أولاً';

  @override
  String get sortMushaf => 'ترتيب المصحف';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get note => 'ملاحظة';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSepia => 'بني فاتح';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageUrdu => 'الأردية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get reading => 'القراءة';

  @override
  String get keepScreenAwake => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get showMarkers => 'إظهار علامات الجزء والحزب والصفحة';

  @override
  String get manageTranslations => 'اختيار الترجمات وترتيبها';

  @override
  String get yourData => 'بياناتك';

  @override
  String get resetProgress => 'إعادة ضبط تقدم القراءة';

  @override
  String get resetProgressConfirm =>
      'سيؤدي هذا إلى مسح كل مواضع القراءة المحفوظة. تبقى المحفوظات كما هي.';

  @override
  String get progressReset => 'مُسح تقدم القراءة';

  @override
  String get exportBookmarks => 'تصدير المحفوظات';

  @override
  String get importBookmarks => 'استيراد المحفوظات';

  @override
  String importedBookmarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُوردت $count آية',
      many: 'استُوردت $count آية',
      few: 'استُوردت $count آيات',
      two: 'استُوردت آيتان',
      one: 'استُوردت آية واحدة',
      zero: 'لم تُستورد محفوظات',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'هذا الملف ليس ملف محفوظات صالحاً.';

  @override
  String get installed => 'المثبتة';

  @override
  String get availableToDownload => 'متاحة للتنزيل';

  @override
  String get bundled => 'مضمّنة';

  @override
  String get download => 'تنزيل';

  @override
  String get downloading => 'جارٍ التنزيل…';

  @override
  String get downloadFailed => 'فشل التنزيل. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get loadEditionsFailed =>
      'تعذّر تحميل قائمة الترجمات. تحقق من الاتصال.';

  @override
  String get translationOrderHint =>
      'تظهر الترجمات المختارة في القارئ بهذا الترتيب. اسحب لإعادة الترتيب.';

  @override
  String get atLeastOneTranslation =>
      'أبقِ ترجمة واحدة على الأقل، أو استخدم وضع العربية فقط.';

  @override
  String get aboutSources => 'حول التطبيق والمصادر';

  @override
  String get arabicText => 'النص العربي';

  @override
  String get font => 'الخط';

  @override
  String get fontCredit =>
      'خطوط المصحف: KFGQPC Nastaleeq من مجمع الملك فهد لطباعة المصحف الشريف، مجاني الاستخدام والتوزيع؛ وIndoPak Nastaleeq من QuranWBW (أيمن صديقي)، مبني على Al Qalam Quran Majeed، وأرقام الآيات من KFGQPC؛ وScheherazade New من SIL Global؛ وAmiri Quran من The Amiri Project Authors. وللأردية: Noto Nastaliq Urdu من The Noto Project Authors. والباقي مرخّص برخصة SIL Open Font License 1.1.';

  @override
  String get quranFont => 'خط المصحف';

  @override
  String get viewLicences => 'عرض التراخيص';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get dataVersion => 'إصدار البيانات';

  @override
  String get aboutBody =>
      'يُعرض النص القرآني كما ورد من مصدره تماماً، بالرسم العثماني، ولا يعدّله هذا التطبيق أبداً. والترجمات من عمل المترجمين المذكورين أدناه.';

  @override
  String get preparingQuran => 'جارٍ تجهيز القرآن للقراءة دون اتصال…';

  @override
  String get dbErrorTitle => 'تعذّر فتح قاعدة بيانات القرآن';

  @override
  String get dbErrorBody =>
      'محفوظاتك مخزنة بشكل منفصل وهي آمنة. حاول مرة أخرى، أو استعد قاعدة بيانات القرآن من حزمة التطبيق.';

  @override
  String get restoreDatabase => 'استعادة قاعدة بيانات القرآن';

  @override
  String get recitation => 'التلاوة';

  @override
  String get recitationSettingsHint =>
      'القارئ، الترجمة الأردية الصوتية، التنزيلات';

  @override
  String get playFromHere => 'استمع من هذه الآية';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get stopPlayback => 'إيقاف';

  @override
  String get nextVerse => 'الآية التالية';

  @override
  String get previousVerse => 'الآية السابقة';

  @override
  String get listenTo => 'الاستماع إلى';

  @override
  String get modeArabic => 'العربية';

  @override
  String get modeUrdu => 'الأردية';

  @override
  String get modeArabicUrdu => 'العربية + الأردية';

  @override
  String get reciter => 'القارئ';

  @override
  String get urduTranslationAudio => 'الترجمة الأردية (صوت)';

  @override
  String get offlineAudio => 'الصوت دون اتصال';

  @override
  String get offlineAudioHint =>
      'يُبث الصوت عبر الإنترنت. نزّل السور للاستماع دون اتصال.';

  @override
  String get deleteAllDownloads => 'حذف كل التنزيلات';

  @override
  String get audioPlayFailed =>
      'تعذّر تشغيل التلاوة. تحقّق من الاتصال، أو نزّل هذه السورة.';

  @override
  String get downloaded => 'تم التنزيل';

  @override
  String get recitationCredit =>
      'تُبث التلاوات آيةً آية والترجمة الأردية الصوتية من EveryAyah.com.';

  @override
  String audioStorageUsed(String size) {
    return 'المساحة المستخدمة: $size';
  }

  @override
  String get ayahOfTheDay => 'آية اليوم';

  @override
  String get hadithOfTheDay => 'حديث اليوم';

  @override
  String get hadith => 'حديث';

  @override
  String get sahihBukhari => 'صحيح البخاري';

  @override
  String get sahihMuslim => 'صحيح مسلم';

  @override
  String get sahihGrade => 'صحيح';

  @override
  String get verifySource => 'تحقق من المصدر';

  @override
  String get hideArabic => 'إخفاء العربية';

  @override
  String get openLinkFailed => 'تعذّر فتح الرابط.';

  @override
  String get followUs => 'تابعنا';

  @override
  String get dailyCardSettings => 'آية اليوم وحديث اليوم';

  @override
  String get dailyCardShow => 'العرض في الشاشة الرئيسية';

  @override
  String get dailyContentBoth => 'كلاهما';

  @override
  String get dailyContentHint =>
      'آية وحديث صحيح من البخاري ومسلم بالتناوب كل يوم.';

  @override
  String get dailyReminder => 'تذكير يومي';

  @override
  String get dailyReminderHint => 'إشعار كل يوم بآية اليوم أو حديث اليوم';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get notificationsBlocked =>
      'الإشعارات متوقفة لهذا التطبيق. فعّلها من إعدادات الهاتف.';

  @override
  String get jumuahMubarak => 'جمعة مباركة';

  @override
  String get fridayKahfHint => 'قراءة سورة الكهف يوم الجمعة سنة.';

  @override
  String get readKahf => 'اقرأ سورة الكهف';

  @override
  String get listen => 'استمع';

  @override
  String kahfProgress(String verseKey) {
    return 'الكهف · $verseKey · تابع';
  }

  @override
  String get yourReading => 'قراءتك';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
    );
    return '$_temp0';
  }

  @override
  String get noStreak => 'اقرأ اليوم لتبدأ سلسلتك';

  @override
  String minutesThisWeek(int minutes) {
    return '$minutes دقيقة هذا الأسبوع';
  }

  @override
  String get bestStreak => 'أطول سلسلة';

  @override
  String get currentStreak => 'السلسلة الحالية';

  @override
  String get daysRead => 'أيام القراءة';

  @override
  String get khatamsCompleted => 'الختمات المكتملة';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get last30Days => 'آخر 30 يومًا';

  @override
  String get readingStatsHint =>
      'يُحسب اليوم بقراءة دقيقة، أو بإتمام ورد من خطة الختم.';

  @override
  String get khatamPlanner => 'خطة ختم القرآن';

  @override
  String get khatamPromo =>
      'اختم القرآن كاملًا في 30 يومًا، أو في أي عدد من الأيام تختاره.';

  @override
  String get khatamSetupTitle => 'اختم القرآن في';

  @override
  String khatamDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String khatamPagesPerDay(int pages) {
    return 'نحو $pages صفحة يوميًا';
  }

  @override
  String get khatamStart => 'ابدأ الخطة';

  @override
  String khatamStartsToday(String date) {
    return 'تبدأ اليوم وتنتهي في $date';
  }

  @override
  String khatamDayOf(int day, int days) {
    return 'اليوم $day من $days';
  }

  @override
  String get khatamOnTrack => 'على الموعد';

  @override
  String khatamBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $count يومًا',
      few: 'متأخر $count أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String khatamAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متقدم $count يومًا',
      few: 'متقدم $count أيام',
      two: 'متقدم يومين',
      one: 'متقدم يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get khatamNextReading => 'الورد التالي';

  @override
  String khatamDayLabel(int day) {
    return 'اليوم $day';
  }

  @override
  String khatamPages(int from, int to) {
    return 'الصفحات $from–$to';
  }

  @override
  String khatamOnePage(int page) {
    return 'الصفحة $page';
  }

  @override
  String get khatamRead => 'اقرأ';

  @override
  String get khatamMarkRead => 'تمت القراءة';

  @override
  String khatamReadCount(int done, int total) {
    return '$done من $total مكتمل';
  }

  @override
  String khatamFinishBy(String date) {
    return 'تنتهي $date';
  }

  @override
  String get khatamComplete => 'تم ختم القرآن';

  @override
  String get khatamCompleteBody =>
      'ما شاء الله! لقد قرأت القرآن كاملًا. تقبّل الله منك.';

  @override
  String get khatamNewPlan => 'ابدأ خطة جديدة';

  @override
  String get khatamEnd => 'إنهاء الخطة';

  @override
  String get khatamEndConfirm => 'إنهاء هذه الخطة؟ سيُمحى تقدّمها.';

  @override
  String get khatamAllReadings => 'كل الأوراد';

  @override
  String get hadithArabicSetting => 'النص العربي للحديث';

  @override
  String get hijriAdjustment => 'تعديل التاريخ الهجري';

  @override
  String get hijriAdjustmentNone => 'بدون تعديل';

  @override
  String get decrease => 'إنقاص';

  @override
  String get increase => 'زيادة';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'محرم',
      '2': 'صفر',
      '3': 'ربيع الأول',
      '4': 'ربيع الآخر',
      '5': 'جمادى الأولى',
      '6': 'جمادى الآخرة',
      '7': 'رجب',
      '8': 'شعبان',
      '9': 'رمضان',
      '10': 'شوال',
      '11': 'ذو القعدة',
      '12': 'ذو الحجة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year هـ';
  }

  @override
  String get hadithCredit =>
      'نصوص الأحاديث وترجماتها الإنجليزية من sunnah.com. والترجمات الأردية من HadeethEnc.com دون تعديل حيث يتطابق اللفظ، وإلا فمن ترجمة صحيح البخاري للشيخ محمد داود راز وترجمة صحيح مسلم لسلطان محمود جلالبوري، بدءًا من ذكر الصحابي. لا يُنقل إلا من صحيح البخاري وصحيح مسلم، ويرتبط كل حديث بصفحته على sunnah.com مع سنده كاملًا.';

  @override
  String get backToStart => 'العودة إلى البداية';

  @override
  String get mushafView => 'عرض المصحف';

  @override
  String get translationView => 'عرض الترجمة';

  @override
  String get mushaf => 'المصحف';

  @override
  String get goToPage => 'الانتقال إلى صفحة';

  @override
  String pageNumberRange(int max) {
    return 'رقم الصفحة (1–$max)';
  }

  @override
  String get addToCollection => 'إضافة إلى مجموعة';

  @override
  String get changeCollection => 'تغيير المجموعة';

  @override
  String get collection => 'المجموعة';

  @override
  String get newCollection => 'مجموعة جديدة';

  @override
  String get newCollectionHint => 'مثلًا: للحفظ';

  @override
  String get noCollection => 'بلا مجموعة';

  @override
  String get searchBookmarks => 'ابحث في المحفوظات والملاحظات';

  @override
  String get bookmarksNoMatch => 'لا توجد محفوظات أو ملاحظات تطابق بحثك.';

  @override
  String get browseSurahs => 'تصفّح السور';

  @override
  String get audioStalled => 'تعذّر تشغيل هذه الآية. تحقّق من اتصالك.';

  @override
  String get display => 'العرض';

  @override
  String get downloadQueued => 'أُضيف إلى التنزيلات';

  @override
  String get downloadWholeQuran => 'تنزيل القرآن كاملًا';

  @override
  String downloadWholeQuranConfirm(String size) {
    return 'سيُحفظ كل سورة للاستماع دون اتصال: نحو $size حسب إعدادات التلاوة الحالية. يستمر التنزيل أثناء استخدامك التطبيق.';
  }

  @override
  String get downloadWifiOnly => 'التنزيل عبر Wi-Fi فقط';

  @override
  String get downloadsPaused => 'توقّف التنزيل. تحقّق من اتصالك.';

  @override
  String get waitingForWifi => 'في انتظار Wi-Fi للتنزيل';

  @override
  String downloadsInProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جارٍ تنزيل $count عنصر',
      few: 'جارٍ تنزيل $count عناصر',
      two: 'جارٍ تنزيل عنصرين',
      one: 'جارٍ تنزيل عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String aboutSize(String size) {
    return 'نحو $size';
  }

  @override
  String get fromAyah => 'من الآية';

  @override
  String get toAyah => 'إلى الآية';

  @override
  String get goToRecitedVerse => 'فتح هذه الآية في القارئ';

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يومًا',
      few: 'قبل $count أيام',
      two: 'قبل يومين',
      one: 'أمس',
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
    return '$count د';
  }

  @override
  String get loopSelection => 'تكرار التشغيل';

  @override
  String get loopSelectionHint => 'إعادة التحديد من بدايته عند انتهائه';

  @override
  String get moreOptions => 'خيارات أخرى';

  @override
  String get playRange => 'تشغيل نطاق من الآيات';

  @override
  String get playRangeHint => 'اختر الآية الأولى والأخيرة';

  @override
  String get playbackSpeed => 'السرعة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get repeatEachVerse => 'تكرار كل آية';

  @override
  String get repeatOff => 'مرة واحدة';

  @override
  String repeatTimes(int count) {
    return '$count×';
  }

  @override
  String get reportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get reportProblemHint => 'يفتح رسالة بريد بإصدار التطبيق';

  @override
  String get resetToDefault => 'استعادة الافتراضي';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get sleepEndOfSurah => 'نهاية السورة';

  @override
  String get sleepOff => 'إيقاف';

  @override
  String get sleepTimer => 'مؤقت الإيقاف';

  @override
  String sleepTimeLeft(int count) {
    return 'يتوقّف بعد $count د';
  }

  @override
  String get sourceDetails => 'تفاصيل المصدر';

  @override
  String get textSize => 'حجم النص';

  @override
  String get urduFont => 'خط الأردية';

  @override
  String get urduFontNastaliq => 'نستعليق';

  @override
  String get urduFontNaskh => 'نسخ';

  @override
  String get smartSearch => 'البحث الذكي';

  @override
  String get smartSearchIntro =>
      'اسأل بكلماتك، مثل «من هو عيسى؟»، لتجد الآيات والأحاديث المتعلقة به.';

  @override
  String smartSearchOffline(String size) {
    return 'يعمل دون اتصال بعد تنزيل واحد بحجم $size.';
  }

  @override
  String get smartSearchHint => 'اطرح سؤالًا…';

  @override
  String get smartSearchSearching => 'جارٍ البحث…';

  @override
  String get smartSearchDisclaimer =>
      'النتائج مطابقة بالمعنى لا بالألفاظ. اقرأ كلًّا منها في سياقه.';

  @override
  String smartSearchHadithMissing(String names) {
    return 'نزّل $names من تبويب الحديث لتضمينها.';
  }

  @override
  String get smartSearchUnavailable =>
      'البحث الذكي غير متاح للتنزيل الآن. يرجى المحاولة لاحقًا.';

  @override
  String smartSearchAsk(String query) {
    return 'ابحث بالمعنى عن آيات وأحاديث حول «$query»';
  }

  @override
  String get smartSearchAutoDownload => 'تنزيل البحث الذكي تلقائيًا';

  @override
  String get smartSearchAutoDownloadHint =>
      'عبر Wi-Fi فقط، نحو 52 ميغابايت، ليعمل السؤال دون اتصال.';

  @override
  String get searchShowingResultsFor => 'نتائج البحث عن';

  @override
  String get downloadNoSpace =>
      'لا توجد مساحة كافية على الهاتف. أفرغ بعض المساحة وحاول مرة أخرى.';

  @override
  String get fajrAlarm => 'منبه الفجر';

  @override
  String get fajrAlarmHint => 'استيقظ لصلاة الفجر على الأذان أو نغمة';

  @override
  String get calendar => 'التقويم';

  @override
  String get namesOfAllah => 'أسماء الله الحسنى';

  @override
  String get namesShort => '99 اسمًا';

  @override
  String get namesSource => 'بترتيب جامع الترمذي 3507';

  @override
  String get namesCredit =>
      'القائمة والمعاني: مشروع asmaulhusna (رخصة MIT)، مع تصحيح بعض المعاني بمقارنتها بقوائم منشورة أخرى. الترتيب كما في جامع الترمذي 3507.';

  @override
  String get fajrToday => 'فجر اليوم';

  @override
  String get fajrTomorrow => 'فجر الغد';

  @override
  String get fajrNeedsLocation =>
      'اسمح بالوصول إلى الموقع لحساب وقت الفجر في مكانك. يبقى موقعك على هذا الهاتف.';

  @override
  String get fajrLocationOff => 'شغّل خدمة الموقع لحساب وقت الفجر.';

  @override
  String get fajrLocationFailed => 'تعذّر تحديد موقعك. حاول مرة أخرى.';

  @override
  String get alarmAtFajr => 'عند الفجر';

  @override
  String get alarmAtFajrHint => 'يتبع وقت الفجر مع تغيّره على مدار السنة';

  @override
  String get alarmSetTime => 'وقت محدد';

  @override
  String get alarmOff => 'المنبه متوقف';

  @override
  String get alarmTurnOn => 'تشغيل المنبه';

  @override
  String get alarmRepeat => 'التكرار';

  @override
  String get alarmEveryDay => 'كل يوم';

  @override
  String get alarmOnce => 'مرة واحدة';

  @override
  String get alarmTask => 'طريقة الإيقاف';

  @override
  String get alarmTaskPhrase => 'عبارة';

  @override
  String get alarmTaskPhraseHint => 'اكتب 3 عبارات قصيرة دون أخطاء';

  @override
  String get alarmTaskShake => 'هزّ';

  @override
  String get alarmTaskShakeHint => 'هزّ الهاتف 20 مرة';

  @override
  String get alarmTaskAyah => 'آية';

  @override
  String get alarmTaskAyahHint => 'المس كلمات 3 آيات قصيرة بالترتيب';

  @override
  String get alarmTaskTry => 'جرّبها';

  @override
  String get alarmSound => 'الصوت';

  @override
  String get alarmSoundHint => 'المس صوتًا لسماعه بمستوى صوت المنبه في هاتفك.';

  @override
  String get soundAdhan => 'الأذان';

  @override
  String get soundChimes => 'أجراس الصباح';

  @override
  String get soundSunrise => 'الشروق';

  @override
  String get soundMarimba => 'ماريمبا';

  @override
  String get soundBell => 'جرس المنبه';

  @override
  String get soundBeep => 'صفير رقمي';

  @override
  String get soundPhone => 'صوت منبه الهاتف';

  @override
  String get alarmSnooze => 'غفوة';

  @override
  String get alarmSnoozeFor => 'مدة الغفوة';

  @override
  String alarmSnoozeButton(int minutes) {
    return 'غفوة $minutes د';
  }

  @override
  String get alarmSnoozedUntil => 'غفوة حتى';

  @override
  String get alarmTurnOff => 'إيقاف';

  @override
  String get alarmNotificationBody => 'المس لإيقافه';

  @override
  String alarmRingsIn(int hours, int minutes) {
    return 'يرنّ بعد $hours س و$minutes د';
  }

  @override
  String alarmPhraseOf(int n, int total) {
    return 'العبارة $n من $total';
  }

  @override
  String get alarmPhraseTypeHere => 'اكتبها هنا';

  @override
  String get alarmPhraseOnTrack => 'لا أخطاء حتى الآن';

  @override
  String get alarmPhraseMistake => 'هناك خطأ. راجع الحروف الأخيرة.';

  @override
  String get alarmPhrase1 => 'الصلاة خير من النوم';

  @override
  String get alarmPhrase2 => 'الحمد لله الذي أحيانا';

  @override
  String get alarmPhrase3 => 'رب زدني علما';

  @override
  String get alarmShakePrompt => 'هزّ هاتفك';

  @override
  String alarmAyahOf(int n, int total) {
    return 'الآية $n من $total';
  }

  @override
  String get alarmAyahPrompt => 'المس الكلمات بالترتيب من اليمين';

  @override
  String get alarmAyahWrong => 'الكلمة التالية غيرها';

  @override
  String get alarmNeedExact => 'اسمح بالمنبهات ليرنّ في وقته.';

  @override
  String get alarmNeedNotifications => 'اسمح بالإشعارات ليظهر المنبه.';

  @override
  String get alarmNeedFullScreen =>
      'اسمح بالإشعارات بملء الشاشة ليظهر فوق شاشة القفل.';

  @override
  String get alarmNeedVolume => 'صوت المنبه في هاتفك مغلق. ارفعه.';

  @override
  String get alarmNeedLockScreen =>
      'في هذا الهاتف، فعّل أيضًا “Show on Lock screen” و“Autostart” للتطبيق.';

  @override
  String get alarmAllow => 'السماح';

  @override
  String get alarmDone => 'تم';

  @override
  String get alarmNotSet => 'تعذّر ضبط المنبه. حاول مرة أخرى.';

  @override
  String get alarmSoundCredit =>
      'الأذان من موقع assabile.com. والنغمات أُعدّت لهذا التطبيق.';

  @override
  String get duas => 'الأدعية';

  @override
  String get duasSource => 'من القرآن والأحاديث الصحيحة';

  @override
  String duasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعاء',
      few: '$count أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String duaTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get duaCounterRestart => 'ابدأ من جديد';

  @override
  String get duaQuran => 'القرآن';

  @override
  String get duaAbuDawud => 'سنن أبي داود';

  @override
  String get duaTirmidhi => 'جامع الترمذي';

  @override
  String get duaIbnMajah => 'سنن ابن ماجه';

  @override
  String get duaNasaiKubra => 'السنن الكبرى للنسائي';

  @override
  String get duaIbnHibban => 'صحيح ابن حبان';

  @override
  String get duasCredit =>
      'النص العربي من القرآن ومن الحديث المذكور تحت كل دعاء، مع درجته، من sunnah.com. لا تتضمن إلا الأحاديث الصحيحة. الأردية في معظمها من الترجمات المنشورة عبر hadith-api، وبقيتها والإنجليزية كُتبت بعبارة سهلة لهذا التطبيق. الآيات: صحيح إنترناشونال والمودودي.';
}
