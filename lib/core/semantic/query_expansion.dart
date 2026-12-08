import '../text/normalize.dart';
import '../text/roman_urdu.dart';

/// Adds what a question's words are called in the texts it is searched
/// against, so the encoder can see the match:
///
///  * names as readers say them ("Jalut", "Dawood", "جالوت") gain the name
///    Saheeh International uses ("Goliath", "David");
///  * Roman Urdu words ("sabr", "namaz") gain their Urdu (and Arabic) form,
///    from the app's Roman Urdu list.
///
/// "who killed jalut" becomes "who killed jalut (Goliath)".
String expandQuery(String query) {
  final additions = <String>{
    ...namesIn(query),
    for (final word in _words(query)) ?_romanUrdu[word],
  }..removeWhere((a) => query.toLowerCase().contains(a.toLowerCase()));
  return additions.isEmpty ? query : '$query (${additions.join(', ')})';
}

/// [query] without question and linking words ("who is", "من هو",
/// "کون ہے", "kya hai"), for word search, which needs every word to match.
String contentWords(String query) => query
    .split(_nonWord)
    .where((w) => w.isNotEmpty && !_questionWords.contains(w.toLowerCase()))
    .join(' ');

const _questionWords = {
  // English
  'who', 'whom', 'whose', 'what', 'which', 'when', 'where', 'why', 'how',
  'is', 'are', 'was', 'were', 'be', 'been', 'do', 'does', 'did', 'the', 'a',
  'an', 'of', 'in', 'on', 'about', 'to', 'for', 'with', 'by', 'and', 'or',
  'there', 'any', 'mention', 'mentioned', 'say', 'says', 'said', 'tell',
  'me', 'quran', 'hadith', 'islam', 'please',
  // Roman Urdu
  'kaun', 'kon', 'koun', 'kya', 'kia', 'kis', 'kisne', 'kab', 'kahan',
  'kyun', 'kyon', 'kaise', 'hai', 'hain', 'tha', 'thi', 'thay', 'ka',
  'ki', 'ke', 'ko', 'ne', 'se', 'mein', 'main', 'men', 'par', 'aur',
  'bare', 'baare', 'bataen', 'batao',
  // Urdu
  'کون', 'کیا', 'کس', 'کسے', 'کب', 'کہاں', 'کیوں', 'کیسے', 'ہے', 'ہیں',
  'تھا', 'تھی', 'تھے', 'کا', 'کی', 'کے', 'کو', 'نے', 'سے', 'میں', 'پر',
  'اور', 'بارے',
  // Arabic
  'من', 'ما', 'ماذا', 'متى', 'أين', 'اين', 'لماذا', 'كيف', 'هو', 'هي',
  'هل', 'عن', 'في', 'على', 'إلى', 'الى', 'و',
};

/// The people and places [query] names, as the English translation writes
/// them ("who killed jalut" → Goliath), in the order named.
List<String> namesIn(String query) => {
  for (final word in _words(query))
    ?_names[hasArabicScript(word) ? normalizeForSearch(word) : word],
}.toList();

Iterable<String> _words(String query) =>
    query.toLowerCase().split(_nonWord).where((w) => w.isNotEmpty);

final _nonWord = RegExp(r"[^\p{L}\p{M}'’-]+", unicode: true);

/// Each Roman Urdu spelling's first (whole-word) Urdu form.
final Map<String, String> _romanUrdu = {
  for (final (romans, forms) in romanUrduConcepts)
    for (final roman in romans) roman: forms.first,
};

/// Names in the Quran and hadith, as readers write them (Roman, Urdu,
/// Arabic), and as the English translation writes them.
const List<(List<String>, String)> _nameAliases = [
  (['jalut', 'jaloot', 'jaalut', 'جالوت'], 'Goliath'),
  (['talut', 'taloot', 'taalut', 'طالوت'], 'Saul'),
  (['dawood', 'dawud', 'dawod', 'daud', 'dawoud', 'داؤد', 'داود'], 'David'),
  (
    ['suleman', 'sulaiman', 'sulayman', 'sulaman', 'سلیمان', 'سليمان'],
    'Solomon',
  ),
  (['musa', 'moosa', 'mosa', 'موسیٰ', 'موسی', 'موسى'], 'Moses'),
  (['isa', 'eesa', 'essa', 'عیسیٰ', 'عیسی', 'عيسى'], 'Jesus'),
  (['maryam', 'mariam', 'mariyam', 'مریم', 'مريم'], 'Mary'),
  (['ibrahim', 'ibraheem', 'ebrahim', 'ابراہیم', 'ابراهيم'], 'Abraham'),
  (['ismail', 'ismaeel', 'ismael', 'اسماعیل', 'إسماعيل', 'اسماعيل'], 'Ishmael'),
  (['ishaq', 'is-haq', 'اسحاق', 'إسحاق'], 'Isaac'),
  (['yaqub', 'yaqoob', 'yakub', 'یعقوب', 'يعقوب'], 'Jacob'),
  (['yusuf', 'yousuf', 'yousaf', 'yusaf', 'یوسف', 'يوسف'], 'Joseph'),
  (['nuh', 'nooh', 'noah', 'نوح'], 'Noah'),
  (['lut', 'loot', 'لوط'], 'Lot'),
  (['haroon', 'harun', 'haroun', 'ہارون', 'هارون'], 'Aaron'),
  (['yunus', 'younus', 'yunis', 'یونس', 'يونس'], 'Jonah'),
  (['ayyub', 'ayub', 'ayoob', 'ایوب', 'أيوب', 'ايوب'], 'Job'),
  (['zakariya', 'zakaria', 'zakariyya', 'زکریا', 'زكريا'], 'Zechariah'),
  (['yahya', 'yahiya', 'یحییٰ', 'یحیی', 'يحيى'], 'John'),
  (['ilyas', 'ilias', 'الیاس', 'إلياس', 'الياس'], 'Elijah'),
  (['alyasa', 'al-yasa', 'الیسع', 'اليسع'], 'Elisha'),
  (['adam', 'aadam', 'آدم'], 'Adam'),
  (['hawwa', 'hawa', 'حوا', 'حواء'], 'Eve'),
  (['firaun', 'firon', 'firoun', 'firawn', 'pharaoh', 'فرعون'], 'Pharaoh'),
  (['qarun', 'qaroon', 'قارون'], 'Korah'),
  (['haman', 'hamaan', 'ہامان', 'هامان'], 'Haman'),
  (
    [
      'iblis',
      'iblees',
      'shaitan',
      'shaitaan',
      'shaytan',
      'ابلیس',
      'إبليس',
      'شیطان',
      'شيطان',
    ],
    'Satan',
  ),
  (
    ['jibreel', 'jibrail', 'jibril', 'jibraeel', 'جبریل', 'جبرائیل', 'جبريل'],
    'Gabriel',
  ),
  (['mikail', 'mikaeel', 'میکائیل', 'ميكائيل'], 'Michael'),
  (
    ['zulqarnain', 'zulqarnayn', 'dhulqarnayn', 'ذوالقرنین', 'ذو القرنين'],
    'Dhul-Qarnayn',
  ),
  (['yajuj', 'yajooj', 'یاجوج', 'يأجوج'], 'Gog'),
  (['majuj', 'majooj', 'ماجوج', 'مأجوج'], 'Magog'),
  (['makkah', 'makka', 'mecca', 'makkah', 'مکہ', 'مكة'], 'Makkah'),
  (['madinah', 'madina', 'medina', 'مدینہ', 'المدينة'], 'Madinah'),
  (['kaaba', 'kaba', "ka'bah", 'کعبہ', 'الكعبة'], "Ka'bah"),
  (['israil', 'israel', 'isra’il', 'اسرائیل', 'إسرائيل'], 'Israel'),
  (['madyan', 'midian', 'مدین', 'مدين'], 'Midian'),
  (['thamud', 'samood', 'ثمود'], 'Thamud'),
  (['kahf', 'kahaf', 'کہف', 'الكهف'], 'cave'),
  // "Abu Lahab" is two words; "lahab" alone names him.
  (['lahab', 'abulahab', 'لهب', 'لہب', 'ابولہب', 'ابولهب'], 'Abu Lahab'),
  (['muhammad', 'mohammad', 'mohammed', 'muhammed', 'محمد'], 'Muhammad'),
  (['ahmad', 'ahmed', 'احمد', 'أحمد'], 'Ahmad'),
  (['zaid', 'zayd', 'زید', 'زيد'], 'Zayd'),
  (['luqman', 'lukman', 'لقمان'], 'Luqman'),
  (['uzair', 'uzayr', 'عزیر', 'عزير'], 'Ezra'),
  (['imran', 'imraan', 'عمران'], "'Imran"),
  (['hud', 'hood', 'ہود', 'هود'], 'Hud'),
  (['salih', 'saleh', 'صالح'], 'Salih'),
  (['shuaib', 'shoaib', 'shuayb', 'شعیب', 'شعيب'], "Shu'ayb"),
  (['idris', 'idrees', 'ادریس', 'إدريس'], 'Idrees'),
  (['dhulkifl', 'zulkifl', 'ذوالکفل', 'ذا الكفل'], 'Dhul-Kifl'),
  (['aad', 'عاد'], "'Aad"),
  (['saba', 'sheba', 'bilqis', 'bilquis', 'سبا', 'سبأ', 'بلقیس'], 'Sheba'),
  (['quraish', 'quraysh', 'qureish', 'قریش', 'قريش'], 'Quraysh'),
  (['badr', 'بدر'], 'Badr'),
  (['hunain', 'hunayn', 'حنین', 'حنين'], 'Hunayn'),
  (['sinai', 'tur', 'toor', 'طور'], 'Sinai'),
  (['yathrib', 'یثرب', 'يثرب'], 'Yathrib'),
  (['abubakr', 'abubakar', 'ابوبکر', 'ابوبكر'], 'Abu Bakr'),
  (['umar', 'omar', 'عمر'], "'Umar"),
  (['uthman', 'usman', 'osman', 'عثمان'], "'Uthman"),
  (['ali', 'علی', 'علي'], "'Ali"),
  (['aisha', 'ayesha', 'aishah', 'عائشہ', 'عائشة'], "'Aishah"),
  (['khadija', 'khadijah', 'خدیجہ', 'خديجة'], 'Khadijah'),
  (['fatima', 'fatimah', 'فاطمہ', 'فاطمة'], 'Fatimah'),
];

final Map<String, String> _names = {
  for (final (aliases, english) in _nameAliases)
    for (final alias in aliases)
      hasArabicScript(alias) ? normalizeForSearch(alias) : alias: english,
};
