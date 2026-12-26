import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import '../../ui/theme/translation_typography.dart';
import 'hadith_actions.dart';
import 'hadith_providers.dart';
import 'hadith_widgets.dart';

/// Searches the downloaded collections by reference ("bukhari 2559",
/// "muslim 812a") or by words in Urdu, Arabic or English (and Roman Urdu,
/// as the Quran search does).
class HadithSearchScreen extends ConsumerStatefulWidget {
  const HadithSearchScreen({super.key});

  @override
  ConsumerState<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends ConsumerState<HadithSearchScreen> {
  final _query = TextEditingController();
  List<HadithEntry>? _results;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// Bumped per search, so a slow earlier search never replaces a newer one.
  var _generation = 0;

  Future<void> _search(String query) async {
    final generation = ++_generation;
    if (query.trim().isEmpty) return setState(() => _results = null);
    final store = ref.read(hadithStoreProvider);
    final installed = store.installed;
    // "bukhari 2812", "muslim 812a", or a bare number: that hadith first.
    final reference = parseHadithReference(query);
    final found = [
      if (reference case (:final collection, :final number))
        for (final c in HadithCollection.values)
          if (installed.contains(c) && (collection == null || collection == c))
            ...store.findAll(c, number),
    ];
    // A named reference is the whole query; words are searched otherwise.
    final words = reference?.collection != null
        ? const <HadithEntry>[]
        : await store.search(query, collections: installed);
    if (!mounted || generation != _generation) return;
    setState(
      () => _results = [
        ...found,
        for (final entry in words)
          if (!found.any(
            (f) => f.collection == entry.collection && f.number == entry.number,
          ))
            entry,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final installed = ref.watch(installedHadithProvider);
    final results = _results;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          key: const ValueKey('hadith-search-field'),
          controller: _query,
          autofocus: installed.isNotEmpty,
          enabled: installed.isNotEmpty,
          onTapOutside: dismissKeyboard,
          textInputAction: TextInputAction.search,
          onSubmitted: _search,
          decoration: InputDecoration(
            hintText: l10n.hadithSearchHint,
            border: InputBorder.none,
            filled: false,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.navSearch,
            icon: const Icon(Icons.search),
            onPressed: () => _search(_query.text),
          ),
        ],
      ),
      body: switch ((installed.isEmpty, results)) {
        (true, _) => _Message(l10n.hadithSearchNeedsDownload),
        (_, null) => const SizedBox.shrink(),
        (_, final list?) when list.isEmpty => _Message(l10n.hadithSearchEmpty),
        (_, final list?) => ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) => HadithResultTile(entry: list[index]),
        ),
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// A found hadith: its citation and grade, and the start of its text. A long
/// press opens its actions (copy, share, bookmark).
class HadithResultTile extends StatelessWidget {
  const HadithResultTile({required this.entry, this.onTap, super.key});

  final HadithEntry entry;

  /// Defaults to opening the hadith.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urdu = entry.urdu;
    return ListTile(
      key: ValueKey('hadith-result-${entry.collection.id}-${entry.number}'),
      title: Row(
        children: [
          Expanded(
            child: Text(
              entry.citation,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          HadithGradeChip(entry: entry),
        ],
      ),
      subtitle: Text(
        urdu ?? entry.english,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textDirection: urdu != null ? TextDirection.rtl : TextDirection.ltr,
        style: urdu != null
            ? TranslationTypography.style(
                context,
                language: 'ur',
                isRtl: true,
                fontSize: 15,
              )
            : null,
      ),
      onTap:
          onTap ??
          () => context.push(
            AppRoutes.hadithEntry(entry.collection, entry.number),
          ),
      onLongPress: () {
        dismissKeyboard();
        showHadithActions(context, entry);
      },
    );
  }
}
