// Roman Urdu search: the words readers type in Latin letters ("sabr",
// "rehmat", "jannat") mapped to how the Urdu translations, and the Arabic,
// spell them. A curated list, not a transliterator: Roman Urdu spelling is
// too loose to turn into Urdu script reliably, and a wrong guess finds
// nothing, or the wrong verses.
//
// Each concept lists its Roman spellings and its Urdu (and, where they
// differ, Arabic) forms. Forms are matched anywhere in a word after
// normalizeForSearch, as all Arabic-script search terms are, so a stem such
// as بخش also finds بخشش and بخشنے.

import 'normalize.dart';

/// Every concept: (Roman spellings, Urdu and Arabic forms).
const List<(List<String>, List<String>)> romanUrduConcepts = [
  // God, revelation and faith
  (['allah', 'allaah', 'khuda'], ['اللہ', 'الله', 'خدا']),
  (['rab', 'rabb', 'parwardigar', 'parvardigar'], ['رب', 'پروردگار']),
  (['quran', 'qur', 'kalam'], ['قرآن', 'کلام']),
  (
    ['ayat', 'ayaat', 'ayah', 'aayat', 'nishani', 'nishaniyan'],
    ['آیت', 'آیات', 'نشانی', 'نشانیاں'],
  ),
  (['kitab', 'kitaab'], ['کتاب']),
  (
    ['nabi', 'nabee', 'paighambar', 'payghambar', 'paigambar'],
    ['نبی', 'پیغمبر'],
  ),
  (['rasool', 'rasul', 'rasoul'], ['رسول']),
  (['wahi', 'wahee', 'wahy'], ['وحی']),
  (
    ['farishta', 'farishte', 'farishtay', 'malaika', 'malaikah'],
    ['فرشت', 'ملائک'],
  ),
  (['iman', 'imaan', 'eman', 'emaan'], ['ایمان']),
  (['momin', 'mumin', 'momineen', 'mominon'], ['مومن', 'مؤمن']),
  (['muslim', 'musalman', 'musalmaan'], ['مسلم', 'مسلمان']),
  (['islam'], ['اسلام']),
  (['deen', 'din'], ['دین']),
  (['kufr', 'kufar'], ['کفر']),
  (['kafir', 'kaafir', 'kafiron', 'kuffar'], ['کافر']),
  (['shirk'], ['شرک']),
  (['mushrik', 'mushrikeen', 'mushrikon'], ['مشرک']),
  (['munafiq', 'munafiqeen', 'munafiqon', 'nifaq'], ['منافق', 'نفاق']),
  (
    ['taqwa', 'muttaqi', 'muttaqeen', 'parhezgar', 'parhaizgar'],
    ['تقوی', 'متق', 'پرہیزگار'],
  ),
  (['ibadat', 'ibaadat', 'ebadat'], ['عبادت']),
  (['tauheed', 'tawheed', 'tauhid', 'tawhid'], ['توحید', 'یکتا']),
  (['ghaib', 'ghayb'], ['غیب']),
  (
    ['hidayat', 'hidaayat', 'hidayah', 'hidaya', 'rahnumai'],
    ['ہدایت', 'رہنما'],
  ),
  (['gumrah', 'gumrahi', 'gumraah', 'zalalat'], ['گمراہ']),

  // Worship and practice
  (
    ['namaz', 'namaaz', 'salah', 'salat', 'salaat'],
    ['نماز', 'صلوۃ', 'صلوة', 'صلاة'],
  ),
  (
    ['roza', 'rozah', 'rozay', 'roze', 'saum', 'siyam', 'siyaam'],
    ['روزہ', 'روزے', 'صیام', 'صوم'],
  ),
  (['zakat', 'zakaat', 'zakah'], ['زکوة', 'زکوۃ', 'زكاة', 'زکات']),
  (['hajj', 'haj', 'hajji'], ['حج']),
  (['umrah', 'umra'], ['عمرہ', 'عمرة']),
  (
    ['sadqa', 'sadqah', 'sadaqah', 'sadaqa', 'sadqat', 'khairat', 'khairaat'],
    ['صدق', 'خیرات'],
  ),
  (['dua', 'duaa', 'doa'], ['دعا']),
  (['zikr', 'zikar', 'dhikr'], ['ذکر', 'یاد']),
  (['tasbeeh', 'tasbih', 'tasbee'], ['تسبیح']),
  (['sajda', 'sajdah', 'sajde', 'sajday'], ['سجد']),
  (['ruku', 'rukoo'], ['رکوع']),
  (['wuzu', 'wudu', 'wazu'], ['وضو', 'منہ دھو']),
  (['qibla', 'qiblah'], ['قبلہ', 'قبلة']),
  (['masjid', 'masjidain', 'masajid'], ['مسجد', 'مساجد']),
  (['kaaba', 'kaba', 'kabah'], ['کعبہ', 'کعبة', 'كعبة']),
  (['jihad', 'jehad'], ['جہاد', 'جهاد']),
  (['tauba', 'taubah', 'tawba', 'tawbah', 'toba', 'tobah'], ['توبہ', 'توبة']),
  (['istighfar', 'astaghfar'], ['استغفار', 'مغفرت']),
  (['shukr', 'shukar', 'shukur', 'shukriya'], ['شکر', 'شاکر']),
  (['sabr', 'sabar', 'saber', 'sabir', 'saabir'], ['صبر', 'صابر']),
  (['tawakkul', 'tawakul', 'bharosa'], ['توکل', 'بھروس']),
  (['nikah', 'nikaah', 'shadi'], ['نکاح', 'بیاہ']),
  (['talaq', 'talaaq'], ['طلاق']),
  (['halal', 'halaal'], ['حلال']),
  (['haram', 'haraam'], ['حرام']),
  (['riba', 'sood', 'sud'], ['سود', 'ربا']),
  (['sharab', 'sharaab', 'khamr'], ['شراب']),
  (['juwa', 'jua', 'maisir'], ['جوا', 'جوئے']),
  (['ramzan', 'ramazan', 'ramadan', 'ramadhan'], ['رمضان']),
  (['jumma', 'jummah', 'juma', 'jumah'], ['جمعہ', 'جمعة']),

  // The hereafter
  (
    ['jannat', 'jannah', 'janat', 'jannaat', 'behisht', 'bahisht'],
    ['جنت', 'بہشت', 'باغ'],
  ),
  (
    ['jahannam', 'jahanam', 'jahannum', 'jahanum', 'dozakh'],
    ['جہنم', 'جهنم', 'دوزخ'],
  ),
  (['aag'], ['آگ']),
  (
    ['qiyamat', 'qayamat', 'qiyamah', 'qayamah', 'qiyaamat'],
    ['قیامت', 'قيامة'],
  ),
  (['akhirat', 'aakhirat', 'akhirah', 'aakhirah'], ['آخرت', 'آخرة']),
  (['hisab', 'hisaab'], ['حساب']),
  (['azab', 'azaab', 'adhab'], ['عذاب']),
  (['sawab', 'sawaab', 'ajr'], ['ثواب', 'اجر']),
  (['maut', 'mout', 'mot', 'marna'], ['موت']),
  (['zindagi', 'zindgi', 'hayat'], ['زندگی', 'حیات']),
  (['dunya', 'duniya', 'dunia'], ['دنیا']),
  (['qabr', 'qabar', 'qabron'], ['قبر']),
  (['roh', 'rooh', 'ruh'], ['روح']),
  (
    ['shaitan', 'shaitaan', 'shaytan', 'shaytaan', 'shetan'],
    ['شیطان', 'شيطان'],
  ),
  (['iblees', 'iblis'], ['ابلیس', 'ابليس']),
  (['jinn', 'jinnat', 'jinnaat'], ['جنات', 'جنوں', 'الجن']),

  // Mercy, sin and conduct
  (
    ['rehmat', 'rahmat', 'rehmet', 'rahmah', 'rahma'],
    ['رحمت', 'رحمة', 'مہربان'],
  ),
  (
    [
      'reham',
      'rahm',
      'raham',
      'rahim',
      'raheem',
      'rehman',
      'rahman',
      'rahmaan',
    ],
    ['رحم', 'رحمن'],
  ),
  (
    ['maghfirat', 'magfirat', 'maafi', 'maafee', 'bakhshish', 'bakshish'],
    ['مغفرت', 'معاف', 'بخش'],
  ),
  (['gunah', 'gunaah', 'gunahon', 'gunaahon', 'gunahgar'], ['گناہ']),
  (['nemat', 'naimat', 'nimat', 'nematen', 'naimaten'], ['نعمت']),
  (['rizq', 'rizk', 'rozi'], ['رزق', 'روزی']),
  (['barkat', 'barakat', 'barakah'], ['برکت', 'برکة']),
  (['ilm', 'elm', 'ilam'], ['علم']),
  (['aql', 'akal', 'aqal', 'samajh'], ['عقل', 'سمجھ']),
  (['haq', 'haqq', 'haqeeqat'], ['حق']),
  (['sach', 'sacha', 'sachai', 'sachchai', 'sidq'], ['سچ', 'صدق']),
  (['jhoot', 'jhooth', 'jhoota', 'jhut', 'jhooti'], ['جھوٹ']),
  (['adl', 'adal', 'insaf', 'insaaf', 'inssaf'], ['عدل', 'انصاف']),
  (['zulm', 'zalim', 'zaalim', 'zulmat'], ['ظلم', 'ظالم']),
  (['amanat', 'amaanat'], ['امانت']),
  (['ahd', 'ahad', 'wada', 'waada', 'wadah'], ['عہد', 'وعدہ', 'وعدے']),
  (['ikhlas', 'ikhlaas'], ['اخلاص', 'خالص']),
  (['takabbur', 'ghuroor', 'gharoor', 'takabur'], ['تکبر', 'غرور', 'بڑائی']),
  (['hasad', 'hasd'], ['حسد']),
  (['ghussa', 'gussa', 'ghusa'], ['غصہ', 'غصے']),
  (
    ['mohabbat', 'muhabbat', 'mohabat', 'pyar', 'pyaar'],
    ['محبت', 'پیار', 'دوست رکھ'],
  ),
  (['khauf', 'khof', 'khaof', 'dar', 'darr'], ['خوف', 'ڈر']),
  (['umeed', 'umid', 'ummeed', 'ummid'], ['امید']),
  (['shifa', 'shifaa'], ['شفا']),
  (['sulh', 'sulah', 'aman', 'salamati'], ['صلح', 'امن', 'سلامتی']),
  (['ehsan', 'ihsan', 'ehsaan', 'ihsaan', 'neki', 'nekiyan'], ['احسان', 'نیک']),
  (['burai', 'buraai', 'badi'], ['برائی', 'بدی']),

  // People and family
  (['insan', 'insaan', 'aadmi', 'admi'], ['انسان', 'آدمی']),
  (
    ['walidain', 'waldain', 'walidein', 'maa', 'baap'],
    ['والدین', 'ماں باپ', 'ماں', 'باپ'],
  ),
  (['aulad', 'aulaad', 'olad', 'bache', 'bachay', 'bachon'], ['اولاد', 'بچ']),
  (
    ['aurat', 'aurton', 'aurtein', 'biwi', 'biwiyan'],
    ['عورت', 'عورتوں', 'بیوی', 'بیویوں'],
  ),
  (['mard', 'mardon', 'shohar', 'shauhar'], ['مرد', 'شوہر', 'خاوند']),
  (['yateem', 'yatim', 'yatimon', 'yateemon'], ['یتیم']),
  (
    ['miskeen', 'miskin', 'masakeen', 'muhtaj', 'mohtaj', 'ghareeb', 'garib'],
    ['مسکین', 'محتاج', 'غریب'],
  ),
  (['musafir', 'musaafir', 'safar'], ['مسافر', 'سفر']),
  (['padosi', 'parosi', 'pados'], ['ہمسای', 'پڑوس']),
  (['dost', 'doston'], ['دوست']),
  (['dushman', 'dushmanon'], ['دشمن']),
  (['qaum', 'qoum', 'qom', 'ummat', 'ummah'], ['قوم', 'امت']),

  // Prophets and places
  (['adam', 'aadam'], ['آدم']),
  (['nooh', 'nuh', 'noah'], ['نوح']),
  (['ibrahim', 'ibraheem', 'abraham'], ['ابراہیم', 'ابراهيم']),
  (['ismail', 'ismaeel', 'ismaail'], ['اسمعیل', 'اسماعیل', 'اسمعيل']),
  (['ishaq', 'ishaaq'], ['اسحاق', 'اسحق']),
  (['yaqub', 'yaqoob', 'yakub', 'yaqoub'], ['یعقوب', 'يعقوب']),
  (['yusuf', 'yousuf', 'yousaf', 'yusaf'], ['یوسف', 'يوسف']),
  (['musa', 'moosa', 'moses'], ['موسی', 'موسیٰ', 'موسى']),
  (['haroon', 'harun', 'haroun'], ['ہارون', 'هارون']),
  (['dawood', 'dawud', 'daud', 'dawod'], ['داؤد', 'داود']),
  (['sulaiman', 'suleman', 'sulayman'], ['سلیمان', 'سليمان']),
  (['yunus', 'younus', 'yunis', 'younis'], ['یونس', 'يونس']),
  (['ayub', 'ayyub', 'ayoob', 'ayyoob'], ['ایوب', 'أيوب', 'ايوب']),
  (['isa', 'eesa', 'esa', 'issa'], ['عیسی', 'عیسیٰ', 'عيسى']),
  (['maryam', 'mariam', 'mariyam'], ['مریم', 'مريم']),
  (['muhammad', 'mohammad', 'mohammed', 'muhammed'], ['محمد']),
  (['luqman', 'lukman'], ['لقمان']),
  (['firaun', 'firon', 'firaon', 'firoun', 'pharaoh'], ['فرعون']),
  (['makkah', 'makka', 'mecca'], ['مکہ', 'مكة']),
  (['madina', 'madinah', 'medina'], ['مدینہ', 'المدينة']),
  (['badr'], ['بدر']),

  // Creation
  (['aasman', 'asman', 'aasmaan', 'asmaan', 'falak'], ['آسمان']),
  (['zameen', 'zamin', 'zamen'], ['زمین']),
  (['pani', 'paani'], ['پانی']),
  (['barish', 'baarish', 'meenh', 'mena'], ['بارش', 'مینہ', 'مینھ']),
  (['suraj', 'sooraj'], ['سورج']),
  (['chand', 'chaand'], ['چاند']),
  (['sitare', 'sitaray', 'sitara', 'taray', 'tare'], ['ستار', 'تار']),
  (['raat'], ['رات']),
  (['subah', 'subha', 'subh'], ['صبح']),
  (['shaam'], ['شام']),
  (['samandar', 'samundar', 'darya', 'dariya'], ['سمندر', 'دریا']),
  (['pahar', 'pahaar', 'pahad'], ['پہاڑ']),
  (['darakht', 'darkht', 'darkhat', 'ped'], ['درخت']),
  (['phal', 'mewa', 'mewe'], ['پھل', 'میو']),
  (['janwar', 'jaanwar', 'chaupaye', 'maweshi'], ['جانور', 'چارپای', 'مویشی']),
  (['noor', 'nur'], ['نور', 'روشنی']),
  (['andhera', 'andhere', 'andheray'], ['اندھیر']),
  (['mal', 'maal', 'daulat', 'dolat'], ['مال', 'دولت']),
  (['sona', 'chandi'], ['سونا', 'چاندی']),
];

/// Roman Urdu words that only join a sentence ("ki", "aur", "mein"): left
/// out of a search that names something in Roman Urdu, so "allah ki rehmat"
/// looks for Allah and rehmat.
const Set<String> romanUrduFillers = {
  'ka', 'ki', 'ke', 'ko', 'se', 'mein', 'me', 'main', 'par', 'pe', 'aur', //
  'ya', 'hai', 'hain', 'tha', 'thi', 'the', 'wala', 'wali', 'wale', 'kya',
  'kia', 'bhi', 'jo', 'jis', 'wo', 'woh', 'yeh', 'ye', 'is', 'us', 'un',
  'in', 'kar', 'karo', 'karna', 'karne', 'liye', 'lie', 'baray', 'baare',
  'bare', 'mutalliq', 'mutaliq',
};

/// Each Roman spelling's forms, folded as search folds text.
final Map<String, List<String>> _forms = {
  for (final (romans, forms) in romanUrduConcepts)
    for (final roman in romans)
      roman: [for (final f in forms) normalizeForSearch(f)],
};

/// The folded Urdu and Arabic forms of a folded Latin [word], if it is a
/// Roman Urdu word the list knows; else null.
List<String>? romanUrduForms(String word) => _forms[word];
