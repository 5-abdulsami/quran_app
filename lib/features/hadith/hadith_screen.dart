import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/hadith/hadith_catalog.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/widgets/readable_width.dart';
import 'hadith_providers.dart';
import 'hadith_widgets.dart';

/// The Hadith tab: where the reader left off, and the collections, each
/// downloaded when the reader asks for it.
class HadithScreen extends ConsumerWidget {
  const HadithScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = watchLastHadith(ref);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navHadith),
        actions: [
          IconButton(
            tooltip: l10n.navSearch,
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.hadithSearch),
          ),
          const SettingsAction(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: readableChildren([
          if (last != null) ...[
            Card(
              key: const ValueKey('hadith-continue'),
              color: theme.colorScheme.primaryContainer,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Icon(
                  Icons.menu_book,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.continueReading),
                subtitle: Text(
                  '${l10n.hadithCollection(last.collection)} ${last.number}',
                ),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () => context.push(
                  AppRoutes.hadithEntry(last.collection, last.number),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          for (final collection in HadithCollection.values) ...[
            _CollectionCard(collection: collection),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.hadithCollectionsCredit,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ]),
      ),
    );
  }
}

/// One collection: its name and compiler, and Download, its progress, or
/// (once on the device) the way in.
class _CollectionCard extends ConsumerWidget {
  const _CollectionCard({required this.collection});

  final HadithCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pack = HadithCatalog.packs[collection]!;
    final installed = ref.watch(installedHadithProvider).contains(collection);
    final download = ref.watch(hadithDownloadsProvider)[collection];
    final downloads = ref.read(hadithDownloadsProvider.notifier);
    final name = l10n.hadithCollection(collection);
    final books = installed ? watchHadithBooks(ref, collection) : null;
    final count = books?.fold(0, (sum, b) => sum + b.count) ?? pack.hadithCount;

    // Beside the name: the menu, or how the download is going.
    final Widget? side = switch ((installed, download)) {
      (true, _) => PopupMenuButton<void>(
        key: ValueKey('hadith-menu-${collection.id}'),
        itemBuilder: (_) => [
          PopupMenuItem(
            onTap: () => _confirmRemove(context, ref),
            child: Text(l10n.hadithRemove),
          ),
        ],
      ),
      (_, HadithDownloading(:final progress)) => Text(
        l10n.hadithDownloading((progress * 100).round()),
        style: theme.textTheme.labelMedium,
      ),
      (_, HadithInstalling()) => Text(
        l10n.hadithPreparing,
        style: theme.textTheme.labelMedium,
      ),
      _ => null,
    };
    // Under it, so the name keeps the card's width: Download.
    final Widget? below = installed || side != null
        ? null
        : FilledButton.tonalIcon(
            key: ValueKey('hadith-download-${collection.id}'),
            icon: const Icon(Icons.download, size: 18),
            label: Text(l10n.hadithDownloadSize(_megabytes(pack.bytes))),
            onPressed: () => downloads.download(collection),
          );

    return Card(
      key: ValueKey('hadith-collection-${collection.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: installed
            ? () => context.push(AppRoutes.hadithCollection(collection))
            : null,
        onLongPress: installed ? () => _confirmRemove(context, ref) : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          hadithCompiler(l10n, collection),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (count > 0)
                          Text(
                            installed
                                ? '${l10n.hadithCount(count)} · ${l10n.downloaded}'
                                : l10n.hadithCount(count),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (side != null) ...[const SizedBox(width: 12), side],
                ],
              ),
              if (below != null) ...[
                const SizedBox(height: 12),
                Align(alignment: AlignmentDirectional.centerEnd, child: below),
              ],
              if (download case HadithDownloading(:final progress)) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  borderRadius: BorderRadius.circular(2),
                ),
              ] else if (download is HadithInstalling) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(borderRadius: BorderRadius.circular(2)),
              ] else if (download case HadithDownloadFailed(
                :final problem,
              )) ...[
                const SizedBox(height: 8),
                Text(
                  switch (problem) {
                    HadithDownloadProblem.offline => l10n.hadithDownloadOffline,
                    HadithDownloadProblem.unavailable =>
                      l10n.hadithDownloadUnavailable,
                    HadithDownloadProblem.damaged => l10n.hadithDownloadDamaged,
                    HadithDownloadProblem.noSpace => l10n.downloadNoSpace,
                  },
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          l10n.hadithRemoveConfirm(l10n.hadithCollection(collection)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.hadithRemove),
          ),
        ],
      ),
    );
    if (remove ?? false) {
      ref.read(hadithDownloadsProvider.notifier).remove(collection);
    }
  }
}

/// "5.4 MB".
String _megabytes(int bytes) =>
    bytes <= 0 ? '' : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
