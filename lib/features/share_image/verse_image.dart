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
import '../../ui/theme/translation_typography.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/mihrab_mark.dart';
import '../../ui/widgets/quran_text.dart';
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

/// A verse as a picture to share: the Arabic in the reader's Quran font,
/// its translation, the reference, and the app's mark, on the brand's
/// background. Always [size]; long verses are scaled down to fit.
class VerseImage extends StatelessWidget {
  const VerseImage({
    required this.ayah,
    required this.surah,
    required this.translation,
    required this.style,
    required this.appName,
    super.key,
  });

  final Ayah ayah;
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
    final length = ayah.displayText.length;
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
                    '${surah.nameSimple} · ${ayah.verseKey}',
                    style: TextStyle(
                      color: style.accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: size.width - 48, child: card),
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

/// Previews [ayah] as an image, in a choice of looks, and shares it.
Future<void> showVerseImage(
  BuildContext context, {
  required Ayah ayah,
  required Surah surah,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _VerseImageSheet(ayah: ayah, surah: surah),
);

class _VerseImageSheet extends ConsumerStatefulWidget {
  const _VerseImageSheet({required this.ayah, required this.surah});

  final Ayah ayah;
  final Surah surah;

  @override
  ConsumerState<_VerseImageSheet> createState() => _VerseImageSheetState();
}

class _VerseImageSheetState extends ConsumerState<_VerseImageSheet> {
  final _image = GlobalKey();
  var _style = VerseImageStyle.green;
  var _withTranslation = true;
  var _sharing = false;

  /// Urdu first, else the first translation the reader shows.
  AyahTranslation? get _translation {
    final all = widget.ayah.translations;
    return all.where((t) => t.language == 'ur').firstOrNull ?? all.firstOrNull;
  }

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
      final ayah = widget.ayah;
      await ref.read(verseImageSharerProvider)(
        data!.buffer.asUint8List(),
        name: 'quran-${ayah.surahNumber}-${ayah.ayahNumber}.png',
        text: versePayload(
          surah: ayah.surahNumber,
          ayah: ayah.ayahNumber,
          surahName: widget.surah.nameSimple,
        ),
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
    final translation = _translation;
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
                  child: VerseImage(
                    key: const ValueKey('verse-image'),
                    ayah: widget.ayah,
                    surah: widget.surah,
                    translation: _withTranslation ? translation : null,
                    style: _style,
                    appName: l10n.appTitle,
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
            if (translation != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.showTranslation),
                value: _withTranslation,
                onChanged: (v) => setState(() => _withTranslation = v),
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
