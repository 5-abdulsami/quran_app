import 'package:flutter/material.dart';

/// A dialog with a field to type in. Where the keyboard leaves little height
/// (a phone held sideways) it gives up its title and margins, so that the
/// field stays in view above the buttons.
class InputDialog extends StatelessWidget {
  const InputDialog({
    required this.title,
    required this.content,
    required this.actions,
    this.contentPadding,
    super.key,
  });

  /// Less height than this, above the keyboard, is little.
  static const double _short = 260;

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        _short;
    return AlertDialog(
      scrollable: true,
      insetPadding: short
          ? const EdgeInsets.symmetric(horizontal: 40, vertical: 4)
          : null,
      actionsPadding: short ? const EdgeInsets.fromLTRB(24, 0, 24, 4) : null,
      titlePadding: short ? EdgeInsets.zero : null,
      title: Visibility(visible: !short, child: title),
      contentPadding:
          contentPadding ??
          (short ? const EdgeInsets.fromLTRB(24, 12, 24, 4) : null),
      content: content,
      actions: actions,
    );
  }
}
