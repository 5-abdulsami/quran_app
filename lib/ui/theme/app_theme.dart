import 'package:flutter/material.dart';

import '../../domain/models/app_settings.dart';
import '../system_ui.dart';

/// Colours with a Quran-specific meaning, kept distinct in every theme.
///
/// Mirrors the web app's design tokens: quoted source text sits on a warm,
/// bordered "paper" surface; the accent is a deep, desaturated green used for
/// links and focus, never as a large fill.
@immutable
class QuranColors extends ThemeExtension<QuranColors> {
  const QuranColors({
    required this.quranText,
    required this.sourceBackground,
    required this.sourceBorder,
    required this.marker,
    required this.highlight,
    required this.ornament,
    required this.heroStart,
    required this.heroEnd,
  });

  /// Quranic text. Highest contrast in the theme.
  final Color quranText;

  /// Background of quoted source blocks (ayah detail, header basmalah).
  final Color sourceBackground;
  final Color sourceBorder;

  /// Juz / hizb / page markers: present but quiet.
  final Color marker;

  /// Briefly tints the ayah a reader just navigated to.
  final Color highlight;

  /// Ornamental framing (surah header, basmalah frame, medallions).
  final Color ornament;

  /// The deep green gradient of the home header card, under light text
  /// ([heroInk]) in every theme.
  final Color heroStart;
  final Color heroEnd;

  /// Text on the hero gradient, and its gold accent.
  static const heroInk = Color(0xFFF6F1E2);
  static const heroGold = Color(0xFFE3C57E);

  @override
  QuranColors copyWith({
    Color? quranText,
    Color? sourceBackground,
    Color? sourceBorder,
    Color? marker,
    Color? highlight,
    Color? ornament,
    Color? heroStart,
    Color? heroEnd,
  }) => QuranColors(
    quranText: quranText ?? this.quranText,
    sourceBackground: sourceBackground ?? this.sourceBackground,
    sourceBorder: sourceBorder ?? this.sourceBorder,
    marker: marker ?? this.marker,
    highlight: highlight ?? this.highlight,
    ornament: ornament ?? this.ornament,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
  );

  @override
  QuranColors lerp(QuranColors? other, double t) {
    if (other == null) return this;
    return QuranColors(
      quranText: Color.lerp(quranText, other.quranText, t)!,
      sourceBackground: Color.lerp(
        sourceBackground,
        other.sourceBackground,
        t,
      )!,
      sourceBorder: Color.lerp(sourceBorder, other.sourceBorder, t)!,
      marker: Color.lerp(marker, other.marker, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      ornament: Color.lerp(ornament, other.ornament, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

/// Convenience accessor: `context.quranColors`.
extension QuranColorsContext on BuildContext {
  QuranColors get quranColors => Theme.of(this).extension<QuranColors>()!;
}

/// The palette for one theme. All text/background pairs meet WCAG AA (4.5:1).
class _Palette {
  const _Palette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.error,
    required this.quran,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkMuted;
  final Color outline;
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color error;
  final QuranColors quran;
}

const _light = _Palette(
  brightness: Brightness.light,
  background: Color(0xFFFBFAF6),
  surface: Color(0xFFFFFFFF),
  surfaceMuted: Color(0xFFF2F0EA),
  ink: Color(0xFF221F1A),
  inkMuted: Color(0xFF5C574F),
  outline: Color(0xFFD9D5CC),
  accent: Color(0xFF1F6650),
  onAccent: Color(0xFFFFFFFF),
  accentContainer: Color(0xFFDDEFE7),
  onAccentContainer: Color(0xFF0E3A2D),
  error: Color(0xFFA8322A),
  quran: QuranColors(
    quranText: Color(0xFF15120E),
    sourceBackground: Color(0xFFFCF9F1),
    sourceBorder: Color(0xFFE0D7C4),
    marker: Color(0xFF6E685E),
    highlight: Color(0x331F6650),
    ornament: Color(0xFFB08D4A),
    heroStart: Color(0xFF2A735B),
    heroEnd: Color(0xFF15463A),
  ),
);

const _dark = _Palette(
  brightness: Brightness.dark,
  // Night: a deep green-navy rather than plain grey.
  background: Color(0xFF0F1B1D),
  surface: Color(0xFF172628),
  surfaceMuted: Color(0xFF203235),
  ink: Color(0xFFEAE7DE),
  inkMuted: Color(0xFFA3B0AC),
  outline: Color(0xFF2C3F42),
  accent: Color(0xFF7CC8AC),
  onAccent: Color(0xFF07241B),
  accentContainer: Color(0xFF1E3D35),
  onAccentContainer: Color(0xFFCDEBDD),
  error: Color(0xFFF0A49B),
  quran: QuranColors(
    quranText: Color(0xFFF3F1EA),
    sourceBackground: Color(0xFF162729),
    sourceBorder: Color(0xFF3A4234),
    marker: Color(0xFF9DABA7),
    highlight: Color(0x337CC8AC),
    ornament: Color(0xFFC9A764),
    heroStart: Color(0xFF24493F),
    heroEnd: Color(0xFF132D28),
  ),
);

const _sepia = _Palette(
  brightness: Brightness.light,
  background: Color(0xFFF4ECD8),
  surface: Color(0xFFFAF4E4),
  surfaceMuted: Color(0xFFECE2C9),
  ink: Color(0xFF3A2E1F),
  inkMuted: Color(0xFF65553F),
  outline: Color(0xFFD6C7A4),
  accent: Color(0xFF2F5E4C),
  onAccent: Color(0xFFFFFFFF),
  accentContainer: Color(0xFFDDE5CF),
  onAccentContainer: Color(0xFF1C3A2E),
  error: Color(0xFF9A2F24),
  quran: QuranColors(
    quranText: Color(0xFF2B2014),
    sourceBackground: Color(0xFFF8F0DC),
    sourceBorder: Color(0xFFD9C79F),
    marker: Color(0xFF6E5E46),
    highlight: Color(0x332F5E4C),
    ornament: Color(0xFF9C7A3C),
    heroStart: Color(0xFF356B56),
    heroEnd: Color(0xFF1B3F33),
  ),
);

/// Builds the app's [ThemeData] for each [AppThemeMode].
abstract final class AppTheme {
  /// Corner radius of cards and other large surfaces.
  static const double _radius = 20;

  /// Text fields are pills.
  static const double _fieldRadius = 28;

  // Built once: a ThemeData is costly to build, and a new instance on every
  // rebuild would make every widget that reads the theme rebuild too.
  static final ThemeData _lightTheme = _build(_light);
  static final ThemeData _darkTheme = _build(_dark);
  static final ThemeData _sepiaTheme = _build(_sepia);

  static ThemeData light() => _lightTheme;
  static ThemeData dark() => _darkTheme;
  static ThemeData sepia() => _sepiaTheme;

  static ThemeData _build(_Palette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      primaryContainer: p.accentContainer,
      onPrimaryContainer: p.onAccentContainer,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: p.accentContainer,
      onSecondaryContainer: p.onAccentContainer,
      tertiary: p.quran.ornament,
      onTertiary: p.onAccent,
      error: p.error,
      onError: p.surface,
      surface: p.background,
      onSurface: p.ink,
      onSurfaceVariant: p.inkMuted,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.outline,
      outlineVariant: p.outline,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      extensions: [p.quran],
    );

    return base.copyWith(
      // Light, modern transitions: fade-forwards on Android, the native
      // slide on iOS.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        // Keeps the last action (e.g. Settings) off the screen edge.
        actionsPadding: const EdgeInsetsDirectional.only(end: 8),
        systemOverlayStyle: SystemBars.styleFor(p.brightness),
      ),
      // Soft, borderless cards lifted by a faint warm shadow.
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: p.brightness == Brightness.dark ? 0 : 1.5,
        shadowColor: p.ink.withValues(alpha: 0.18),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.outline.withValues(alpha: 0.6),
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        // A soft pill behind the selected icon only.
        indicatorColor: p.accent.withValues(alpha: 0.14),
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        height: 66,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? p.accent
                : p.inkMuted,
          ),
        ),
        // A label never spills past its tab.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => base.textTheme.labelMedium?.copyWith(
            overflow: TextOverflow.ellipsis,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.accent
                : p.inkMuted,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: p.outline.withValues(alpha: 0.7)),
        backgroundColor: p.surface,
        selectedColor: p.accentContainer,
        shape: const StadiumBorder(),
      ),
      // Pill-shaped switches (Surahs | Juz, Quran | Hadith).
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(
            BorderSide(color: p.outline.withValues(alpha: 0.7)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? p.accentContainer
                : p.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? p.onAccentContainer
                : p.inkMuted,
          ),
          textStyle: WidgetStatePropertyAll(
            base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      // Pill-shaped fields with no outline until focused.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: BorderSide(color: p.outline.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: BorderSide(color: p.outline.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.surfaceMuted,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
    );
  }

  /// The light-family theme for a mode (sepia replaces light when chosen).
  static ThemeData lightFor(AppThemeMode mode) =>
      mode == AppThemeMode.sepia ? sepia() : light();

  /// Maps the app's four-way choice onto Flutter's [ThemeMode].
  static ThemeMode themeModeFor(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light || AppThemeMode.sepia => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}
