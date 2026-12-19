import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SelectedContent;

/// Copies the separate texts under [child] on separate lines.
///
/// A [SelectionArea] joins the texts of a selection with nothing between
/// them, so an Arabic text and its translation would run into each other.
/// Use inside a [SelectionArea]; without one it does nothing.
class SelectableParagraphs extends StatefulWidget {
  const SelectableParagraphs({required this.child, super.key});

  final Widget child;

  @override
  State<SelectableParagraphs> createState() => _SelectableParagraphsState();
}

class _SelectableParagraphsState extends State<SelectableParagraphs> {
  final _delegate = _ParagraphsDelegate();

  @override
  void dispose() {
    _delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SelectionContainer.maybeOf(context) == null
      ? widget.child
      : SelectionContainer(delegate: _delegate, child: widget.child);
}

class _ParagraphsDelegate extends StaticSelectionContainerDelegate {
  @override
  SelectedContent? getSelectedContent() {
    final texts = [
      for (final selectable in selectables)
        ?selectable.getSelectedContent()?.plainText,
    ].where((text) => text.isNotEmpty);
    return texts.isEmpty ? null : SelectedContent(plainText: texts.join('\n'));
  }
}
