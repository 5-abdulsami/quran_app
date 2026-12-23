import 'package:flutter/material.dart';

import '../system_ui.dart';
import '../theme/app_theme.dart';
import 'star_lattice.dart';

/// The app's deep green with its gold lattice of stars fading into it. Text
/// on it is [QuranColors.heroInk]; accents are [QuranColors.heroGold].
class HeroPattern extends StatelessWidget {
  const HeroPattern({
    required this.child,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.quranColors;
    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.heroStart, colors.heroEnd],
          ),
        ),
        child: CustomPaint(
          painter: StarLatticePainter(
            QuranColors.heroGold.withValues(alpha: 0.16),
            cell: 56,
            fade: 0.8,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// [HeroPattern] as a whole screen, with light system bar icons.
class HeroBackdrop extends StatelessWidget {
  const HeroBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SystemBarsRegion(
    style: SystemBars.splash,
    child: SizedBox.expand(child: HeroPattern(child: child)),
  );
}
