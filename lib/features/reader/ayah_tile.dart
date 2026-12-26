import 'package:flutter/material.dart';

import '../../domain/models/ayah.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/number_medallion.dart';
import '../../ui/widgets/quran_text.dart';
import '../../ui/widgets/selectable_paragraphs.dart';
import '../../ui/widgets/translation_text.dart';

/// Whether a verse is the one being recited.
enum AyahRecitation { idle, playing, paused }

/// One verse: the same widget in the surah reader and the juz reader.
///
/// A quiet header (the verse number in the mihrab medallion, then play and
/// the actions menu), the Arabic, then each translation. Juz, hizb and page
/// changes are not stamped on the verse: the reader draws them as divider
/// rows between verses (see [MarkerDivider]).
///
/// Layout choices that matter for Arabic (as in the web's ayah-row.tsx):
///   - the Arabic is its own right-to-left block, never inline with Latin
///     text, so the bidi algorithm has nothing to get wrong;
///   - it is left ragged rather than justified;
///   - line height is generous, since marks extend well above and below the
///     baseline.
class AyahTile extends StatelessWidget {
  const AyahTile({
    required this.ayah,
    required this.surah,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.onActions,
    this.onTap,
    this.onLongPress,
    this.onOpenDetail,
    this.editionNames = const {},
    this.highlighted = false,
    this.bookmarked = false,
    this.onPlay,
    this.recitation = AyahRecitation.idle,
    super.key,
  });

  final Ayah ayah;
  final Surah surah;
  final double arabicFontSize;
  final double translationFontSize;

  /// Opens the verse-actions sheet (the ⋯ button).
  final VoidCallback onActions;

  /// Tapping anywhere on the verse that is not a button.
  final VoidCallback? onTap;

  /// Long-pressing the verse beside its texts: on them, a long press selects
  /// text.
  final VoidCallback? onLongPress;

  /// Tapping the verse number.
  final VoidCallback? onOpenDetail;

  /// Edition id → display name; names are shown when there are several
  /// translations, so the reader can tell them apart.
  final Map<String, String> editionNames;

  /// Briefly true for the verse the reader just navigated to.
  final bool highlighted;
  final bool bookmarked;

  /// Starts (or, for the verse being recited, pauses and resumes) recitation.
  /// No play button when null.
  final VoidCallback? onPlay;
  final AyahRecitation recitation;

  /// Stable key for a verse's tile, used by tests and scrolling.
  static Key keyFor(String verseKey) => ValueKey('ayah-$verseKey');

  /// Stable key for a verse's number button.
  static Key numberKeyFor(String verseKey) => ValueKey('ayah-number-$verseKey');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.quranColors;

    return Semantics(
      container: true,
      label: l10n.verseSemantics(surah.nameSimple, ayah.ayahNumber),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          // Screen readers have the ⋯ button for the same sheet.
          excludeFromSemantics: true,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            color: highlighted || recitation != AyahRecitation.idle
                ? colors.highlight
                : Colors.transparent,
            child: _LongPressBehind(
              onLongPress: onLongPress,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 20),
                child: SelectableParagraphs(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Tooltip(
                            message: l10n.openDetail,
                            child: InkResponse(
                              key: numberKeyFor(ayah.verseKey),
                              onTap: onOpenDetail,
                              radius: 24,
                              child: Semantics(
                                button: true,
                                label: '${l10n.openDetail} ${ayah.verseKey}',
                                excludeSemantics: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: NumberMedallion(
                                    ayah.ayahNumber,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: switch (ayah.sajdahType) {
                                final sajdah? => _SajdahBadge(
                                  label: l10n.sajdah(sajdah),
                                ),
                                null => const SizedBox.shrink(),
                              },
                            ),
                          ),
                          if (bookmarked)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Icon(
                                Icons.bookmark,
                                size: 20,
                                color: theme.colorScheme.primary,
                                semanticLabel: l10n.bookmarkVerse,
                              ),
                            ),
                          if (onPlay case final onPlay?)
                            IconButton(
                              icon: Icon(
                                recitation == AyahRecitation.playing
                                    ? Icons.pause_circle_outline
                                    : Icons.play_circle_outline,
                              ),
                              tooltip: recitation == AyahRecitation.playing
                                  ? l10n.pause
                                  : l10n.playFromHere,
                              onPressed: onPlay,
                            ),
                          IconButton(
                            icon: const Icon(Icons.more_horiz),
                            tooltip: l10n.verseActions,
                            onPressed: onActions,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 4,
                          end: 12,
                        ),
                        child: QuranText.ayah(ayah, fontSize: arabicFontSize),
                      ),
                      for (final translation in ayah.translations)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 4,
                            top: 12,
                            end: 12,
                          ),
                          child: TranslationText(
                            translation.text,
                            language: translation.language,
                            isRtl: translation.isRtl,
                            fontSize: translationFontSize,
                            label: ayah.translations.length > 1
                                ? editionNames[translation.editionId]
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Listens for a long press behind [child]: only where [child] has nothing of
/// its own under the finger, such as a text or a button.
class _LongPressBehind extends StatelessWidget {
  const _LongPressBehind({required this.onLongPress, required this.child});

  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onLongPress: switch (onLongPress) {
            null => null,
            final action => () {
              Feedback.forLongPress(context);
              action();
            },
          },
        ),
      ),
      child,
    ],
  );
}

/// Where a juz, hizb or page begins: a labelled rule between two verses,
/// like the margin notes of a printed mushaf.
class MarkerDivider extends StatelessWidget {
  const MarkerDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = context.quranColors.marker;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      // The label wraps rather than overflows at large text sizes, always
      // leaving some rule on both sides.
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            const Expanded(child: Divider()),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.75,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
      ),
    );
  }
}

class _SajdahBadge extends StatelessWidget {
  const _SajdahBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}
