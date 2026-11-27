import 'package:flutter/material.dart';

import '../../core/text/highlight.dart';
import '../theme/translation_typography.dart';
import 'highlighted_text.dart';

/// A translation (or hadith text) in its own direction, script and font.
///
/// Every translation in the app is drawn through this widget, so a script's
/// font, size and leading can never differ between screens.
class TranslationText extends StatelessWidget {
  const TranslationText(
    this.text, {
    required this.language,
    required this.isRtl,
    required this.fontSize,
    this.color,
    this.maxLines,
    this.highlights = const [],
    this.label,
    super.key,
  });

  final String text;

  /// ISO code of the text's language, e.g. `ur`.
  final String language;
  final bool isRtl;
  final double fontSize;
  final Color? color;
  final int? maxLines;

  /// Search matches to mark.
  final List<TextSlice> highlights;

  /// A small caption above the text, e.g. the edition's name.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final direction = isRtl ? TextDirection.rtl : TextDirection.ltr;
    final script = TranslationTypography.scriptFor(
      language: language,
      isRtl: isRtl,
      urduFont: TranslationFontScope.of(context),
    );
    final style = TranslationTypography.style(
      context,
      language: language,
      isRtl: isRtl,
      fontSize: fontSize,
      base: theme.textTheme.bodyLarge?.copyWith(
        color: color ?? theme.colorScheme.onSurface.withValues(alpha: 0.92),
      ),
    );

    final body = HighlightedText(
      // Same length, so search highlight offsets still line up.
      TranslationTypography.displayText(text, script),
      highlights: highlights,
      maxLines: maxLines,
      textDirection: direction,
      locale: Locale(language),
      style: style,
    );

    return Directionality(
      textDirection: direction,
      child: label == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                body,
              ],
            ),
    );
  }
}
