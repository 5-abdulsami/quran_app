import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/quran_typography.dart';

/// A surah's or juz's Arabic name at the end of its row: on one line, made
/// smaller where large text would leave the row's other texts no room.
class ArabicName extends StatelessWidget {
  const ArabicName(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: min(140, MediaQuery.sizeOf(context).width * 0.32),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        name,
        textDirection: TextDirection.rtl,
        locale: QuranTypography.locale,
        softWrap: false,
        style: TextStyle(
          fontFamily: QuranTypography.fontOf(context).family,
          fontSize: 22,
          height: 1.6,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}
