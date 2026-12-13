import 'package:flutter/material.dart';

import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/keyboard.dart';

/// Asks for a bookmark's note. Returns the text (blank clears it), or null
/// when cancelled.
Future<String?> showNoteDialog(BuildContext context, {String? current}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: current),
    );

/// Asks which collection to file a bookmark under: one of [existing], a new
/// one, or none. Returns `(name,)`, `(null,)` for none, or null when
/// cancelled.
Future<(String?,)?> showCollectionDialog(
  BuildContext context, {
  required String? current,
  required List<String> existing,
}) => showDialog<(String?,)>(
  context: context,
  builder: (_) => _CollectionDialog(current: current, existing: existing),
);

class _CollectionDialog extends StatefulWidget {
  const _CollectionDialog({required this.current, required this.existing});

  final String? current;
  final List<String> existing;

  @override
  State<_CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<_CollectionDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pop(String? name) => Navigator.of(context).pop((name,));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.collection),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in widget.existing)
              ListTile(
                leading: Icon(
                  name == widget.current ? Icons.folder : Icons.folder_outlined,
                ),
                title: Text(name),
                selected: name == widget.current,
                onTap: () => _pop(name),
              ),
            if (widget.current != null)
              ListTile(
                leading: const Icon(Icons.folder_off_outlined),
                title: Text(l10n.noCollection),
                onTap: () => _pop(null),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: TextField(
                key: const ValueKey('new-collection'),
                controller: _name,
                onTapOutside: dismissKeyboard,
                maxLength: Bookmark.maxCollectionLength,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.newCollection,
                  hintText: l10n.newCollectionHint,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) _pop(value);
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : () => _pop(_name.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({this.initial});
  final String? initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.initial == null ? l10n.addNote : l10n.editNote),
      content: TextField(
        onTapOutside: dismissKeyboard,
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        maxLength: 500,
        decoration: InputDecoration(hintText: l10n.note),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
