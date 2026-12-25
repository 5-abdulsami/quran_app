import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/quran/citation.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/theme/translation_typography.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../../ui/widgets/quran_text.dart';
import '../../ui/widgets/social_accounts.dart';
import '../../ui/widgets/star_lattice.dart';

/// The looks a shared verse image comes in.
enum VerseImageStyle {
  green(
    top: Color(0xFF237259),
    bottom: Color(0xFF103A2D),
    text: Color(0xFFF6EFDD),
    accent: MihrabMarkPainter.brandGold,
  ),
  cream(
    top: Color(0xFFFBF8F0),
    bottom: Color(0xFFEDE3CC),
    text: Color(0xFF1B1915),
    accent: Color(0xFF1F6650),
  ),
  night(
    top: Color(0xFF22201C),
    bottom: Color(0xFF121110),
    text: Color(0xFFF1ECE1),
    accent: MihrabMarkPainter.brandGold,
  );

  const VerseImageStyle({
    required this.top,
    required this.bottom,
    required this.text,
    required this.accent,
  });

  final Color top;
  final Color bottom;
  final Color text;
  final Color accent;
}

/// A verse, or a passage of consecutive verses, as a picture to share: the
/// Arabic in the reader's Quran font, its translation, the reference in
/// Arabic, and the app's mark, on the brand's background. Always [size];
/// long passages are scaled down to fit.
class VerseImage extends StatelessWidget {
  const VerseImage({
    required this.ayahs,
    required this.surah,
    required this.translation,
    required this.style,
    required this.appName,
    super.key,
  });

  /// Consecutive verses of [surah]; never empty.
  final List<Ayah> ayahs;
  final Surah surah;

  /// Shown under the Arabic, if any.
  final AyahTranslation? translation;
  final VerseImageStyle style;
  final String appName;

  /// In logical pixels; exported at 3x: 1080 x 1350, a 4:5 portrait.
  static const size = Size(360, 450);
  static const exportScale = 3.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.quranColors;
    final length = ayahs.fold(0, (n, a) => n + a.displayText.length);
    final (arabicSize, translationSize) = switch (length) {
      < 70 => (30.0, 17.0),
      < 180 => (25.0, 15.0),
      _ => (21.0, 13.5),
    };
    final t = translation;

    // The app's own Quran text, in this card's colours.
    final card = Theme(
      data: theme.copyWith(
        extensions: [
          colors.copyWith(quranText: style.text, ornament: style.accent),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final ayah in ayahs)
            QuranText.ayah(
              ayah,
              fontSize: arabicSize,
              textAlign: TextAlign.center,
            ),
          if (t != null) ...[
            const SizedBox(height: 6),
            Container(
              width: 56,
              height: 1.5,
              color: style.accent.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 10),
            _Translation(t, fontSize: translationSize, color: style.text),
            // Nastaliq strokes reach below the last line's box.
            const SizedBox(height: 14),
          ],
        ],
      ),
    );

    return ShareImageFrame(
      style: style,
      reference: arabicPassageReference(
        surah,
        ayahs.first.ayahNumber,
        ayahs.last.ayahNumber,
      ),
      appName: appName,
      child: card,
    );
  }
}

/// "سُورَةُ البَقَرَةِ · 255", or "… · 255–257" for a passage: shared
/// pictures name the surah in Arabic, whatever the app's language; the
/// verse numbers stay in English digits.
String arabicPassageReference(Surah surah, int fromAyah, int toAyah) {
  final verses = fromAyah == toAyah ? '$fromAyah' : '$fromAyah–$toAyah';
  return '${surah.nameArabic} · $verses';
}

/// The frame every shared picture has: the brand's background and pattern,
/// the reference (in Arabic) at the top, [child] centred and scaled down to fit, and the
/// app's mark, name and social accounts at the foot. Always [VerseImage.size].
class ShareImageFrame extends StatelessWidget {
  const ShareImageFrame({
    required this.style,
    required this.reference,
    required this.appName,
    required this.child,
    super.key,
  });

  final VerseImageStyle style;
  final String reference;
  final String appName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const size = VerseImage.size;
    return SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [style.top, style.bottom],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: StarLatticePainter(
                  style.accent.withValues(alpha: 0.10),
                  cell: 48,
                  fade: 0.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
              child: Column(
                children: [
                  Text(
                    reference,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    locale: QuranTypography.locale,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'ScheherazadeNew',
                      color: style.accent,
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      locale: QuranTypography.locale,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: size.width - 48, child: child),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 23,
                        child: CustomPaint(
                          painter: MihrabMarkPainter(color: style.accent),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        appName,
                        style: TextStyle(
                          color: style.text.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  SocialHandles(color: style.text.withValues(alpha: 0.75)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Translation extends StatelessWidget {
  const _Translation(
    this.translation, {
    required this.fontSize,
    required this.color,
  });

  final AyahTranslation translation;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = translation;
    final script = TranslationTypography.scriptFor(
      language: t.language,
      isRtl: t.isRtl,
      urduFont: TranslationFontScope.of(context),
    );
    return Text(
      TranslationTypography.displayText(t.text, script),
      textAlign: TextAlign.center,
      textDirection: t.isRtl ? TextDirection.rtl : TextDirection.ltr,
      style: TranslationTypography.style(
        context,
        language: t.language,
        isRtl: t.isRtl,
        fontSize: fontSize,
        base: TextStyle(color: color),
      ),
    );
  }
}

/// Shares a PNG. Overridden in tests.
final verseImageSharerProvider =
    Provider<
      Future<void> Function(
        Uint8List png, {
        required String name,
        required String text,
      })
    >(
      (ref) =>
          (png, {required name, required text}) => SharePlus.instance
              .share(
                ShareParams(
                  files: [XFile.fromData(png, mimeType: 'image/png')],
                  fileNameOverrides: [name],
                  text: text,
                ),
              )
              .then((_) {}),
    );

/// Previews [ayahs] (one verse, or consecutive verses of [surah]) as an
/// image, in a choice of looks, and shares it.
Future<void> showVerseImage(
  BuildContext context, {
  required List<Ayah> ayahs,
  required Surah surah,
}) {
  final first = ayahs.first;
  final last = ayahs.last;
  final translation = _passageTranslation(ayahs);
  final l10n = AppLocalizations.of(context);
  final verses = first.ayahNumber == last.ayahNumber
      ? '${first.ayahNumber}'
      : '${first.ayahNumber}-${last.ayahNumber}';
  return showShareImageSheet(
    context,
    fileName: 'quran-${first.surahNumber}-$verses.png',
    text: passagePayload(
      surah: first.surahNumber,
      fromAyah: first.ayahNumber,
      toAyah: last.ayahNumber,
      surahName: surah.nameSimple,
    ),
    optionLabel: translation == null ? null : l10n.showTranslation,
    optionInitially: true,
    image: (style, withTranslation) => VerseImage(
      ayahs: ayahs,
      surah: surah,
      translation: withTranslation ? translation : null,
      style: style,
      appName: l10n.appTitle,
    ),
  );
}

/// The Urdu translation (else the first one shown) of [ayahs], joined into
/// one paragraph; null when none is shown.
AyahTranslation? _passageTranslation(List<Ayah> ayahs) {
  final all = ayahs.first.translations;
  final chosen =
      all.where((t) => t.language == 'ur').firstOrNull ?? all.firstOrNull;
  if (chosen == null) return null;
  return AyahTranslation(
    editionId: chosen.editionId,
    language: chosen.language,
    isRtl: chosen.isRtl,
    text: [
      for (final ayah in ayahs)
        for (final t in ayah.translations)
          if (t.editionId == chosen.editionId) t.text,
    ].join(' '),
  );
}

/// Previews a picture in a choice of looks, with one optional part on or
/// off ([optionLabel], e.g. the translation), and shares it as [fileName]
/// with [text].
Future<void> showShareImageSheet(
  BuildContext context, {
  required String fileName,
  required String text,
  required Widget Function(VerseImageStyle style, bool option) image,
  String? optionLabel,
  bool optionInitially = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _ShareImageSheet(
    fileName: fileName,
    text: text,
    image: image,
    optionLabel: optionLabel,
    optionInitially: optionInitially,
  ),
);

class _ShareImageSheet extends ConsumerStatefulWidget {
  const _ShareImageSheet({
    required this.fileName,
    required this.text,
    required this.image,
    required this.optionLabel,
    required this.optionInitially,
  });

  final String fileName;
  final String text;
  final Widget Function(VerseImageStyle style, bool option) image;
  final String? optionLabel;
  final bool optionInitially;

  @override
  ConsumerState<_ShareImageSheet> createState() => _ShareImageSheetState();
}

class _ShareImageSheetState extends ConsumerState<_ShareImageSheet> {
  final _image = GlobalKey();
  var _style = VerseImageStyle.green;
  late var _option = widget.optionInitially;
  var _sharing = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sharing = true);
    try {
      final boundary =
          _image.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: VerseImage.exportScale);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await ref.read(verseImageSharerProvider)(
        data!.buffer.asUint8List(),
        name: widget.fileName,
        text: widget.text,
      );
      navigator.pop();
    } on Object {
      messenger.showToast(l10n.shareImageFailed);
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final optionLabel = widget.optionLabel;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: FittedBox(
                child: RepaintBoundary(
                  key: _image,
                  child: KeyedSubtree(
                    key: const ValueKey('verse-image'),
                    child: widget.image(_style, _option),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<VerseImageStyle>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: VerseImageStyle.green,
                  label: Text(l10n.imageStyleGreen),
                ),
                ButtonSegment(
                  value: VerseImageStyle.cream,
                  label: Text(l10n.imageStyleCream),
                ),
                ButtonSegment(
                  value: VerseImageStyle.night,
                  label: Text(l10n.imageStyleNight),
                ),
              ],
              selected: {_style},
              onSelectionChanged: (s) => setState(() => _style = s.single),
            ),
            if (optionLabel != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(optionLabel),
                value: _option,
                onChanged: (v) => setState(() => _option = v),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('share-image'),
                onPressed: _sharing ? null : _share,
                icon: const Icon(Icons.share),
                label: Text(l10n.share),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
