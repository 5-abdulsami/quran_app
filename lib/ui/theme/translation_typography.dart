import 'package:flutter/widgets.dart';

import '../../domain/models/app_settings.dart';

/// Makes the reader's Urdu font choice available to every translation.
class TranslationFontScope extends InheritedWidget {
  const TranslationFontScope({
    required this.urduFont,
    required super.child,
    super.key,
  });

  final UrduFont urduFont;

  static UrduFont of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TranslationFontScope>()
          ?.urduFont ??
      AppSettings.defaults.urduFont;

  @override
  bool updateShouldNotify(TranslationFontScope oldWidget) =>
      oldWidget.urduFont != urduFont;
}

/// How one script of translation text is set: family, size and leading.
@immutable
class TranslationScriptStyle {
  const TranslationScriptStyle({
    required this.scale,
    required this.lineHeight,
    this.family,
  });

  /// Bundled family, or null for the device's font.
  final String? family;

  /// Multiplies the chosen translation size, so every script reads at the
  /// same apparent size.
  final double scale;
  final double lineHeight;
}

/// Typography for translations (and hadith text), in every script.
///
/// The single place a translation's family, size and leading are decided:
/// every screen goes through [TranslationTypography.style].
abstract final class TranslationTypography {
  /// The bundled Nastaliq family (pubspec.yaml).
  static const nastaliqFamily = 'NotoNastaliqUrdu';

  /// Latin and other left-to-right scripts. Generous leading, as on the web
  /// (`leading-[1.8]`).
  static const latin = TranslationScriptStyle(scale: 1, lineHeight: 1.7);

  /// Arabic-script translations in the device's Naskh font read smaller than
  /// Latin text at the same size, and need more room for their marks.
  static const naskh = TranslationScriptStyle(scale: 1.15, lineHeight: 2);

  /// Nastaliq's slanted, stacked joins reach far above and below the
  /// baseline, so it needs the most leading of all.
  static const nastaliq = TranslationScriptStyle(
    family: nastaliqFamily,
    scale: 1.05,
    lineHeight: 2.3,
  );

  /// The style for a translation in [language].
  static TranslationScriptStyle scriptFor({
    required String language,
    required bool isRtl,
    required UrduFont urduFont,
  }) {
    if (!isRtl) return latin;
    if (language == 'ur' && urduFont == UrduFont.nastaliq) return nastaliq;
    return naskh;
  }

  /// [text] as drawn in [script]. Nastaliq fonts have no spacing "high
  /// hamza" (U+0674), which some Urdu sources use for the izafat on heh
  /// (رشتہٴ); the standard spelling is the combining hamza above (U+0654),
  /// which the font joins into the proper ۂ. Nothing else changes.
  static String displayText(String text, TranslationScriptStyle script) =>
      identical(script, nastaliq)
      ? text.replaceAll(_highHamza, _hamzaAbove)
      : text;

  static const _highHamza = '\u0674';
  static const _hamzaAbove = '\u0654';

  /// [base] at the reader's [fontSize], set for [language].
  static TextStyle style(
    BuildContext context, {
    required String language,
    required bool isRtl,
    required double fontSize,
    TextStyle? base,
  }) {
    final script = scriptFor(
      language: language,
      isRtl: isRtl,
      urduFont: TranslationFontScope.of(context),
    );
    return (base ?? const TextStyle()).copyWith(
      fontFamily: script.family,
      fontSize: fontSize * script.scale,
      height: script.lineHeight,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }
}
