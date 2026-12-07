import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A small gold flourish (✦ — ◆ — ✦) set above quoted Arabic.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.quranColors.ornament;
    Widget line() => Container(
      width: 22,
      height: 1.2,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: color.withValues(alpha: 0.7),
    );
    Widget diamond(double size) => Transform.rotate(
      angle: 0.785398, // 45°
      child: Container(width: size, height: size, color: color),
    );
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [diamond(4), line(), diamond(7), line(), diamond(4)],
      ),
    );
  }
}
