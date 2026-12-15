/// How readers put things, and how the English texts put them: Roman Urdu
/// words ("gheebat": backbiting) and everyday English the translations never
/// use ("fade haircut": shaving part of the head, al-Qaza'). A question that
/// contains a phrase on the left is searched with the words on the right
/// added.
///
/// Phrases are compared word by word, folded as search folds text.
const List<(List<String>, String)> glossary = [
  // Worship
  (['namaz', 'namaaz', 'salah', 'salat', 'salaat', 'نماز'], 'prayer'),
  (
    [
      'dont pray',
      'do not pray',
      'not praying',
      'leaving prayer',
      'leaves prayer',
      'missing prayer',
      'skipping prayer',
      'namaz chorna',
      'namaz na parhna',
      'نماز چھوڑنے',
      'نماز نہ پڑھنے',
    ],
    'abandonment of salat unbelief polytheism neglect prayer',
  ),
  (
    ['toilet', 'bathroom', 'washroom', 'بیت الخلا'],
    'lavatory privy answer the call of nature',
  ),
  (
    [
      'seeking knowledge',
      'knowledge seeking',
      'seek knowledge',
      'ilm hasil karna',
      'ilm',
      'علم',
    ],
    'treads the path in search of knowledge religious learning',
  ),
  (['wuzu', 'wudu', 'wudhu', 'wazu', 'وضو'], 'ablution'),
  (['ghusl', 'gusal', 'غسل'], 'bath janaba'),
  (['tayammum', 'tayamum', 'تیمم'], 'tayammum clean earth'),
  (['azan', 'adhan', 'azaan', 'اذان'], 'adhan call to prayer'),
  (['tahajjud', 'tahajud', 'تہجد'], 'night prayer tahajjud'),
  (['tarawih', 'taraweeh', 'تراویح'], 'night prayer in ramadan'),
  (['roza', 'rozah', 'roze', 'rozay', 'روزہ', 'روزے'], 'fasting'),
  (['sehri', 'suhoor', 'سحری'], 'sahur meal before dawn'),
  (['iftar', 'iftari', 'افطار'], 'breaking the fast'),
  (['zakat', 'zakaat', 'زکوٰۃ', 'زکات'], 'zakat'),
  (['sadqa', 'sadaqah', 'sadaqa', 'khairat', 'صدقہ', 'خیرات'], 'charity'),
  (['qurbani', 'قربانی'], 'sacrifice eid al-adha'),
  (['jumma', 'jummah', 'juma', 'جمعہ'], 'friday'),
  (['dua', 'duaa', 'دعا'], 'supplication invoke'),
  (['zikr', 'zikar', 'dhikr', 'ذکر'], 'remembrance of allah'),
  (['tauba', 'taubah', 'tawbah', 'toba', 'توبہ'], 'repentance'),
  (['istighfar', 'astaghfar', 'استغفار'], 'ask forgiveness'),
  (['darood', 'durood', 'درود'], 'blessings upon the prophet'),
  (
    ['miswak', 'siwak', 'brush teeth', 'brushing teeth', 'مسواک'],
    'siwak tooth-stick',
  ),
  (['janaza', 'janazah', 'جنازہ'], 'funeral prayer'),
  (['masjid', 'مسجد'], 'mosque'),
  (
    [
      'ayatul kursi',
      'ayat ul kursi',
      'ayat al kursi',
      'verse of the throne',
      'آیت الکرسی',
    ],
    'no deity except him the ever-living the sustainer his kursi extends '
        'over the heavens and the earth ayat-al-kursi',
  ),

  // Sins and manners
  (
    ['jhoot', 'jhooth', 'jhoota', 'jhut', 'جھوٹ', 'جھوٹے'],
    'lie lying falsehood',
  ),
  (['sach', 'sachai', 'سچ'], 'truth truthful'),
  (['gheebat', 'gheebah', 'ghibat', 'ghibah', 'غیبت'], 'backbiting'),
  (
    ['chugli', 'chughli', 'gossip', 'gossiping', 'چغلی'],
    'calumny tale-bearing backbiting',
  ),
  (['hasad', 'jealousy', 'jealous', 'حسد'], 'envy'),
  (['takabbur', 'takabur', 'ghuroor', 'arrogance', 'تکبر'], 'pride arrogant'),
  (['ghussa', 'gussa', 'ghusa', 'غصہ'], 'anger angry'),
  (['zulm', 'zalim', 'ظلم'], 'oppression wrongdoer'),
  (
    ['zina', 'affair', 'زنا'],
    'adultery fornication illegal sexual intercourse',
  ),
  (['sood', 'sud', 'bank interest', 'سود'], 'usury riba interest'),
  (['rishwat', 'bribe', 'رشوت'], 'bribe gift to officials'),
  (
    ['sharab', 'sharaab', 'alcohol', 'beer', 'drunk', 'شراب'],
    'wine intoxicants alcoholic drinks',
  ),
  (['juwa', 'jua', 'betting', 'lottery', 'casino', 'جوا'], 'gambling'),
  (['chori', 'چوری'], 'theft stealing thief'),
  (['qatal', 'qatl', 'murder', 'قتل'], 'killing murder'),
  (['khudkushi', 'khudkashi', 'suicide', 'خودکشی'], 'kills himself suicide'),
  (['gali', 'gaali', 'swearing', 'cursing', 'گالی'], 'abusing cursing'),
  (['jadu', 'jaadu', 'black magic', 'جادو'], 'magic sorcery witchcraft'),
  (['nazar', 'nazar lagna', 'نظر بد'], 'evil eye'),
  (['ruqyah', 'ruqya', 'dam', 'دم'], 'ruqya incantation treat'),
  (['taweez', 'tawiz', 'تعویذ'], 'amulet'),
  (
    ['fortune teller', 'horoscope', 'palm reading', 'astrology', 'najoomi'],
    'soothsayer foreteller kahin',
  ),
  (['gunah', 'gunaah', 'گناہ'], 'sin'),
  (['saza', 'سزا'], 'punishment'),
  (
    ['sawab', 'ajr', 'fazilat', 'fazeelat', 'فضیلت', 'ثواب'],
    'reward superiority virtue',
  ),
  (['sabr', 'sabar', 'صبر'], 'patience'),
  (['shukr', 'shukar', 'شکر'], 'grateful thanks'),
  (['amanat', 'امانت'], 'trust'),
  (['wada', 'waada', 'وعدہ'], 'promise covenant'),
  (['maafi', 'maaf', 'معافی'], 'forgive pardon'),
  (
    ['fazool kharchi', 'israf', 'wasting money', 'فضول خرچی'],
    'wasteful extravagant',
  ),

  // Family and people
  (['walidain', 'waldain', 'والدین'], 'parents'),
  (['maa', 'ammi', 'ماں'], 'mother'),
  (['baap', 'abbu', 'باپ'], 'father'),
  (['biwi', 'بیوی'], 'wife'),
  (
    [
      'kindness to wife',
      'kindness to wives',
      'kindness to wifes',
      'good to wife',
      'treat wife',
      'treating wife',
      'rights of wife',
    ],
    'act kindly towards women live with them in kindness',
  ),
  (['shohar', 'shauhar', 'شوہر'], 'husband'),
  (['aulad', 'bache', 'bachay', 'اولاد', 'بچے'], 'children'),
  (['padosi', 'parosi', 'پڑوسی', 'ہمسایہ'], 'neighbour'),
  (['yateem', 'yatim', 'یتیم'], 'orphan'),
  (['mehman', 'مہمان'], 'guest'),
  (['rishtedar', 'rishtedaron', 'رشتہ دار'], 'relatives kinship'),
  (['huqooq', 'haqooq', 'huquq', 'حقوق'], 'rights kindness'),
  (['shadi', 'nikah', 'nikaah', 'شادی', 'نکاح'], 'marriage marry'),
  (['mehr', 'haq mehr', 'dowry', 'مہر'], 'mahr'),
  (['talaq', 'talaaq', 'طلاق'], 'divorce'),
  (['khula', 'خلع'], 'khul divorce return the garden'),
  (['iddat', 'عدت'], 'iddah waiting period'),
  (
    ['parda', 'pardah', 'hijab', 'پردہ', 'حجاب'],
    'veil screen cover outer garments',
  ),
  (['girlfriend', 'boyfriend', 'dating'], 'alone with a woman not a mahram'),
  (
    ['gay', 'homosexual', 'homosexuality'],
    'people of lot approach men with desire',
  ),
  (['period', 'periods', 'haiz', 'menstruation', 'حیض'], 'menses menstruating'),
  (['ghulam', 'غلام'], 'slave'),

  // Body and dress
  (
    [
      'fade',
      'fade haircut',
      'undercut',
      'side haircut',
      'part of the head',
      'part of head',
      'half head',
      'hair on one side',
    ],
    "shave part of the head and leave part, al-Qaza' tuft of hair",
  ),
  (['dari', 'daarhi', 'darhi', 'داڑھی'], 'beard'),
  (['moochh', 'mooch', 'mustache', 'moustache', 'مونچھ'], 'moustaches'),
  (['tattoos', 'ٹیٹو'], 'tattoo'),
  (
    ['eyebrows', 'eyebrow', 'threading', 'waxing'],
    'remove hair from their faces',
  ),
  (
    ['hair extension', 'hair extensions', 'wig', 'wigs', 'fake hair'],
    'artificially lengthening hair false hair',
  ),
  (
    ['hair dye', 'hair color', 'hair colour', 'mehndi', 'khizab', 'خضاب'],
    'dye hair',
  ),
  (['cologne', 'khushbu', 'خوشبو'], 'perfume scent'),
  (['pants', 'trousers', 'jeans', 'shalwar', 'شلوار'], 'lower garment izar'),
  (
    ['below ankles', 'below the ankles', 'below ankle', 'takhnay', 'ٹخنے'],
    'drags his garment izar below the ankles',
  ),
  (['gold chain'], 'gold ring silk'),
  (['nakhun', 'ناخن'], 'clipping the nails'),

  // Food and health
  (['khana', 'کھانا'], 'eat food meal'),
  (['pani', 'paani', 'پانی'], 'water'),
  (['pork', 'suar', 'خنزیر'], 'flesh of swine'),
  (['khajoor', 'کھجور'], 'dates'),
  (['kalonji', 'black seed', 'کلونجی'], 'black cumin'),
  (['shehad', 'شہد'], 'honey'),
  (['hijama', 'حجامہ'], 'cupping'),
  (['bimari', 'disease', 'بیماری'], 'illness sickness'),
  (
    ['corona', 'covid', 'epidemic', 'pandemic', 'lockdown', 'waba', 'وبا'],
    'plague in a land do not enter do not leave',
  ),
  (['dawa', 'دوا'], 'medicine cure'),
  (['cheenk', 'چھینک'], 'sneeze'),
  (
    ['smoking', 'cigarette', 'cigarettes', 'drugs'],
    'do not kill yourselves intoxicant harm',
  ),

  // Money
  (['loan', 'qarz', 'qarza', 'قرض'], 'debt'),
  (['karobar', 'tijarat', 'business', 'تجارت'], 'trade buying and selling'),
  (['mazdoor', 'salary', 'مزدور'], 'wages of the labourer hired'),
  (['virasat', 'wirasat', 'وراثت'], 'inheritance share heirs'),
  (['dhoka', 'dhokha', 'scam', 'fraud', 'دھوکہ'], 'deceive cheat'),
  (['ghareeb', 'garib', 'غریب'], 'needy poor'),
  (['halal kamai', 'rizq', 'rozi', 'رزق'], 'provision earnings lawful'),

  // Big questions
  (
    [
      'purpose of life',
      'meaning of life',
      'why were we created',
      'why did allah create us',
      'why are we here',
      'zindagi ka maqsad',
      'زندگی کا مقصد',
    ],
    'i did not create the jinn and mankind except to worship me',
  ),
  (
    ['martyr', 'martyrs', 'shaheed', 'shahadat', 'شہید'],
    'martyrs killed in the cause of allah are alive with their lord',
  ),
  (['susral', 'in laws', 'inlaws'], 'relatives by marriage'),

  // Modern life
  (
    [
      'photo',
      'photos',
      'photography',
      'selfie',
      'selfies',
      'drawing',
      'tasveer',
      'tasweer',
      'تصویر',
    ],
    'picture image makers',
  ),
  (['music', 'song', 'songs', 'gana', 'موسیقی'], 'musical instruments singing'),
  (
    ['birthday', 'bidat', 'biddat', 'bidah', 'innovation', 'بدعت'],
    'innovation in religion not in it rejected',
  ),
  (['pets', 'kutta', 'کتا'], 'dog'),
  (['billi', 'بلی'], 'cat'),
  (
    ['terrorism', 'terrorist', 'killing innocents'],
    'kills a soul as if he had slain mankind',
  ),
  (
    [
      'depression',
      'depressed',
      'anxiety',
      'sadness',
      'stress',
      'pareshani',
      'غم',
    ],
    'grief worry distress hearts find rest',
  ),
  (
    ['lonely', 'hopeless', 'mayoosi', 'مایوسی'],
    'do not despair of the mercy of allah',
  ),
  (
    ['porn', 'pornography', 'lust', 'lower gaze', 'lowering gaze'],
    'lower their gaze guard private parts',
  ),
  (['masturbation'], 'guard their private parts'),
  (['abortion'], 'do not kill your children'),
  (['women rights', 'womens rights'], 'treat women kindly rights'),

  // The unseen and the hereafter
  (['jannat', 'jannah', 'heaven', 'جنت'], 'paradise'),
  (['jahannam', 'jahanam', 'dozakh', 'جہنم', 'دوزخ'], 'hell fire'),
  (
    ['qiyamat', 'qayamat', 'qiyamah', 'judgement day', 'قیامت'],
    'day of resurrection hour',
  ),
  (
    ['qayamat ki nishaniyan', 'end times', 'قیامت کی نشانیاں'],
    'portents signs of the hour',
  ),
  (['antichrist', 'دجال'], 'dajjal one-eyed'),
  (['qabr', 'qabar', 'azab e qabr', 'قبر'], 'grave punishment'),
  (['maut', 'موت'], 'death'),
  (['khwab', 'nightmare', 'nightmares', 'خواب'], 'dream'),
  (['farishte', 'farishtay', 'فرشتے'], 'angels'),
  (['jinnat', 'ghost', 'ghosts', 'جنات'], 'jinn'),
  (
    ['big bang', 'universe creation'],
    'heavens and the earth were joined we separated them',
  ),
  (['shirk', 'شرک'], 'associate partners with allah'),
  (['munafiq', 'munafiqeen', 'منافق'], 'hypocrite signs'),
];
