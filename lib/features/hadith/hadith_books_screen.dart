import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/input_dialog.dart';
import '../../ui/widgets/number_medallion.dart';
import 'hadith_providers.dart';

/// A collection's books, and Go to hadith by number.
class HadithBooksScreen extends ConsumerWidget {
  const HadithBooksScreen({required this.collection, super.key});

  final HadithCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = l10n.hadithCollection(collection);
    final installed = ref.watch(installedHadithProvider).contains(collection);
    final books = installed
        ? watchHadithBooks(ref, collection)
        : const <HadithBook>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          if (installed)
            IconButton(
              key: const ValueKey('go-to-hadith'),
              tooltip: l10n.goToHadith,
              icon: const Icon(Icons.search),
              onPressed: () => _goToHadith(context, ref),
            ),
        ],
      ),
      body: !installed
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.hadithNotDownloaded(name),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              itemCount: books.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, index) {
                final book = books[index];
                return ListTile(
                  key: ValueKey('hadith-book-${book.id}'),
                  leading: NumberMedallion(book.id),
                  title: Text(book.name),
                  subtitle: Text(
                    l10n.hadithCount(book.count),
                    style: theme.textTheme.bodySmall,
                  ),
                  onTap: () =>
                      context.push(AppRoutes.hadithBook(collection, book.id)),
                );
              },
            ),
    );
  }

  Future<void> _goToHadith(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final number = await showDialog<String>(
      context: context,
      builder: (_) => const _GoToHadithDialog(),
    );
    if (number == null || number.trim().isEmpty) return;
    final entry = ref.read(hadithStoreProvider).find(collection, number);
    if (entry == null) {
      messenger.showToast(
        l10n.hadithNotFound(l10n.hadithCollection(collection)),
      );
      return;
    }
    await router.push(AppRoutes.hadithEntry(collection, entry.number));
  }
}

class _GoToHadithDialog extends StatefulWidget {
  const _GoToHadithDialog();

  @override
  State<_GoToHadithDialog> createState() => _GoToHadithDialogState();
}

class _GoToHadithDialogState extends State<_GoToHadithDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void done() => Navigator.pop(context, _controller.text);
    return InputDialog(
      title: Text(l10n.goToHadith),
      content: TextField(
        key: const ValueKey('go-to-hadith-field'),
        controller: _controller,
        autofocus: true,
        onTapOutside: dismissKeyboard,
        textInputAction: TextInputAction.go,
        onSubmitted: (_) => done(),
        decoration: InputDecoration(hintText: l10n.goToHadithHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: done, child: Text(l10n.goTo)),
      ],
    );
  }
}
