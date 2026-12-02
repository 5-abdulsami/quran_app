import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/mihrab_mark.dart';

/// The in-app loading screen.
///
/// A pixel-for-pixel continuation of the native launch screen: the same brand
/// green in every theme, and the same gold mark at the same size, dead centre
/// (see [MihrabMarkPainter.splashExtent]). A normal launch never shows it:
/// the system launch screen stays up until the app is ready (AppBootstrap).
/// It takes over, without a visible change, only when start-up is slow.
///
/// Only while the Quran is being installed (the first launch, or an update
/// that ships new text) does a slim gold progress line fade in below the mark,
/// with a line saying what is happening, without moving the mark. With
/// "reduce motion" on, nothing animates.
class LoadingSplash extends StatelessWidget {
  const LoadingSplash({this.installing = false, super.key});

  /// The Quran is being copied into place: show progress.
  final bool installing;

  /// Background shared with the native splash (flutter_native_splash.yaml).
  static const background = MihrabMarkPainter.brandGreen;

  static const _cream = Color(0xFFF6EFDD);

  /// How far below the screen's centre the progress sits: clear of the mark.
  static const double _progressOffset = 116;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SystemBarsRegion(
      style: SystemBars.splash,
      child: Scaffold(
        backgroundColor: background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const Center(
              child: CustomPaint(
                key: ValueKey('splash-mark'),
                size: Size.square(MihrabMarkPainter.splashExtent),
                painter: MihrabMarkPainter(
                  color: MihrabMarkPainter.brandGold,
                  scale: MihrabMarkPainter.splashScale,
                ),
              ),
            ),
            Center(
              child: Transform.translate(
                offset: const Offset(0, _progressOffset),
                child: AnimatedOpacity(
                  opacity: installing ? 1 : 0,
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 400),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 120,
                          child: LinearProgressIndicator(
                            key: const ValueKey('splash-progress'),
                            // Still, not looping, when motion is reduced.
                            value: installing && !reduceMotion ? null : 0,
                            minHeight: 2,
                            color: MihrabMarkPainter.brandGold,
                            backgroundColor: _cream.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.preparingQuran,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: _cream.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
