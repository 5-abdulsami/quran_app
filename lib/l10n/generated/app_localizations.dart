import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Dar ul Haq'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get navSurahs;

  /// No description provided for @navJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get navJuz;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get navHadith;

  /// No description provided for @compilerBukhari.
  ///
  /// In en, this message translates to:
  /// **'Imam Muhammad ibn Ismail al-Bukhari'**
  String get compilerBukhari;

  /// No description provided for @compilerMuslim.
  ///
  /// In en, this message translates to:
  /// **'Imam Muslim ibn al-Hajjaj'**
  String get compilerMuslim;

  /// No description provided for @hadithCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hadith} other{{count} hadith}}'**
  String hadithCount(int count);

  /// No description provided for @hadithDownloadSize.
  ///
  /// In en, this message translates to:
  /// **'Download · {size}'**
  String hadithDownloadSize(String size);

  /// No description provided for @hadithDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String hadithDownloading(int percent);

  /// No description provided for @hadithPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get hadithPreparing;

  /// No description provided for @hadithDownloadOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Connect and try again.'**
  String get hadithDownloadOffline;

  /// No description provided for @hadithDownloadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This collection is not available to download right now. Please try again later.'**
  String get hadithDownloadUnavailable;

  /// No description provided for @hadithDownloadDamaged.
  ///
  /// In en, this message translates to:
  /// **'The download did not complete. Please try again.'**
  String get hadithDownloadDamaged;

  /// No description provided for @hadithRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get hadithRemove;

  /// No description provided for @hadithRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this device? You can download it again any time.'**
  String hadithRemoveConfirm(String name);

  /// No description provided for @hadithBookNumber.
  ///
  /// In en, this message translates to:
  /// **'Book {number}'**
  String hadithBookNumber(int number);

  /// No description provided for @goToHadith.
  ///
  /// In en, this message translates to:
  /// **'Go to hadith'**
  String get goToHadith;

  /// No description provided for @goToHadithHint.
  ///
  /// In en, this message translates to:
  /// **'Hadith number, e.g. 1 or 8a'**
  String get goToHadithHint;

  /// No description provided for @hadithNotFound.
  ///
  /// In en, this message translates to:
  /// **'No hadith with that number in {name}.'**
  String hadithNotFound(String name);

  /// No description provided for @hadithSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Bukhari 2559, Muslim 812a, or words'**
  String get hadithSearchHint;

  /// No description provided for @hadithSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hadith found.'**
  String get hadithSearchEmpty;

  /// No description provided for @hadithSearchNeedsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download a collection to search its hadith.'**
  String get hadithSearchNeedsDownload;

  /// No description provided for @hadithNoUrdu.
  ///
  /// In en, this message translates to:
  /// **'An Urdu translation of this narration is not available yet.'**
  String get hadithNoUrdu;

  /// No description provided for @hadithNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Download {name} to read it here.'**
  String hadithNotDownloaded(String name);

  /// No description provided for @hadithTexts.
  ///
  /// In en, this message translates to:
  /// **'Texts'**
  String get hadithTexts;

  /// No description provided for @gradeSahih.
  ///
  /// In en, this message translates to:
  /// **'Sahih'**
  String get gradeSahih;

  /// No description provided for @gradeHasan.
  ///
  /// In en, this message translates to:
  /// **'Hasan'**
  String get gradeHasan;

  /// No description provided for @gradeDaif.
  ///
  /// In en, this message translates to:
  /// **'Da‘if'**
  String get gradeDaif;

  /// No description provided for @bookmarkHadith.
  ///
  /// In en, this message translates to:
  /// **'Bookmark hadith'**
  String get bookmarkHadith;

  /// No description provided for @noHadithBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked hadith yet. Tap the bookmark on any hadith to keep it here.'**
  String get noHadithBookmarks;

  /// No description provided for @hadithChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get hadithChapter;

  /// No description provided for @hadithCollectionsCredit.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari and Sahih Muslim: Arabic text and English translations (Muhammad Muhsin Khan; Abdul Hamid Siddiqui) from sunnah.com; Urdu translations (Maulana Muhammad Dawood Raz; Sultan Mahmood Jalalpuri) via hadith-api. Downloaded on request.'**
  String get hadithCollectionsCredit;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get navBookmarks;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @imageStyleGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get imageStyleGreen;

  /// No description provided for @imageStyleCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get imageStyleCream;

  /// No description provided for @imageStyleNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get imageStyleNight;

  /// No description provided for @shareImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the image. Please try again.'**
  String get shareImageFailed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @qiblaFacing.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla'**
  String get qiblaFacing;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {degrees}°'**
  String qiblaTurnRight(String degrees);

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {degrees}°'**
  String qiblaTurnLeft(String degrees);

  /// No description provided for @qiblaBearing.
  ///
  /// In en, this message translates to:
  /// **'Qibla: {degrees}° from North'**
  String qiblaBearing(String degrees);

  /// No description provided for @qiblaDistance.
  ///
  /// In en, this message translates to:
  /// **'{km} km to Makkah'**
  String qiblaDistance(String km);

  /// No description provided for @qiblaLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get qiblaLocating;

  /// No description provided for @qiblaNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location to find the Qibla. Your location stays on this phone.'**
  String get qiblaNeedsLocation;

  /// No description provided for @qiblaLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to find the Qibla.'**
  String get qiblaLocationOff;

  /// No description provided for @qiblaAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get qiblaAllow;

  /// No description provided for @qiblaOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get qiblaOpenSettings;

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'This phone has no compass sensor. Face {degrees}° from North (clockwise).'**
  String qiblaNoCompass(String degrees);

  /// No description provided for @qiblaCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone flat, away from metal and magnets. If the direction seems off, move it in a figure 8.'**
  String get qiblaCalibrate;

  /// No description provided for @hijriCalendar.
  ///
  /// In en, this message translates to:
  /// **'Islamic calendar'**
  String get hijriCalendar;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarNote.
  ///
  /// In en, this message translates to:
  /// **'Dates follow the tabular Islamic calendar and can differ by a day from the local moon sighting. Adjust them below.'**
  String get calendarNote;

  /// No description provided for @eventNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get eventNewYear;

  /// No description provided for @eventAshura.
  ///
  /// In en, this message translates to:
  /// **'Day of Ashura'**
  String get eventAshura;

  /// No description provided for @eventRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan begins'**
  String get eventRamadan;

  /// No description provided for @eventEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get eventEidFitr;

  /// No description provided for @eventArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get eventArafah;

  /// No description provided for @eventEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get eventEidAdha;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to the homepage'**
  String get goHome;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find that page.'**
  String get notFound;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get genericError;

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'The Quran'**
  String get quranTitle;

  /// No description provided for @surah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surah;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juz;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @hizb.
  ///
  /// In en, this message translates to:
  /// **'Hizb'**
  String get hizb;

  /// No description provided for @ruku.
  ///
  /// In en, this message translates to:
  /// **'Ruku'**
  String get ruku;

  /// No description provided for @manzil.
  ///
  /// In en, this message translates to:
  /// **'Manzil'**
  String get manzil;

  /// No description provided for @verse.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get verse;

  /// No description provided for @ayah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayah;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @translations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get translations;

  /// No description provided for @makkah.
  ///
  /// In en, this message translates to:
  /// **'Revealed in Makkah'**
  String get makkah;

  /// No description provided for @madinah.
  ///
  /// In en, this message translates to:
  /// **'Revealed in Madinah'**
  String get madinah;

  /// No description provided for @makki.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get makki;

  /// No description provided for @madani.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get madani;

  /// No description provided for @versesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String versesCount(int count);

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search Quran & Hadith'**
  String get searchPlaceholder;

  /// No description provided for @voiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Voice search'**
  String get voiceSearch;

  /// No description provided for @voiceSearchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice search language'**
  String get voiceSearchLanguage;

  /// No description provided for @voiceSearchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Say a surah, verse or hadith'**
  String get voiceSearchPrompt;

  /// No description provided for @voiceSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice search isn\'t available on this phone.'**
  String get voiceSearchUnavailable;

  /// No description provided for @noTranslationSelected.
  ///
  /// In en, this message translates to:
  /// **'No translation selected'**
  String get noTranslationSelected;

  /// No description provided for @selectTranslation.
  ///
  /// In en, this message translates to:
  /// **'Choose a translation'**
  String get selectTranslation;

  /// No description provided for @showArabic.
  ///
  /// In en, this message translates to:
  /// **'Show Arabic'**
  String get showArabic;

  /// No description provided for @showTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get showTranslation;

  /// No description provided for @arabicOnly.
  ///
  /// In en, this message translates to:
  /// **'Arabic only'**
  String get arabicOnly;

  /// No description provided for @fontSizeArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic text size'**
  String get fontSizeArabic;

  /// No description provided for @fontSizeTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation text size'**
  String get fontSizeTranslation;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @copyVerse.
  ///
  /// In en, this message translates to:
  /// **'Copy verse'**
  String get copyVerse;

  /// No description provided for @bookmarkVerse.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this verse'**
  String get bookmarkVerse;

  /// No description provided for @sajdahRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended prostration'**
  String get sajdahRecommended;

  /// No description provided for @sajdahObligatory.
  ///
  /// In en, this message translates to:
  /// **'Obligatory prostration'**
  String get sajdahObligatory;

  /// No description provided for @translatedBy.
  ///
  /// In en, this message translates to:
  /// **'Translated by {name}'**
  String translatedBy(String name);

  /// No description provided for @juzNumber.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String juzNumber(int number);

  /// No description provided for @hizbNumber.
  ///
  /// In en, this message translates to:
  /// **'Hizb {number}'**
  String hizbNumber(int number);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageNumber(int number);

  /// No description provided for @continuingSurah.
  ///
  /// In en, this message translates to:
  /// **'Continuing Surah {name} from ayah {ayah}'**
  String continuingSurah(String name, int ayah);

  /// No description provided for @verseSemantics.
  ///
  /// In en, this message translates to:
  /// **'Surah {surah}, verse {ayah}'**
  String verseSemantics(String surah, int ayah);

  /// No description provided for @surahSemantics.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}, {name}'**
  String surahSemantics(int number, String name);

  /// No description provided for @basmalahSemantics.
  ///
  /// In en, this message translates to:
  /// **'Bismillah'**
  String get basmalahSemantics;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @resumeReading.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeReading;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get startReading;

  /// No description provided for @continueReadingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start reading and your place will be kept here.'**
  String get continueReadingEmpty;

  /// No description provided for @goToVerse.
  ///
  /// In en, this message translates to:
  /// **'Go to verse'**
  String get goToVerse;

  /// No description provided for @goToVerseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2:255, Yaseen, juz 30'**
  String get goToVerseHint;

  /// No description provided for @goToVerseOrHadith.
  ///
  /// In en, this message translates to:
  /// **'Go to a verse or hadith, or ask'**
  String get goToVerseOrHadith;

  /// No description provided for @goToVerseOrHadithHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2:255, Bukhari 2559, who is Jesus?'**
  String get goToVerseOrHadithHint;

  /// No description provided for @goToAyah.
  ///
  /// In en, this message translates to:
  /// **'Go to ayah'**
  String get goToAyah;

  /// No description provided for @ayahNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Ayah number (1–{max})'**
  String ayahNumberRange(int max);

  /// No description provided for @invalidReference.
  ///
  /// In en, this message translates to:
  /// **'That reference does not exist in the Quran.'**
  String get invalidReference;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @quickAccessAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to Quick access'**
  String get quickAccessAdd;

  /// No description provided for @quickAccessRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from Quick access'**
  String get quickAccessRemove;

  /// No description provided for @quickAccessAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to Quick access'**
  String get quickAccessAdded;

  /// No description provided for @quickAccessRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from Quick access'**
  String get quickAccessRemoved;

  /// No description provided for @ayatAlKursi.
  ///
  /// In en, this message translates to:
  /// **'Ayat al-Kursi'**
  String get ayatAlKursi;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @recentBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Recent bookmarks'**
  String get recentBookmarks;

  /// No description provided for @readBySurah.
  ///
  /// In en, this message translates to:
  /// **'Read by surah'**
  String get readBySurah;

  /// No description provided for @readByJuz.
  ///
  /// In en, this message translates to:
  /// **'Read by juz'**
  String get readByJuz;

  /// No description provided for @previousJuz.
  ///
  /// In en, this message translates to:
  /// **'Previous juz'**
  String get previousJuz;

  /// No description provided for @nextJuz.
  ///
  /// In en, this message translates to:
  /// **'Next juz'**
  String get nextJuz;

  /// No description provided for @previousSurah.
  ///
  /// In en, this message translates to:
  /// **'Previous surah'**
  String get previousSurah;

  /// No description provided for @nextSurah.
  ///
  /// In en, this message translates to:
  /// **'Next surah'**
  String get nextSurah;

  /// No description provided for @progressRead.
  ///
  /// In en, this message translates to:
  /// **'{percent}% read'**
  String progressRead(int percent);

  /// No description provided for @filterSurahs.
  ///
  /// In en, this message translates to:
  /// **'Filter by number or name'**
  String get filterSurahs;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @wordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get wordByWord;

  /// No description provided for @wordMeaningsCredit.
  ///
  /// In en, this message translates to:
  /// **'Urdu word meanings: Quran.com'**
  String get wordMeaningsCredit;

  /// No description provided for @copyArabic.
  ///
  /// In en, this message translates to:
  /// **'Copy Arabic'**
  String get copyArabic;

  /// No description provided for @copyTranslation.
  ///
  /// In en, this message translates to:
  /// **'Copy translation'**
  String get copyTranslation;

  /// No description provided for @copyBoth.
  ///
  /// In en, this message translates to:
  /// **'Copy Arabic and translation'**
  String get copyBoth;

  /// No description provided for @copyWithBasmalah.
  ///
  /// In en, this message translates to:
  /// **'Copy with basmalah'**
  String get copyWithBasmalah;

  /// No description provided for @copyVerseKey.
  ///
  /// In en, this message translates to:
  /// **'Copy verse key'**
  String get copyVerseKey;

  /// No description provided for @openDetail.
  ///
  /// In en, this message translates to:
  /// **'Open verse details'**
  String get openDetail;

  /// No description provided for @readInContext.
  ///
  /// In en, this message translates to:
  /// **'Read in context'**
  String get readInContext;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// No description provided for @bookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'Bookmark saved'**
  String get bookmarkAdded;

  /// No description provided for @bookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get bookmarkRemoved;

  /// No description provided for @verseActions.
  ///
  /// In en, this message translates to:
  /// **'Verse actions'**
  String get verseActions;

  /// No description provided for @searchTry.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get searchTry;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get goTo;

  /// No description provided for @versesSection.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get versesSection;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No verses matched “{query}”.'**
  String noResults(String query);

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String resultsCount(int count);

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @scopeArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get scopeArabic;

  /// No description provided for @scopeTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get scopeTranslation;

  /// No description provided for @scopeBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get scopeBoth;

  /// No description provided for @anySurah.
  ///
  /// In en, this message translates to:
  /// **'Any surah'**
  String get anySurah;

  /// No description provided for @anyJuz.
  ///
  /// In en, this message translates to:
  /// **'Any juz'**
  String get anyJuz;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @bookmarksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet. Tap ⋯ on any verse to bookmark it.'**
  String get bookmarksEmpty;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf order'**
  String get sortMushaf;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get languageUrdu;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @keepScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake while reading'**
  String get keepScreenAwake;

  /// No description provided for @showMarkers.
  ///
  /// In en, this message translates to:
  /// **'Show juz, hizb and page markers'**
  String get showMarkers;

  /// No description provided for @manageTranslations.
  ///
  /// In en, this message translates to:
  /// **'Choose and order translations'**
  String get manageTranslations;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset reading progress'**
  String get resetProgress;

  /// No description provided for @resetProgressConfirm.
  ///
  /// In en, this message translates to:
  /// **'This clears every saved reading position. Bookmarks are kept.'**
  String get resetProgressConfirm;

  /// No description provided for @progressReset.
  ///
  /// In en, this message translates to:
  /// **'Reading progress cleared'**
  String get progressReset;

  /// No description provided for @exportBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Export bookmarks'**
  String get exportBookmarks;

  /// No description provided for @importBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Import bookmarks'**
  String get importBookmarks;

  /// No description provided for @importedBookmarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 bookmark} other{Imported {count} bookmarks}}'**
  String importedBookmarks(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'That file is not a valid bookmarks export.'**
  String get importFailed;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installed;

  /// No description provided for @availableToDownload.
  ///
  /// In en, this message translates to:
  /// **'Available to download'**
  String get availableToDownload;

  /// No description provided for @bundled.
  ///
  /// In en, this message translates to:
  /// **'Bundled'**
  String get bundled;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and try again.'**
  String get downloadFailed;

  /// No description provided for @loadEditionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list of translations. Check your connection.'**
  String get loadEditionsFailed;

  /// No description provided for @translationOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Checked translations are shown in the reader, in this order. Drag to reorder.'**
  String get translationOrderHint;

  /// No description provided for @atLeastOneTranslation.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one translation selected, or use Arabic only mode.'**
  String get atLeastOneTranslation;

  /// No description provided for @aboutSources.
  ///
  /// In en, this message translates to:
  /// **'About & Sources'**
  String get aboutSources;

  /// No description provided for @arabicText.
  ///
  /// In en, this message translates to:
  /// **'Arabic text'**
  String get arabicText;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @fontCredit.
  ///
  /// In en, this message translates to:
  /// **'Quran fonts: KFGQPC Nastaleeq by King Fahd Glorious Quran Printing Complex, free to use and distribute; IndoPak Nastaleeq by QuranWBW (Ayman Siddiqui), based on Al Qalam Quran Majeed, with verse numbers from KFGQPC; Scheherazade New by SIL Global; Amiri Quran by The Amiri Project Authors. Urdu: Noto Nastaliq Urdu by The Noto Project Authors. The rest are under the SIL Open Font License 1.1.'**
  String get fontCredit;

  /// No description provided for @quranFont.
  ///
  /// In en, this message translates to:
  /// **'Quran font'**
  String get quranFont;

  /// No description provided for @viewLicences.
  ///
  /// In en, this message translates to:
  /// **'View licences'**
  String get viewLicences;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @dataVersion.
  ///
  /// In en, this message translates to:
  /// **'Data version'**
  String get dataVersion;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'The Quranic text is shown exactly as supplied by its source, in Uthmani orthography, and is never edited by this app. Translations are the work of the translators named below.'**
  String get aboutBody;

  /// No description provided for @preparingQuran.
  ///
  /// In en, this message translates to:
  /// **'Preparing the Quran for offline reading…'**
  String get preparingQuran;

  /// No description provided for @dbErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The Quran database could not be opened'**
  String get dbErrorTitle;

  /// No description provided for @dbErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your bookmarks are stored separately and are safe. Try again, or restore the Quran database from the app package.'**
  String get dbErrorBody;

  /// No description provided for @restoreDatabase.
  ///
  /// In en, this message translates to:
  /// **'Restore the Quran database'**
  String get restoreDatabase;

  /// No description provided for @recitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get recitation;

  /// No description provided for @recitationSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Reciter, Urdu translation audio, downloads'**
  String get recitationSettingsHint;

  /// No description provided for @playFromHere.
  ///
  /// In en, this message translates to:
  /// **'Play from this verse'**
  String get playFromHere;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopPlayback;

  /// No description provided for @nextVerse.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get nextVerse;

  /// No description provided for @previousVerse.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get previousVerse;

  /// No description provided for @listenTo.
  ///
  /// In en, this message translates to:
  /// **'Listen to'**
  String get listenTo;

  /// No description provided for @modeArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get modeArabic;

  /// No description provided for @modeUrdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get modeUrdu;

  /// No description provided for @modeArabicUrdu.
  ///
  /// In en, this message translates to:
  /// **'Arabic + Urdu'**
  String get modeArabicUrdu;

  /// No description provided for @reciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciter;

  /// No description provided for @urduTranslationAudio.
  ///
  /// In en, this message translates to:
  /// **'Urdu translation audio'**
  String get urduTranslationAudio;

  /// No description provided for @offlineAudio.
  ///
  /// In en, this message translates to:
  /// **'Offline audio'**
  String get offlineAudio;

  /// No description provided for @offlineAudioHint.
  ///
  /// In en, this message translates to:
  /// **'Audio streams over the internet. Download surahs to listen without a connection.'**
  String get offlineAudioHint;

  /// No description provided for @deleteAllDownloads.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloads'**
  String get deleteAllDownloads;

  /// No description provided for @audioPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the recitation. Check your connection, or download this surah.'**
  String get audioPlayFailed;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// No description provided for @recitationCredit.
  ///
  /// In en, this message translates to:
  /// **'Verse-by-verse recitations and Urdu translation audio are streamed from EveryAyah.com.'**
  String get recitationCredit;

  /// No description provided for @audioStorageUsed.
  ///
  /// In en, this message translates to:
  /// **'Using {size}'**
  String audioStorageUsed(String size);

  /// No description provided for @ayahOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Ayah of the Day'**
  String get ayahOfTheDay;

  /// No description provided for @hadithOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Hadith of the Day'**
  String get hadithOfTheDay;

  /// No description provided for @hadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadith;

  /// No description provided for @sahihBukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari'**
  String get sahihBukhari;

  /// No description provided for @sahihMuslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim'**
  String get sahihMuslim;

  /// Hadith grade: authentic.
  ///
  /// In en, this message translates to:
  /// **'Sahih'**
  String get sahihGrade;

  /// No description provided for @verifySource.
  ///
  /// In en, this message translates to:
  /// **'Verify source'**
  String get verifySource;

  /// No description provided for @hideArabic.
  ///
  /// In en, this message translates to:
  /// **'Hide Arabic'**
  String get hideArabic;

  /// No description provided for @openLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link.'**
  String get openLinkFailed;

  /// No description provided for @followUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get followUs;

  /// No description provided for @dailyCardSettings.
  ///
  /// In en, this message translates to:
  /// **'Ayah & Hadith of the Day'**
  String get dailyCardSettings;

  /// No description provided for @dailyCardShow.
  ///
  /// In en, this message translates to:
  /// **'Show on the home screen'**
  String get dailyCardShow;

  /// No description provided for @dailyContentBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get dailyContentBoth;

  /// No description provided for @dailyContentHint.
  ///
  /// In en, this message translates to:
  /// **'Alternates daily between an ayah and a sahih hadith from Bukhari and Muslim.'**
  String get dailyContentHint;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @dailyReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A notification each day with the Ayah or Hadith of the Day'**
  String get dailyReminderHint;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Dar ul Haq. Turn them on in your phone\'s settings.'**
  String get notificationsBlocked;

  /// No description provided for @jumuahMubarak.
  ///
  /// In en, this message translates to:
  /// **'Jumu‘ah Mubarak'**
  String get jumuahMubarak;

  /// No description provided for @fridayKahfHint.
  ///
  /// In en, this message translates to:
  /// **'Reading Surah Al-Kahf on Friday is a Sunnah.'**
  String get fridayKahfHint;

  /// No description provided for @readKahf.
  ///
  /// In en, this message translates to:
  /// **'Read Al-Kahf'**
  String get readKahf;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @kahfProgress.
  ///
  /// In en, this message translates to:
  /// **'Al-Kahf · {verseKey} · continue'**
  String kahfProgress(String verseKey);

  /// No description provided for @yourReading.
  ///
  /// In en, this message translates to:
  /// **'Your reading'**
  String get yourReading;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day streak} other{{count} day streak}}'**
  String streakDays(int count);

  /// No description provided for @noStreak.
  ///
  /// In en, this message translates to:
  /// **'Read today to start a streak'**
  String get noStreak;

  /// No description provided for @minutesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min this week'**
  String minutesThisWeek(int minutes);

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @daysRead.
  ///
  /// In en, this message translates to:
  /// **'Days read'**
  String get daysRead;

  /// No description provided for @khatamsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Khatams completed'**
  String get khatamsCompleted;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @readingStatsHint.
  ///
  /// In en, this message translates to:
  /// **'A day counts once you read for a minute, or tick off a Khatam reading.'**
  String get readingStatsHint;

  /// No description provided for @khatamPlanner.
  ///
  /// In en, this message translates to:
  /// **'Khatam planner'**
  String get khatamPlanner;

  /// No description provided for @khatamPromo.
  ///
  /// In en, this message translates to:
  /// **'Finish the whole Quran in 30 days, or in as many days as you like.'**
  String get khatamPromo;

  /// No description provided for @khatamSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the Quran in'**
  String get khatamSetupTitle;

  /// No description provided for @khatamDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String khatamDays(int count);

  /// No description provided for @khatamPagesPerDay.
  ///
  /// In en, this message translates to:
  /// **'About {pages} pages a day'**
  String khatamPagesPerDay(int pages);

  /// No description provided for @khatamStart.
  ///
  /// In en, this message translates to:
  /// **'Start plan'**
  String get khatamStart;

  /// No description provided for @khatamStartsToday.
  ///
  /// In en, this message translates to:
  /// **'Starts today, ends {date}'**
  String khatamStartsToday(String date);

  /// No description provided for @khatamDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {days}'**
  String khatamDayOf(int day, int days);

  /// No description provided for @khatamOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get khatamOnTrack;

  /// No description provided for @khatamBehind.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day behind} other{{count} days behind}}'**
  String khatamBehind(int count);

  /// No description provided for @khatamAhead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ahead} other{{count} days ahead}}'**
  String khatamAhead(int count);

  /// No description provided for @khatamNextReading.
  ///
  /// In en, this message translates to:
  /// **'Next reading'**
  String get khatamNextReading;

  /// No description provided for @khatamDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String khatamDayLabel(int day);

  /// No description provided for @khatamPages.
  ///
  /// In en, this message translates to:
  /// **'Pages {from}–{to}'**
  String khatamPages(int from, int to);

  /// No description provided for @khatamOnePage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String khatamOnePage(int page);

  /// No description provided for @khatamRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get khatamRead;

  /// No description provided for @khatamMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get khatamMarkRead;

  /// No description provided for @khatamReadCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} readings done'**
  String khatamReadCount(int done, int total);

  /// No description provided for @khatamFinishBy.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String khatamFinishBy(String date);

  /// No description provided for @khatamComplete.
  ///
  /// In en, this message translates to:
  /// **'Khatam complete'**
  String get khatamComplete;

  /// No description provided for @khatamCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'MashaAllah! You have read the whole Quran. May Allah accept it from you.'**
  String get khatamCompleteBody;

  /// No description provided for @khatamNewPlan.
  ///
  /// In en, this message translates to:
  /// **'Start a new plan'**
  String get khatamNewPlan;

  /// No description provided for @khatamEnd.
  ///
  /// In en, this message translates to:
  /// **'End plan'**
  String get khatamEnd;

  /// No description provided for @khatamEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this plan? Its progress will be cleared.'**
  String get khatamEndConfirm;

  /// No description provided for @khatamAllReadings.
  ///
  /// In en, this message translates to:
  /// **'All readings'**
  String get khatamAllReadings;

  /// No description provided for @hadithArabicSetting.
  ///
  /// In en, this message translates to:
  /// **'Arabic text of the hadith'**
  String get hadithArabicSetting;

  /// No description provided for @hijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get hijriAdjustment;

  /// No description provided for @hijriAdjustmentNone.
  ///
  /// In en, this message translates to:
  /// **'No adjustment'**
  String get hijriAdjustmentNone;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @hijriMonth.
  ///
  /// In en, this message translates to:
  /// **'{month, select, 1{Muharram} 2{Safar} 3{Rabi al-Awwal} 4{Rabi al-Thani} 5{Jumada al-Ula} 6{Jumada al-Akhirah} 7{Rajab} 8{Sha\'ban} 9{Ramadan} 10{Shawwal} 11{Dhu al-Qa\'dah} 12{Dhu al-Hijjah} other{}}'**
  String hijriMonth(String month);

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDate(String day, String month, String year);

  /// No description provided for @hadithCredit.
  ///
  /// In en, this message translates to:
  /// **'Hadith text and English translations from sunnah.com. Urdu translations from HadeethEnc.com where it has the same wording, used unmodified; otherwise from the standard Urdu translations of Sahih al-Bukhari by Maulana Muhammad Dawood Raz and of Sahih Muslim by Sultan Mahmood Jalalpuri, beginning at the Companion. Only Sahih al-Bukhari and Sahih Muslim are quoted, and each hadith links to its sunnah.com page with its full chain of narrators.'**
  String get hadithCredit;

  /// No description provided for @backToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get backToStart;

  /// No description provided for @mushafView.
  ///
  /// In en, this message translates to:
  /// **'Mushaf view'**
  String get mushafView;

  /// No description provided for @translationView.
  ///
  /// In en, this message translates to:
  /// **'Translation view'**
  String get translationView;

  /// No description provided for @mushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get mushaf;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @pageNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Page number (1–{max})'**
  String pageNumberRange(int max);

  /// No description provided for @addToCollection.
  ///
  /// In en, this message translates to:
  /// **'Add to collection'**
  String get addToCollection;

  /// No description provided for @changeCollection.
  ///
  /// In en, this message translates to:
  /// **'Change collection'**
  String get changeCollection;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @newCollection.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get newCollection;

  /// No description provided for @newCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Memorise'**
  String get newCollectionHint;

  /// No description provided for @noCollection.
  ///
  /// In en, this message translates to:
  /// **'No collection'**
  String get noCollection;

  /// No description provided for @searchBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Search bookmarks and notes'**
  String get searchBookmarks;

  /// No description provided for @bookmarksNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks or notes match your search.'**
  String get bookmarksNoMatch;

  /// No description provided for @browseSurahs.
  ///
  /// In en, this message translates to:
  /// **'Browse surahs'**
  String get browseSurahs;

  /// No description provided for @audioStalled.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this verse. Check your connection.'**
  String get audioStalled;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @downloadQueued.
  ///
  /// In en, this message translates to:
  /// **'Added to downloads'**
  String get downloadQueued;

  /// No description provided for @downloadWholeQuran.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Quran'**
  String get downloadWholeQuran;

  /// No description provided for @downloadWholeQuranConfirm.
  ///
  /// In en, this message translates to:
  /// **'This saves every surah for offline listening: about {size} with the current recitation settings. Downloads continue while you use the app.'**
  String downloadWholeQuranConfirm(String size);

  /// No description provided for @downloadWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download over Wi-Fi only'**
  String get downloadWifiOnly;

  /// No description provided for @downloadsPaused.
  ///
  /// In en, this message translates to:
  /// **'Downloads paused. Check your connection.'**
  String get downloadsPaused;

  /// No description provided for @waitingForWifi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi to download'**
  String get waitingForWifi;

  /// No description provided for @downloadsInProgress.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 item} other{Downloading {count} items}}'**
  String downloadsInProgress(int count);

  /// No description provided for @aboutSize.
  ///
  /// In en, this message translates to:
  /// **'About {size}'**
  String aboutSize(String size);

  /// No description provided for @fromAyah.
  ///
  /// In en, this message translates to:
  /// **'From ayah'**
  String get fromAyah;

  /// No description provided for @toAyah.
  ///
  /// In en, this message translates to:
  /// **'To ayah'**
  String get toAyah;

  /// No description provided for @goToRecitedVerse.
  ///
  /// In en, this message translates to:
  /// **'Open this verse in the reader'**
  String get goToRecitedVerse;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{yesterday} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @onDate.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String onDate(DateTime date);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @loopSelection.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get loopSelection;

  /// No description provided for @loopSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Start the selection again when it ends'**
  String get loopSelectionHint;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @playRange.
  ///
  /// In en, this message translates to:
  /// **'Play a range'**
  String get playRange;

  /// No description provided for @playRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the first and last ayah'**
  String get playRangeHint;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playbackSpeed;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @repeatEachVerse.
  ///
  /// In en, this message translates to:
  /// **'Repeat each verse'**
  String get repeatEachVerse;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get repeatOff;

  /// No description provided for @repeatTimes.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String repeatTimes(int count);

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Opens an email with the app version'**
  String get reportProblemHint;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get resetToDefault;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @sleepEndOfSurah.
  ///
  /// In en, this message translates to:
  /// **'End of surah'**
  String get sleepEndOfSurah;

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Pauses in {count} min'**
  String sleepTimeLeft(int count);

  /// No description provided for @sourceDetails.
  ///
  /// In en, this message translates to:
  /// **'Source details'**
  String get sourceDetails;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @urduFont.
  ///
  /// In en, this message translates to:
  /// **'Urdu font'**
  String get urduFont;

  /// No description provided for @urduFontNastaliq.
  ///
  /// In en, this message translates to:
  /// **'Nastaliq'**
  String get urduFontNastaliq;

  /// No description provided for @urduFontNaskh.
  ///
  /// In en, this message translates to:
  /// **'Naskh'**
  String get urduFontNaskh;

  /// No description provided for @smartSearch.
  ///
  /// In en, this message translates to:
  /// **'Smart search'**
  String get smartSearch;

  /// No description provided for @smartSearchIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask in your own words, like “who is Jesus?”, and find the verses and hadith that speak to it.'**
  String get smartSearchIntro;

  /// No description provided for @smartSearchOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline after a one-time download of {size}.'**
  String smartSearchOffline(String size);

  /// No description provided for @smartSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question…'**
  String get smartSearchHint;

  /// No description provided for @smartSearchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get smartSearchSearching;

  /// No description provided for @smartSearchDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Found by meaning, not exact words. Read each in its context.'**
  String get smartSearchDisclaimer;

  /// No description provided for @smartSearchHadithMissing.
  ///
  /// In en, this message translates to:
  /// **'Download {names} in the Hadith tab to include them.'**
  String smartSearchHadithMissing(String names);

  /// No description provided for @smartSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Smart search is not available to download right now. Please try again later.'**
  String get smartSearchUnavailable;

  /// No description provided for @smartSearchAsk.
  ///
  /// In en, this message translates to:
  /// **'Find verses and hadith about “{query}” by meaning'**
  String smartSearchAsk(String query);

  /// No description provided for @smartSearchAutoDownload.
  ///
  /// In en, this message translates to:
  /// **'Download smart search automatically'**
  String get smartSearchAutoDownload;

  /// No description provided for @smartSearchAutoDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'On Wi-Fi only, about 52 MB, so asking questions works offline.'**
  String get smartSearchAutoDownloadHint;

  /// No description provided for @searchShowingResultsFor.
  ///
  /// In en, this message translates to:
  /// **'Showing results for'**
  String get searchShowingResultsFor;

  /// No description provided for @downloadNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on this phone. Free some space and try again.'**
  String get downloadNoSpace;

  /// No description provided for @fajrAlarm.
  ///
  /// In en, this message translates to:
  /// **'Fajr alarm'**
  String get fajrAlarm;

  /// No description provided for @fajrAlarmHint.
  ///
  /// In en, this message translates to:
  /// **'Wake up for Fajr, with the adhan or a ringtone'**
  String get fajrAlarmHint;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @namesOfAllah.
  ///
  /// In en, this message translates to:
  /// **'99 Names of Allah'**
  String get namesOfAllah;

  /// No description provided for @namesShort.
  ///
  /// In en, this message translates to:
  /// **'99 Names'**
  String get namesShort;

  /// No description provided for @namesSource.
  ///
  /// In en, this message translates to:
  /// **'As listed in Jami at-Tirmidhi 3507'**
  String get namesSource;

  /// No description provided for @namesCredit.
  ///
  /// In en, this message translates to:
  /// **'List and meanings: the asmaulhusna project (MIT licence), with some meanings corrected against other published lists. Order as in Jami at-Tirmidhi 3507.'**
  String get namesCredit;

  /// No description provided for @fajrToday.
  ///
  /// In en, this message translates to:
  /// **'Fajr today'**
  String get fajrToday;

  /// No description provided for @fajrTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Fajr tomorrow'**
  String get fajrTomorrow;

  /// No description provided for @fajrNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location to work out Fajr where you are. Your location stays on this phone.'**
  String get fajrNeedsLocation;

  /// No description provided for @fajrLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to work out Fajr.'**
  String get fajrLocationOff;

  /// No description provided for @fajrLocationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not find your location. Try again.'**
  String get fajrLocationFailed;

  /// No description provided for @alarmAtFajr.
  ///
  /// In en, this message translates to:
  /// **'At Fajr'**
  String get alarmAtFajr;

  /// No description provided for @alarmAtFajrHint.
  ///
  /// In en, this message translates to:
  /// **'Follows Fajr as it changes through the year'**
  String get alarmAtFajrHint;

  /// No description provided for @alarmSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get alarmSetTime;

  /// No description provided for @alarmOff.
  ///
  /// In en, this message translates to:
  /// **'Alarm is off'**
  String get alarmOff;

  /// No description provided for @alarmTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on alarm'**
  String get alarmTurnOn;

  /// No description provided for @alarmRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get alarmRepeat;

  /// No description provided for @alarmEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get alarmEveryDay;

  /// No description provided for @alarmOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get alarmOnce;

  /// No description provided for @alarmTask.
  ///
  /// In en, this message translates to:
  /// **'How to turn off'**
  String get alarmTask;

  /// No description provided for @alarmTaskPhrase.
  ///
  /// In en, this message translates to:
  /// **'Phrase'**
  String get alarmTaskPhrase;

  /// No description provided for @alarmTaskPhraseHint.
  ///
  /// In en, this message translates to:
  /// **'Type 3 short phrases without mistakes'**
  String get alarmTaskPhraseHint;

  /// No description provided for @alarmTaskShake.
  ///
  /// In en, this message translates to:
  /// **'Shake'**
  String get alarmTaskShake;

  /// No description provided for @alarmTaskShakeHint.
  ///
  /// In en, this message translates to:
  /// **'Shake the phone 20 times'**
  String get alarmTaskShakeHint;

  /// No description provided for @alarmTaskAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get alarmTaskAyah;

  /// No description provided for @alarmTaskAyahHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the words of 3 short ayahs in order'**
  String get alarmTaskAyahHint;

  /// No description provided for @alarmTaskTry.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get alarmTaskTry;

  /// No description provided for @alarmSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get alarmSound;

  /// No description provided for @alarmSoundHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a sound to hear it, at your phone\'s alarm volume.'**
  String get alarmSoundHint;

  /// No description provided for @soundAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get soundAdhan;

  /// No description provided for @soundChimes.
  ///
  /// In en, this message translates to:
  /// **'Morning chimes'**
  String get soundChimes;

  /// No description provided for @soundSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get soundSunrise;

  /// No description provided for @soundMarimba.
  ///
  /// In en, this message translates to:
  /// **'Marimba'**
  String get soundMarimba;

  /// No description provided for @soundBell.
  ///
  /// In en, this message translates to:
  /// **'Alarm bell'**
  String get soundBell;

  /// No description provided for @soundBeep.
  ///
  /// In en, this message translates to:
  /// **'Digital beep'**
  String get soundBeep;

  /// No description provided for @soundPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s alarm sound'**
  String get soundPhone;

  /// No description provided for @alarmSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get alarmSnooze;

  /// No description provided for @alarmSnoozeFor.
  ///
  /// In en, this message translates to:
  /// **'Snooze for'**
  String get alarmSnoozeFor;

  /// No description provided for @alarmSnoozeButton.
  ///
  /// In en, this message translates to:
  /// **'Snooze {minutes} min'**
  String alarmSnoozeButton(int minutes);

  /// No description provided for @alarmSnoozedUntil.
  ///
  /// In en, this message translates to:
  /// **'Snoozed until'**
  String get alarmSnoozedUntil;

  /// No description provided for @alarmTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get alarmTurnOff;

  /// No description provided for @alarmNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn it off'**
  String get alarmNotificationBody;

  /// No description provided for @alarmRingsIn.
  ///
  /// In en, this message translates to:
  /// **'Rings in {hours} h {minutes} min'**
  String alarmRingsIn(int hours, int minutes);

  /// No description provided for @alarmPhraseOf.
  ///
  /// In en, this message translates to:
  /// **'Phrase {n} of {total}'**
  String alarmPhraseOf(int n, int total);

  /// No description provided for @alarmPhraseTypeHere.
  ///
  /// In en, this message translates to:
  /// **'Type it here'**
  String get alarmPhraseTypeHere;

  /// No description provided for @alarmPhraseOnTrack.
  ///
  /// In en, this message translates to:
  /// **'No mistakes so far'**
  String get alarmPhraseOnTrack;

  /// No description provided for @alarmPhraseMistake.
  ///
  /// In en, this message translates to:
  /// **'There is a mistake. Check the last letters.'**
  String get alarmPhraseMistake;

  /// No description provided for @alarmPhrase1.
  ///
  /// In en, this message translates to:
  /// **'Prayer is better than sleep'**
  String get alarmPhrase1;

  /// No description provided for @alarmPhrase2.
  ///
  /// In en, this message translates to:
  /// **'Praise be to Allah who gave us life'**
  String get alarmPhrase2;

  /// No description provided for @alarmPhrase3.
  ///
  /// In en, this message translates to:
  /// **'My Lord, increase me in knowledge'**
  String get alarmPhrase3;

  /// No description provided for @alarmShakePrompt.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get alarmShakePrompt;

  /// No description provided for @alarmAyahOf.
  ///
  /// In en, this message translates to:
  /// **'Ayah {n} of {total}'**
  String alarmAyahOf(int n, int total);

  /// No description provided for @alarmAyahPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap the words in order, from the right'**
  String get alarmAyahPrompt;

  /// No description provided for @alarmAyahWrong.
  ///
  /// In en, this message translates to:
  /// **'Another word comes next'**
  String get alarmAyahWrong;

  /// No description provided for @alarmNeedExact.
  ///
  /// In en, this message translates to:
  /// **'Allow alarms, so it rings on time.'**
  String get alarmNeedExact;

  /// No description provided for @alarmNeedNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications, so the alarm can show.'**
  String get alarmNeedNotifications;

  /// No description provided for @alarmNeedFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Allow full-screen notifications, so it opens over the lock screen.'**
  String get alarmNeedFullScreen;

  /// No description provided for @alarmNeedVolume.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s alarm volume is off. Turn it up.'**
  String get alarmNeedVolume;

  /// No description provided for @alarmNeedLockScreen.
  ///
  /// In en, this message translates to:
  /// **'On this phone, also turn on “Show on Lock screen” and “Autostart” for the app.'**
  String get alarmNeedLockScreen;

  /// No description provided for @alarmAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get alarmAllow;

  /// No description provided for @alarmDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get alarmDone;

  /// No description provided for @alarmNotSet.
  ///
  /// In en, this message translates to:
  /// **'The alarm could not be set. Try again.'**
  String get alarmNotSet;

  /// No description provided for @alarmSoundCredit.
  ///
  /// In en, this message translates to:
  /// **'The adhan is from assabile.com. The ringtones were made for this app.'**
  String get alarmSoundCredit;

  /// No description provided for @duas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duas;

  /// No description provided for @duasSource.
  ///
  /// In en, this message translates to:
  /// **'From the Quran and authentic hadith'**
  String get duasSource;

  /// No description provided for @duasCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dua} other{{count} duas}}'**
  String duasCount(int count);

  /// No description provided for @duaTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once} other{{count} times}}'**
  String duaTimes(int count);

  /// No description provided for @duaCounterRestart.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get duaCounterRestart;

  /// No description provided for @duaQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get duaQuran;

  /// No description provided for @duaAbuDawud.
  ///
  /// In en, this message translates to:
  /// **'Sunan Abi Dawud'**
  String get duaAbuDawud;

  /// No description provided for @duaTirmidhi.
  ///
  /// In en, this message translates to:
  /// **'Jami at-Tirmidhi'**
  String get duaTirmidhi;

  /// No description provided for @duaIbnMajah.
  ///
  /// In en, this message translates to:
  /// **'Sunan Ibn Majah'**
  String get duaIbnMajah;

  /// No description provided for @duaNasaiKubra.
  ///
  /// In en, this message translates to:
  /// **'An-Nasa\'i, as-Sunan al-Kubra'**
  String get duaNasaiKubra;

  /// No description provided for @duaIbnHibban.
  ///
  /// In en, this message translates to:
  /// **'Sahih Ibn Hibban'**
  String get duaIbnHibban;

  /// No description provided for @duasCredit.
  ///
  /// In en, this message translates to:
  /// **'Arabic text from the Quran and from the hadith cited under each dua, with their gradings, from sunnah.com. Only hadith graded Sahih are included. Urdu mostly from the published translations via hadith-api, the rest and the English written plainly for this app. Verses: Sahih International and Maududi.'**
  String get duasCredit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
