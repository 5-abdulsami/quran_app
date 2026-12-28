import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/dua.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/translation_text.dart';
import '../hadith/hadith_widgets.dart';
import '../settings/settings_controller.dart';

/// "Sahih al-Bukhari 6306", "Sunan Abi Dawud 5088 (Sahih)", "Quran 2:255".
String duaCitation(AppLocalizations l10n, DuaReference reference) {
  final name = switch (reference.source) {
    DuaSource.quran => l10n.duaQuran,
    DuaSource.bukhari => l10n.sahihBukhari,
    DuaSource.muslim => l10n.sahihMuslim,
    DuaSource.abudawud => l10n.duaAbuDawud,
    DuaSource.tirmidhi => l10n.duaTirmidhi,
    DuaSource.ibnmajah => l10n.duaIbnMajah,
    DuaSource.nasaikubra => l10n.duaNasaiKubra,
    DuaSource.ibnhibban => l10n.duaIbnHibban,
  };
  final graded =
      reference.source != DuaSource.quran && !reference.source.isSahihByName;
  return '$name ${reference.number}${graded ? ' (${l10n.gradeSahih})' : ''}';
}

/// A dua as copied and shared: its texts, then every reference and a link to
/// check the first at.
String duaPayload(AppLocalizations l10n, Dua dua) => [
  dua.title.of(l10n.localeName),
  dua.arabic,
  dua.urdu,
  dua.english,
  '${dua.references.map((r) => duaCitation(l10n, r)).join(' · ')}'
      '\n${dua.references.first.link}',
].join('\n\n');

/// One dua: what it is for, the Arabic, Urdu and English, and its reference.
class DuaCard extends ConsumerWidget {
  const DuaCard(this.dua, {required this.said, this.onCount, super.key});

  final Dua dua;

  /// How often it was said so far.
  final int said;

  /// Counts one more; null when the dua has no number of times.
  final VoidCallback? onCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final sizes = ref.watch(
      settingsControllerProvider.select(
        (s) => (arabic: s.arabicFontSize, translation: s.translationFontSize),
      ),
    );
    final note = dua.note?.of(l10n.localeName);
    final times = dua.times;

    return Card(
      key: ValueKey('dua-${dua.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    dua.title.of(l10n.localeName),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (times != null)
                  _Counter(said: said, times: times, onTap: onCount),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: 4),
              Text(
                note,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              decoration: BoxDecoration(
                color: context.quranColors.sourceBackground,
                border: Border.all(
                  color: context.quranColors.ornament.withValues(alpha: 0.35),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: dua.isQuran
                  ? _VerseText(dua.arabic, fontSize: sizes.arabic)
                  : HadithArabicText(dua.arabic, fontSize: sizes.arabic),
            ),
            const SizedBox(height: 12),
            TranslationText(
              dua.urdu,
              language: 'ur',
              isRtl: true,
              fontSize: sizes.translation,
            ),
            const SizedBox(height: 10),
            TranslationText(
              dua.english,
              language: 'en',
              isRtl: false,
              fontSize: sizes.translation,
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      spacing: 14,
                      children: [
                        for (final reference in dua.references)
                          _Reference(reference),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.copy,
                  icon: Icon(Icons.content_copy, size: 20, color: muted),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(
                      ClipboardData(text: duaPayload(l10n, dua)),
                    );
                    messenger.showToast(l10n.copied);
                  },
                ),
                IconButton(
                  tooltip: l10n.share,
                  icon: Icon(Icons.share_outlined, size: 20, color: muted),
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: duaPayload(l10n, dua),
                      subject: dua.title.of(l10n.localeName),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A reference that opens: a verse in the app, a hadith on its web page.
class _Reference extends ConsumerWidget {
  const _Reference(this.reference);

  final DuaReference reference;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final verse = reference.verse;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => verse == null
          ? ref.read(externalLinkLauncherProvider)(reference.link)
          : context.push(AppRoutes.surah(verse.surah, ayah: verse.ayah)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          duaCitation(AppLocalizations.of(context), reference),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// How many times to say the dua; a tap counts one.
class _Counter extends StatelessWidget {
  const _Counter({required this.said, required this.times, this.onTap});

  final int said;
  final int times;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = said >= times;
    final color = done ? scheme.onPrimary : scheme.primary;
    return Semantics(
      button: true,
      hint: done ? l10n.duaCounterRestart : null,
      child: Material(
        color: done ? scheme.primary : scheme.primary.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('dua-counter'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  Icon(
                    done ? Icons.check : Icons.touch_app_outlined,
                    size: 18,
                    color: color,
                  ),
                  Text(
                    said == 0 || done ? l10n.duaTimes(times) : '$said / $times',
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Quran's own words, in the Uthmani text's font, with the ornament at
/// each verse's end drawn by the font that puts the number inside it.
class _VerseText extends StatelessWidget {
  const _VerseText(this.text, {required this.fontSize});

  final String text;
  final double fontSize;

  static final _verseEnd = RegExp('\u06dd[\u0660-\u0669]+');

  /// The space before a pause sign or a verse's end, neither of which may
  /// start a line.
  static final _bound = RegExp(' (?=[\u06d6-\u06dd])');

  @override
  Widget build(BuildContext context) {
    final colors = context.quranColors;
    final spans = <InlineSpan>[];
    text
        .replaceAll(_bound, '\u00a0')
        .splitMapJoin(
          _verseEnd,
          onMatch: (match) {
            spans.add(
              TextSpan(
                text: match[0],
                style: TextStyle(
                  fontFamily: QuranTypography.ornamentFamily,
                  color: colors.ornament,
                ),
              ),
            );
            return '';
          },
          onNonMatch: (part) {
            spans.add(TextSpan(text: part));
            return '';
          },
        );
    return Text.rich(
      TextSpan(children: spans),
      textDirection: TextDirection.rtl,
      locale: QuranTypography.locale,
      style: QuranTypography.style(
        // The text is the Uthmani one, whichever font the reader picked.
        font: QuranFonts.of(QuranFont.scheherazadeNew),
        fontSize: fontSize * 0.9,
        color: colors.quranText,
      ),
    );
  }
}
