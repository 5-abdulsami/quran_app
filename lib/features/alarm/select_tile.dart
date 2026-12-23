import 'package:flutter/material.dart';

/// One of a row of choices: filled when [selected]. Used for the days and
/// for the ways to turn the alarm off, so that they look and work alike.
class SelectTile extends StatelessWidget {
  const SelectTile({
    required this.selected,
    required this.onTap,
    required this.label,
    this.semanticsLabel,
    this.icon,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
    super.key,
  });

  final bool selected;
  final VoidCallback onTap;
  final String label;

  /// Read out instead of [label].
  final String? semanticsLabel;
  final IconData? icon;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: padding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final icon?) ...[
                    Icon(icon, size: 26, color: ink),
                    const SizedBox(height: 6),
                  ],
                  // Shrinks a little rather than cut a longer word short.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
