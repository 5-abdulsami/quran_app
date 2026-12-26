import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/download/verified_download.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/app_loader.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/readable_width.dart';
import '../hadith/hadith_search_screen.dart';
import '../reader/verse_actions.dart';
import '../search/search_result_tile.dart';
import 'ask_providers.dart';

/// Smart search: a question in plain language ("who is Jesus?"),
/// answered with the verses and hadith closest to it in meaning. Works
/// offline once its pack is downloaded; until then, offers the download.
class AskScreen extends ConsumerStatefulWidget {
  const AskScreen({required this.initialQuery, super.key});

  final String initialQuery;

  @override
  ConsumerState<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends ConsumerState<AskScreen> {
  late final _field = TextEditingController(text: widget.initialQuery);
  late String _query = widget.initialQuery.trim();

  static const examples = [
    'Who is Jesus?',
    'Patience in hardship',
    'Rights of parents',
    'نماز کی فضیلت',
  ];

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _ask(String text) {
    _field
      ..text = text
      ..selection = TextSelection.collapsed(offset: text.length);
    dismissKeyboard();
    setState(() => _query = text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final installed = ref.watch(smartSearchInstalledProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: TextField(
          key: const ValueKey('ask-field'),
          controller: _field,
          enabled: installed,
          autofocus: installed && _query.isEmpty,
          onTapOutside: dismissKeyboard,
          textInputAction: TextInputAction.search,
          onSubmitted: _ask,
          decoration: InputDecoration(
            hintText: l10n.smartSearchHint,
            prefixIcon: const Icon(Icons.auto_awesome_outlined),
            isDense: true,
          ),
        ),
        actions: [
          if (installed)
            PopupMenuButton<void>(
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () => _confirmRemove(context),
                  child: Text(l10n.hadithRemove),
                ),
              ],
            ),
        ],
      ),
      body: switch ((installed, _query.isEmpty)) {
        (false, _) => const _DownloadOffer(),
        (true, true) => _Examples(onPick: _ask),
        (true, false) => _Answers(query: _query),
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        content: Text(l10n.hadithRemoveConfirm(l10n.smartSearch)),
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
      await ref.read(smartSearchDownloadsProvider.notifier).remove();
    }
  }
}

/// What smart search does, and its one-time download.
class _DownloadOffer extends ConsumerWidget {
  const _DownloadOffer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final download = ref.watch(smartSearchDownloadsProvider);
    final pack = ref.watch(semanticPackStoreProvider).pack;
    final size = '${(pack.bytes / (1024 * 1024)).toStringAsFixed(0)} MB';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        16,
        24,
        16,
        24,
      ).withSafeBottom(context),
      children: readableChildren([
        Icon(Icons.auto_awesome, size: 44, color: scheme.primary),
        const SizedBox(height: 16),
        Text(
          l10n.smartSearch,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.smartSearchIntro,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.smartSearchOffline(size),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        switch (download) {
          SmartSearchDownloading(:final progress) => Column(
            children: [
              LinearProgressIndicator(
                value: progress,
                borderRadius: BorderRadius.circular(2),
              ),
              const SizedBox(height: 8),
              Text(l10n.hadithDownloading((progress * 100).round())),
            ],
          ),
          SmartSearchInstalling() => Column(
            children: [
              LinearProgressIndicator(borderRadius: BorderRadius.circular(2)),
              const SizedBox(height: 8),
              Text(l10n.hadithPreparing),
            ],
          ),
          _ => Center(
            child: FilledButton.icon(
              key: const ValueKey('smart-search-download'),
              icon: const Icon(Icons.download),
              label: Text(l10n.hadithDownloadSize(size)),
              onPressed: ref
                  .read(smartSearchDownloadsProvider.notifier)
                  .download,
            ),
          ),
        },
        if (download case SmartSearchDownloadFailed(:final problem)) ...[
          const SizedBox(height: 12),
          Text(
            switch (problem) {
              DownloadProblem.offline => l10n.hadithDownloadOffline,
              DownloadProblem.unavailable => l10n.smartSearchUnavailable,
              DownloadProblem.damaged => l10n.hadithDownloadDamaged,
              DownloadProblem.noSpace => l10n.downloadNoSpace,
            },
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ]),
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: readableChildren([
        Text(l10n.smartSearchIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        Text(l10n.searchTry, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final example in _AskScreenState.examples)
              ActionChip(
                label: Text(example),
                onPressed: () => onPick(example),
              ),
          ],
        ),
      ]),
    );
  }
}

class _Answers extends ConsumerWidget {
  const _Answers({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final answers = ref.watch(askResultsProvider(query));

    Widget tileFor(AskAnswer answer) => switch (answer) {
      HadithAnswer(:final entry) => HadithResultTile(entry: entry),
      VerseAnswer(:final ayah) => switch (surahs.elementAtOrNull(
        ayah.surahNumber - 1,
      )) {
        null => const SizedBox.shrink(),
        final surah => SearchResultTile(
          key: SearchResultTile.keyFor(ayah.verseKey),
          ayah: ayah,
          surah: surah,
          terms: const [],
          onTap: () => context.push(
            AppRoutes.surah(ayah.surahNumber, ayah: ayah.ayahNumber),
          ),
          onLongPress: () => showVerseActions(
            context,
            ayah: ayah,
            surah: surah,
            showReadInContext: true,
          ),
        ),
      },
    };

    return switch (answers) {
      AsyncData(:final value) when value.answers.isEmpty => ErrorMessage(
        message: l10n.noResults(query),
      ),
      AsyncData(:final value) => ListView(
        key: const ValueKey('ask-results'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.zero.withSafeBottom(context),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              l10n.smartSearchDisclaimer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (value.correctedQuery case final corrected?)
            Padding(
              key: const ValueKey('ask-corrected'),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text.rich(
                TextSpan(
                  text: l10n.searchShowingResultsFor,
                  children: [
                    TextSpan(
                      text: ' $corrected',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 4),
          for (final answer in value.answers) ...[
            tileFor(answer),
            const Divider(indent: 16, endIndent: 16),
          ],
          if (value.missingCollections.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(
                l10n.smartSearchHadithMissing(
                  value.missingCollections
                      .map(l10n.hadithCollection)
                      .join(', '),
                ),
                style: theme.textTheme.bodySmall,
              ),
              onTap: () => context.push(AppRoutes.hadith),
            ),
          const SizedBox(height: 24),
        ],
      ),
      AsyncError() => ErrorMessage(
        onRetry: () => ref.invalidate(askResultsProvider(query)),
      ),
      _ => Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLoader(size: 36),
              const SizedBox(height: 12),
              Text(l10n.smartSearchSearching),
            ],
          ),
        ),
      ),
    };
  }
}
