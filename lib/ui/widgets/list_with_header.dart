import 'package:flutter/material.dart';

/// A list under a header (a search field, filters). The header stays in
/// view, except on a short screen (a phone held sideways, split screen) or
/// with very large text: there it scrolls away with the list, which would
/// otherwise have no room.
class ListWithHeader extends StatelessWidget {
  const ListWithHeader({required this.header, required this.child, super.key});

  /// The least screen height that keeps the header in view, at the usual
  /// text size.
  static const double _tall = 480;

  final List<Widget> header;

  /// The list; it must scroll with the page (no controller of its own).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The whole screen's height: the keyboard does not change it, so typing
    // in the header never swaps the layout.
    final tall =
        MediaQuery.sizeOf(context).height >=
        MediaQuery.textScalerOf(context).scale(_tall);
    if (tall) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...header,
          Expanded(child: child),
        ],
      );
    }
    return NestedScrollView(
      headerSliverBuilder: (_, _) => [SliverList.list(children: header)],
      body: child,
    );
  }
}
