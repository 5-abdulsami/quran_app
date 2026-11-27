import 'package:flutter/widgets.dart';

/// Centres [child] and caps its width, so lines of text stay a comfortable
/// length on tablets, foldables and landscape phones. On a phone held upright
/// it changes nothing.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({required this.child, this.maxWidth = max, super.key});

  /// About 70 characters of translation at the default size.
  static const double max = 720;

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      // Always the full (capped) width, so content keeps its own start
      // alignment instead of shrinking to fit and being centred.
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// [children] of a scrolling list, each capped by [ReadableWidth].
List<Widget> readableChildren(List<Widget> children) => [
  for (final child in children) ReadableWidth(child: child),
];
