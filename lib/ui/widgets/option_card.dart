import 'package:flutter/material.dart';

/// One choice in a picker sheet: a bordered card, tinted when [selected].
/// Shared by the font and language pickers, so that they look alike.
class OptionCard extends StatelessWidget {
  const OptionCard({
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 4),
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
