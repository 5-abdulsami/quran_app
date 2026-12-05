// Renders the Google Play listing art: eight phone screenshots
// (1080 x 1920) and the feature graphic (1024 x 500), into store/.
//
// Every phone shows the real app: the bundled Quran database, its real
// fonts, themes and screens, driven as a user would. Around it, the brand:
// a headline, a quiet geometric pattern, and small badges or motion marks
// that point at what the screen shows. Run from quran_app/:
//   flutter test tool/store/store_assets_test.dart --update-goldens
//   python tool/store/finalize.py      (flattens to RGB, no alpha, for Play)

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/app.dart';
import 'package:quran_app/core/calendar/hijri_date.dart';
import 'package:quran_app/core/db/content_db.dart';
import 'package:quran_app/core/db/user_db.dart';
import 'package:quran_app/data/bookmark_repository.dart';
import 'package:quran_app/data/daily_content_repository.dart';
import 'package:quran_app/data/reading_position_repository.dart';
import 'package:quran_app/data/settings_repository.dart';
import 'package:quran_app/domain/daily/daily_content.dart';
import 'package:quran_app/domain/daily/daily_selector.dart';
import 'package:quran_app/domain/models/app_settings.dart';
import 'package:quran_app/domain/models/bookmark.dart';
import 'package:quran_app/domain/models/surah.dart';
import 'package:quran_app/domain/recitation_queue.dart';
import 'package:quran_app/features/audio/player_sheet.dart';
import 'package:quran_app/features/audio/recitation_controller.dart';
import 'package:quran_app/features/audio/recitation_player.dart';
import 'package:quran_app/features/home_widget/home_widget_sync.dart';
import 'package:quran_app/features/reminder/daily_reminders.dart';
import 'package:quran_app/providers.dart';
import 'package:quran_app/ui/widgets/mihrab_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/features/audio/recitation_controller_test.dart'
    show FakePlayer;
import '../../test/helpers/test_app.dart' show FakeHomeWidget, FakeReminderScheduler;
import '../../test/helpers/test_databases.dart';

// --- Brand ----------------------------------------------------------------

const _green = MihrabMarkPainter.brandGreen;
const _greenDeep = Color(0xFF103A2D);
const _gold = MihrabMarkPainter.brandGold;
const _goldDeep = Color(0xFF9C7A3C);
const _cream = Color(0xFFF6EFDD);
const _paper = Color(0xFFF7F2E6);
const _ink = Color(0xFF1B1915);

const _display = 'DMSerifDisplay';
const _sans = 'Roboto';
const _urdu = 'NotoNastaliqUrdu';

// --- Fonts ------------------------------------------------------------------

const _materialFonts =
    'C:/d_drive_files/flutter/bin/cache/artifacts/material_fonts';

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _load(_sans, [
    '$_materialFonts/roboto-regular.ttf',
    '$_materialFonts/roboto-medium.ttf',
    '$_materialFonts/roboto-bold.ttf',
  ]);
  await _load('MaterialIcons', ['$_materialFonts/materialicons-regular.otf']);
  await _load(_display, ['tool/store/fonts/DMSerifDisplay-Regular.ttf']);
  for (final (family, file) in const [
    ('KFGQPCNastaleeq', 'KFGQPCNastaleeq-Regular.ttf'),
    ('IndoPakNastaleeq', 'IndoPakNastaleeq-Regular.ttf'),
    ('ScheherazadeNew', 'ScheherazadeNew-Regular.ttf'),
    ('AmiriQuran', 'AmiriQuran-Regular.ttf'),
    ('NotoNastaliqUrdu', 'NotoNastaliqUrdu-Regular.ttf'),
  ]) {
    await _load(family, ['assets/fonts/$file']);
  }
}

// --- The app on a phone -----------------------------------------------------

/// The phone's screen, in logical pixels (rendered at 2x).
const _screen = Size(340, 718);
const _statusBar = 26.0;
const _bezel = 10.0;

/// One running copy of the app.
class _App {
  const _App({
    required this.location,
    this.theme = AppThemeMode.light,
    this.now,
    this.prepare,
  });

  final String location;
  final AppThemeMode theme;

  /// The day the app thinks it is (the daily card depends on it).
  final DateTime? now;

  /// Interactions after the app has loaded (open a sheet, start audio...).
  final Future<void> Function(WidgetTester tester, _Phone phone)? prepare;
}

/// Settings as saved, but in [mode]: lets each phone in one picture have
/// its own theme.
class _ThemedSettings extends SettingsRepository {
  _ThemedSettings(super.prefs, this.mode);
  final AppThemeMode mode;

  @override
  AppSettings load() => super.load().copyWith(themeMode: mode);
}

class _Phone {
  _Phone(this.spec, this.content, this.user, this.audioDir);

  final _App spec;
  final ContentDatabase content;
  final UserDatabase user;
  final Directory audioDir;
  final player = FakePlayer();
  final key = GlobalKey();

  bool get dark => spec.theme == AppThemeMode.dark;

  Finder get app => find.byKey(key);

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.descendant(of: app, matching: find.byType(QuranApp))),
  );

  Widget build(SharedPreferences prefs) {
    final overrides = <Override>[
      sharedPreferencesProvider.overrideWithValue(prefs),
      settingsRepositoryProvider.overrideWithValue(
        _ThemedSettings(prefs, spec.theme),
      ),
      contentDatabaseProvider.overrideWithValue(content),
      userDatabaseProvider.overrideWithValue(user),
      translationStoreDirectoryProvider.overrideWithValue(
        Directory.systemTemp.createTempSync('store_translations_'),
      ),
      audioStoreDirectoryProvider.overrideWithValue(audioDir),
      clockProvider.overrideWithValue(() => spec.now ?? DateTime.now()),
      dailyContentRepositoryProvider.overrideWithValue(
        DailyContentRepository(PlatformAssetBundle()),
      ),
      recitationPlayerFactoryProvider.overrideWithValue(() => player),
      recitationArtworkProvider.overrideWith((ref) async => null),
      reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
      homeWidgetBridgeProvider.overrideWithValue(FakeHomeWidget()),
    ];
    return _phoneFrame(
      dark: dark,
      app: ProviderScope(
        key: key,
        overrides: overrides,
        child: QuranApp(initialLocation: spec.location),
      ),
    );
  }

  Future<void> close() async {
    await content.close();
    await user.close();
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

Widget _statusBarRow(bool dark) {
  final color = dark ? Colors.white : _ink;
  return SizedBox(
    height: _statusBar,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          Text(
            '10:30',
            style: TextStyle(
              fontFamily: _sans,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: color,
            ),
          ),
          const Spacer(),
          Icon(Icons.signal_cellular_4_bar, size: 14, color: color),
          const SizedBox(width: 4),
          Icon(Icons.wifi, size: 14, color: color),
          const SizedBox(width: 4),
          Icon(Icons.battery_full, size: 14, color: color),
        ],
      ),
    ),
  );
}

/// The app in a phone frame: 360 x 738.
Widget _phoneFrame({required Widget app, required bool dark}) {
  return Container(
    width: _screen.width + 2 * _bezel,
    height: _screen.height + 2 * _bezel,
    padding: const EdgeInsets.all(_bezel),
    decoration: BoxDecoration(
      color: const Color(0xFF0E0E0E),
      borderRadius: BorderRadius.circular(46),
      border: Border.all(color: const Color(0xFF2B2B2B), width: 1.2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 50,
          offset: Offset(0, 24),
        ),
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: SizedBox.fromSize(
        size: _screen,
        child: Stack(
          children: [
            Positioned.fill(
              child: MediaQuery(
                data: const MediaQueryData(
                  size: _screen,
                  devicePixelRatio: 2,
                  padding: EdgeInsets.only(top: _statusBar),
                  viewPadding: EdgeInsets.only(top: _statusBar),
                ),
                child: app,
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _statusBarRow(dark)),
          ],
        ),
      ),
    ),
  );
}

// --- Graphics ---------------------------------------------------------------

/// A lattice of eight-pointed stars, fading out downwards.
class _StarLattice extends CustomPainter {
  const _StarLattice(this.color, {this.cell = 64, this.fade = 0.62});
  final Color color;
  final double cell;

  /// Where (as a fraction of the height) the pattern has faded away.
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, color.withValues(alpha: 0)],
        stops: [0, fade],
      ).createShader(Offset.zero & size);
    final r = cell * 0.30;
    Path square(Offset c, double angle) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = angle + i * math.pi / 2 + math.pi / 4;
        final p = c + Offset(math.cos(a), math.sin(a)) * r * math.sqrt2;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    for (var y = cell / 2; y < size.height + cell; y += cell) {
      for (var x = cell / 2; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        canvas
          ..drawPath(square(c, 0), paint)
          ..drawPath(square(c, math.pi / 4), paint);
        // Tie each star to its neighbours, as the tiles of a real lattice.
        canvas
          ..drawLine(
            c + Offset(r * 1.42, 0),
            c + Offset(cell - r * 1.42, 0),
            paint,
          )
          ..drawLine(
            c + Offset(0, r * 1.42),
            c + Offset(0, cell - r * 1.42),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_StarLattice oldDelegate) => false;
}

/// A soft round glow.
Widget _glow(Color color, double size) => IgnorePointer(
  child: Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  ),
);

/// A floating label naming one thing the screen shows.
Widget _badge(IconData icon, String label) => Container(
  padding: const EdgeInsets.fromLTRB(7, 7, 15, 7),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(30),
    boxShadow: const [
      BoxShadow(color: Color(0x2E000000), blurRadius: 22, offset: Offset(0, 8)),
      BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1)),
    ],
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
        child: Icon(icon, size: 17, color: _gold),
      ),
      const SizedBox(width: 9),
      Text(
        label,
        style: const TextStyle(
          fontFamily: _sans,
          fontWeight: FontWeight.w600,
          fontSize: 14,
          letterSpacing: 0.1,
          color: _ink,
        ),
      ),
    ],
  ),
);

/// Rings spreading out from a point: a tap, or sound.
class _Ripples extends CustomPainter {
  const _Ripples({
    required this.color,
    this.rings = const [26, 40, 56],
    this.dot = 0,
  });
  final Color color;
  final List<double> rings;
  final double dot;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (dot > 0) {
      canvas
        ..drawCircle(c, dot, Paint()..color = color.withValues(alpha: 0.30))
        ..drawCircle(
          c,
          dot,
          Paint()
            ..color = color.withValues(alpha: 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
    for (var i = 0; i < rings.length; i++) {
      canvas.drawCircle(
        c,
        rings[i],
        Paint()
          ..color = color.withValues(alpha: 0.75 * (1 - i / rings.length))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }
  }

  @override
  bool shouldRepaint(_Ripples oldDelegate) => false;
}

/// [painter] centred on [center], in canvas coordinates.
Widget _at(Offset center, double extent, CustomPainter painter) => Positioned(
  left: center.dx - extent / 2,
  top: center.dy - extent / 2,
  width: extent,
  height: extent,
  child: IgnorePointer(child: CustomPaint(painter: painter)),
);

/// Where the phone sits on a screenshot.
const _phoneTop = 214.0;
const _phoneLeft = (540 - 360) / 2;

/// A point on the phone's screen, in canvas coordinates.
Offset _onScreen(double x, double y) =>
    Offset(_phoneLeft + _bezel + x, _phoneTop + _bezel + y);

// --- One screenshot ---------------------------------------------------------

class _Shot {
  const _Shot({
    required this.file,
    required this.headline,
    required this.subtitle,
    required this.urdu,
    required this.apps,
    this.onGreen = true,
    this.prefs = const {},
    this.layout,
    this.overlays = const [],
  });

  final String file;
  final String headline;
  final String subtitle;

  /// A short line in Urdu, for the readers the app is made for.
  final String urdu;
  final List<_App> apps;

  /// Brand-green background (cream otherwise).
  final bool onGreen;
  final Map<String, Object> prefs;

  /// Places the phones; by default, the one phone centred under the words.
  final List<Widget> Function(List<Widget> phones)? layout;

  /// Badges and marks over the phones, in canvas coordinates.
  final List<Widget> overlays;
}

List<Widget> _onePhone(List<Widget> phones) => [
  Positioned(left: _phoneLeft, top: _phoneTop, child: phones.single),
];

/// The whole 540 x 960 (logical) screenshot.
Widget _canvas({required _Shot shot, required List<Widget> phones}) {
  final onGreen = shot.onGreen;
  final title = onGreen ? _cream : _green;
  final body = onGreen
      ? _cream.withValues(alpha: 0.84)
      : _ink.withValues(alpha: 0.70);
  final accent = onGreen ? _gold : _goldDeep;
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Container(
      width: 540,
      height: 960,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: onGreen
              ? const [Color(0xFF237259), _green, _greenDeep]
              : const [Color(0xFFFBF8F0), _paper, Color(0xFFEDE3CC)],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _StarLattice(
                (onGreen ? _gold : _green).withValues(
                  alpha: onGreen ? 0.16 : 0.09,
                ),
              ),
            ),
          ),
          // Light behind the phone.
          Positioned(
            left: -130,
            top: 300,
            child: _glow(
              (onGreen ? _gold : Colors.white).withValues(
                alpha: onGreen ? 0.20 : 0.85,
              ),
              800,
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            top: 40,
            child: Column(
              children: [
                Text(
                  shot.headline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _display,
                    fontSize: 40,
                    height: 1.06,
                    color: title,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  shot.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _sans,
                    fontSize: 15.5,
                    height: 1.35,
                    color: body,
                  ),
                ),
                Text(
                  shot.urdu,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: _urdu,
                    fontSize: 17,
                    height: 2.0,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          ...(shot.layout ?? _onePhone)(phones),
          ...shot.overlays,
        ],
      ),
    ),
  );
}

// --- The eight screenshots --------------------------------------------------

Surah _surah(int number, String name, int ayahs) => Surah(
  number: number,
  nameArabic: '',
  nameSimple: name,
  nameTranslated: '',
  revelationPlace: RevelationPlace.makkah,
  ayahCount: ayahs,
  bismillahPre: true,
  pageStart: 1,
  pageEnd: 1,
);

/// Plays Yaseen and opens the full player.
Future<void> _playYaseen(WidgetTester tester, _Phone phone) async {
  await phone
      .container(tester)
      .read(recitationControllerProvider.notifier)
      .playSurah(_surah(36, 'Yaseen', 83), fromAyah: 1);
  await _settle(tester);
  // What tapping the player bar does; the bar can lie outside the picture.
  showPlayerSheet(
    tester.element(
      find.descendant(
        of: phone.app,
        matching: find.byKey(const ValueKey('player-bar-open')),
      ),
    ),
  ).ignore();
  await _settle(tester);
}

/// A day whose card is the hadith "The best of you are those who learn the
/// Quran and teach it" (Sahih al-Bukhari 5027).
late DateTime _hadithDay;

Future<DateTime> _findHadithDay() async {
  final catalogue = await DailyContentRepository(rootBundle).catalogue();
  const selector = DailySelector();
  for (var i = 0; i < 800; i++) {
    final date = DateTime(2026, 12, 1 + i, 9);
    final entry = selector.pick(catalogue, (
      date: date,
      hijri: HijriDate.fromGregorian(date),
    ), mode: DailyContentMode.both);
    if (entry case DailyHadithEntry(
      :final hadith,
      occasion: null,
    ) when hadith.number == '5027') {
      return date;
    }
  }
  throw StateError('no day shows Bukhari 5027');
}

/// The three themes, fanned out.
List<Widget> _fan(List<Widget> phones) {
  const scale = 0.72;
  Widget placed(Widget phone, double dx, double dy, double turn) => Positioned(
    left: _phoneLeft + dx,
    top: 122 + dy,
    child: Transform.rotate(
      angle: turn,
      child: Transform.scale(scale: scale, child: phone),
    ),
  );
  return [
    placed(phones[0], -150, 40, -0.11),
    placed(phones[2], 150, 40, 0.11),
    placed(phones[1], 0, 0, 0),
  ];
}

Widget _themeLabel(String text, double x, {bool dark = false}) => Positioned(
  left: x - 50,
  width: 100,
  top: 830,
  child: Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1C1B19) : _cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withValues(alpha: 0.7)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: _sans,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: dark ? _cream : _ink,
        ),
      ),
    ),
  ),
);

final _shots = [
  _Shot(
    file: '01_quran_urdu',
    headline: 'The Holy Quran\nwith Urdu Tarjuma',
    subtitle: 'Arabic with clear Urdu and English translations',
    urdu: 'قرآن پاک، اردو ترجمہ کے ساتھ',
    apps: const [_App(location: '/surah/1')],
    overlays: [
      Positioned(
        left: 22,
        top: 368,
        child: _badge(Icons.menu_book, '114 Surahs'),
      ),
      Positioned(
        right: 22,
        top: 466,
        child: _badge(Icons.cloud_off, 'Works offline'),
      ),
      Positioned(
        left: 22,
        top: 712,
        child: _badge(Icons.translate, 'Urdu & English'),
      ),
    ],
  ),
  _Shot(
    file: '02_listen',
    headline: 'Listen verse\nby verse',
    subtitle: 'Repeat and loop each ayah to memorise',
    urdu: 'آیت بہ آیت تلاوت سنیں',
    onGreen: false,
    apps: const [
      _App(
        location: '/surah/36',
        theme: AppThemeMode.dark,
        prepare: _playYaseen,
      ),
    ],
    overlays: [
      // Sound, spreading from the playing button.
      _at(
        _onScreen(170, 321),
        120,
        const _Ripples(color: Color(0xFF7FCBB0), rings: [37, 46]),
      ),
      Positioned(
        right: 20,
        top: 372,
        child: _badge(Icons.record_voice_over, '6 renowned reciters'),
      ),
      Positioned(
        right: 20,
        top: 690,
        child: _badge(Icons.headphones, 'Urdu translation audio'),
      ),
    ],
  ),
  _Shot(
    file: '03_mushaf',
    headline: 'Read it like\na printed Mushaf',
    subtitle: 'All 604 pages. Tap any verse for its meaning',
    urdu: 'مصحف کی طرح تلاوت کریں',
    apps: [
      _App(
        location: '/mushaf?page=2',
        theme: AppThemeMode.sepia,
        prepare: (tester, phone) async {
          // The first verses up near the top, clear of the sheet the tap
          // opens.
          await tester.dragFrom(_onScreen(170, 500), const Offset(0, -330));
          await _settle(tester);
          await tester.tapAt(_onScreen(_mushafTap.dx, _mushafTap.dy));
          await _settle(tester);
        },
      ),
    ],
    overlays: [
      _at(
        _onScreen(_mushafTap.dx, _mushafTap.dy),
        120,
        const _Ripples(color: _gold, dot: 15, rings: [26, 38]),
      ),
      Positioned(
        left: 22,
        top: 372,
        child: _badge(Icons.auto_stories, '604 pages'),
      ),
    ],
  ),
  _Shot(
    file: '04_daily',
    headline: 'Ayah & Hadith\nof the Day',
    subtitle: 'Authentic hadith from Bukhari and Muslim, in Urdu',
    urdu: 'روزانہ ایک آیت اور ایک حدیث',
    onGreen: false,
    apps: [
      _App(
        location: '/',
        now: DateTime(2026), // replaced by _hadithDay when rendered
        prepare: (tester, phone) async {
          await tester.runAsync(
            () => ReadingPositionRepository(
              phone.user,
            ).save(ReadingMode.surah, 18, '18:10'),
          );
          await _settle(tester);
          final card = find.byKey(const ValueKey('daily-hadith'));
          final list = find.descendant(
            of: phone.app,
            matching: find.byType(Scrollable).first,
          );
          // The card's top just under the app bar, then its Arabic shown.
          Future<void> cardToTop() async {
            final top = tester.getTopLeft(list).dy;
            await tester.drag(
              list,
              Offset(0, top + 8 - tester.getTopLeft(card).dy),
            );
            await _settle(tester);
          }

          await cardToTop();
          await tester.tap(
            find.byKey(const ValueKey('daily-hadith-arabic-toggle')),
          );
          await _settle(tester);
          await tester.tap(
            find.descendant(of: card, matching: find.text('Show more')),
          );
          await _settle(tester);
          await cardToTop();
          await _settle(tester);
        },
      ),
    ],
    overlays: [
      Positioned(
        left: 20,
        top: 466,
        child: _badge(Icons.calendar_today, 'New every day'),
      ),
    ],
  ),
  _Shot(
    file: '05_themes',
    headline: 'Easy on the eyes,\nday or night',
    subtitle: 'Light, sepia and dark themes, with text size you choose',
    urdu: 'دن ہو یا رات، آرام سے پڑھیں',
    apps: const [
      _App(location: '/surah/55', theme: AppThemeMode.light),
      _App(location: '/surah/55', theme: AppThemeMode.sepia),
      _App(location: '/surah/55', theme: AppThemeMode.dark),
    ],
    layout: _fan,
    overlays: [
      _themeLabel('Light', 128),
      _themeLabel('Sepia', 270),
      _themeLabel('Dark', 412, dark: true),
    ],
  ),
  _Shot(
    file: '06_search',
    headline: 'Find any verse\ninstantly',
    subtitle: 'Search Arabic, Urdu and English, or type 2:255',
    urdu: 'کوئی بھی آیت فوراً تلاش کریں',
    onGreen: false,
    prefs: const {
      'settings.translationIds': ['en.sahih', 'ur.jalandhry'],
    },
    apps: const [_App(location: '/search?q=patience')],
    overlays: [
      Positioned(
        right: 20,
        top: 315,
        child: _badge(Icons.manage_search, 'Arabic · Urdu · English'),
      ),
    ],
  ),
  _Shot(
    file: '07_offline',
    headline: 'Listen offline,\nanywhere',
    subtitle: 'Save any surah or juz, over Wi-Fi if you like',
    urdu: 'انٹرنیٹ کے بغیر بھی سنیں',
    apps: [
      _App(
        location: '/settings/recitation',
        prepare: (tester, phone) async {
          // A few surahs already saved, so the list shows them done.
          await tester.runAsync(() async {
            for (final (surah, ayahs) in const [(1, 7), (18, 110), (36, 83)]) {
              final dir = Directory('${phone.audioDir.path}/muaiqly')
                ..createSync(recursive: true);
              for (var a = 1; a <= ayahs; a++) {
                File(
                  '${dir.path}/${verseFileName(surah, a)}',
                ).writeAsBytesSync(List.filled(64, 0));
              }
            }
          });
          phone.container(tester).invalidate(recitationAudioStoreProvider);
          await _settle(tester);
          await tester.drag(
            find
                .descendant(of: phone.app, matching: find.byType(ListView))
                .first,
            const Offset(0, -625),
          );
          await _settle(tester);
        },
      ),
    ],
    overlays: [
      Positioned(
        right: 20,
        top: 500,
        child: _badge(Icons.download_done, 'Saved for offline'),
      ),
    ],
  ),
  _Shot(
    file: '08_bookmarks',
    headline: 'Bookmark, note\nand organise',
    subtitle: 'Collections for memorising, Friday, anything',
    urdu: 'پسندیدہ آیات محفوظ کریں',
    onGreen: false,
    apps: [
      _App(
        location: '/bookmarks',
        theme: AppThemeMode.dark,
        prepare: (tester, phone) async {
          final repo = BookmarkRepository(phone.user);
          // One write per runAsync: several in one deadlock with the app's
          // live queries.
          for (final (key, collection, note) in const [
            ('2:255', 'Daily', 'Ayat al-Kursi'),
            ('2:286', 'Daily', null),
            ('18:10', 'Friday', null),
            ('36:58', 'Memorise', null),
            ('55:13', 'Memorise', 'Which of the favours...'),
            ('94:5', null, 'With hardship comes ease'),
          ]) {
            await tester.runAsync(
              () => repo.add(
                Bookmark(
                  verseKey: key,
                  createdAt: DateTime.now(),
                  note: note,
                  collection: collection,
                ),
              ),
            );
          }
          await _settle(tester);
        },
      ),
    ],
    overlays: [
      Positioned(
        right: 20,
        top: 438,
        child: _badge(Icons.edit_note, 'Your own notes'),
      ),
      Positioned(
        right: 20,
        top: 556,
        child: _badge(Icons.folder_outlined, 'Collections'),
      ),
    ],
  ),
];

/// Where the mushaf shot taps a verse, on the phone's screen.
const _mushafTap = Offset(240, 186);

// --- Rendering --------------------------------------------------------------

Future<List<_Phone>> _openPhones(
  WidgetTester tester,
  List<_App> apps,
  Map<String, Object> prefs,
) async {
  // Rendered through flutter_test, so the test-only preferences apply.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(prefs);
  return [
    for (final spec in apps)
      _Phone(
        spec,
        (await tester.runAsync(openBundledContentDb))!,
        inMemoryUserDb(),
        Directory.systemTemp.createTempSync('store_audio_'),
      ),
  ];
}

Future<void> _closePhones(WidgetTester tester, List<_Phone> phones) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
  await tester.runAsync(() async {
    for (final phone in phones) {
      await phone.close();
    }
  });
}

_App _withDay(_App app) => app.now == null
    ? app
    : _App(
        location: app.location,
        theme: app.theme,
        now: _hadithDay,
        prepare: app.prepare,
      );

void main() {
  setUpAll(() async {
    await _loadFonts();
    _hadithDay = await _findHadithDay();
  });

  for (final shot in _shots) {
    testWidgets('screenshot ${shot.file}', (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 1920)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final phones = await _openPhones(tester, [
        for (final app in shot.apps) _withDay(app),
      ], shot.prefs);
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        _canvas(
          shot: shot,
          phones: [for (final phone in phones) phone.build(prefs)],
        ),
      );
      await _settle(tester);
      for (final phone in phones) {
        await phone.spec.prepare?.call(tester, phone);
      }
      await expectLater(
        find.byType(Container).first,
        matchesGoldenFile('../../store/screenshots/${shot.file}.png'),
      );
      await _closePhones(tester, phones);
    });
  }

  testWidgets('feature graphic', (tester) async {
    tester.view
      ..physicalSize = const Size(2048, 1000)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final phones = await _openPhones(tester, [
      const _App(
        location: '/surah/36',
        theme: AppThemeMode.dark,
        prepare: _playYaseen,
      ),
      const _App(location: '/surah/1'),
    ], const {});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _FeatureGraphic(phones: [for (final p in phones) p.build(prefs)]),
    );
    await _settle(tester);
    for (final phone in phones) {
      await phone.spec.prepare?.call(tester, phone);
    }
    await expectLater(
      find.byType(_FeatureGraphic),
      matchesGoldenFile('../../store/feature_graphic_2x.png'),
    );
    await _closePhones(tester, phones);
  });
}

/// 1024 x 500: the mark, the name, what the app does, and the app itself.
class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.phones});

  /// The player, in the dark theme (behind), and the reader (in front).
  final List<Widget> phones;

  @override
  Widget build(BuildContext context) {
    Widget feature(IconData icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 21, color: _gold),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontFamily: _sans,
            fontWeight: FontWeight.w500,
            fontSize: 19,
            color: _cream.withValues(alpha: 0.92),
          ),
        ),
      ],
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: 1024,
        height: 500,
        clipBehavior: Clip.hardEdge,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF237259), _green, _greenDeep],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _StarLattice(
                  _gold.withValues(alpha: 0.13),
                  cell: 70,
                  fade: 1.1,
                ),
              ),
            ),
            Positioned(
              left: 470,
              top: -260,
              child: _glow(_gold.withValues(alpha: 0.22), 760),
            ),
            // The player behind, the reader in front, rising from below.
            Positioned(
              left: 800,
              top: 96,
              child: Transform.rotate(
                angle: 0.09,
                child: Transform.scale(
                  scale: 0.74,
                  alignment: Alignment.topLeft,
                  child: phones[0],
                ),
              ),
            ),
            Positioned(
              left: 600,
              top: 52,
              child: Transform.rotate(
                angle: -0.04,
                child: Transform.scale(
                  scale: 0.80,
                  alignment: Alignment.topLeft,
                  child: phones[1],
                ),
              ),
            ),
            Positioned(
              left: 72,
              top: 0,
              bottom: 0,
              width: 520,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      SizedBox(
                        width: 58,
                        height: 76,
                        child: CustomPaint(
                          painter: MihrabMarkPainter(color: _gold, scale: 1),
                        ),
                      ),
                      SizedBox(width: 20),
                      Text(
                        'Quran Urdu',
                        style: TextStyle(
                          fontFamily: _display,
                          fontSize: 74,
                          height: 1,
                          color: _cream,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'قرآن پاک، اردو ترجمہ کے ساتھ',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: _urdu,
                      fontSize: 30,
                      height: 2.1,
                      color: _gold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 26,
                    runSpacing: 14,
                    children: [
                      feature(Icons.translate, 'Urdu Tarjuma'),
                      feature(Icons.headphones, 'Tilawat'),
                      feature(Icons.auto_stories, 'Mushaf'),
                      feature(Icons.cloud_off, 'Offline'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
