import 'package:flutter/material.dart';

/// A [SelectionArea] for content that also reacts to taps: a tap handler
/// calls [clear] first, so tapping while text is selected only drops the
/// selection, as a tap does everywhere else.
class ClearableSelectionArea extends StatefulWidget {
  const ClearableSelectionArea({required this.child, super.key});

  final Widget child;

  /// Drops the selection of the area around [context]. False when there was
  /// nothing selected.
  static bool clear(BuildContext context) =>
      context
          .findAncestorStateOfType<_ClearableSelectionAreaState>()
          ?._clear() ??
      false;

  @override
  State<ClearableSelectionArea> createState() => _ClearableSelectionAreaState();
}

class _ClearableSelectionAreaState extends State<ClearableSelectionArea> {
  final _area = GlobalKey<SelectionAreaState>();
  bool _hasSelection = false;

  bool _clear() {
    if (!_hasSelection) return false;
    _area.currentState?.selectableRegion.clearSelection();
    _hasSelection = false;
    return true;
  }

  @override
  Widget build(BuildContext context) => SelectionArea(
    key: _area,
    onSelectionChanged: (content) =>
        _hasSelection = content?.plainText.isNotEmpty ?? false,
    child: widget.child,
  );
}
