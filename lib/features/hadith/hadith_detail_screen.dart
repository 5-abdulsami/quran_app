import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/hadith/hadith_citation.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/hadith.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/readable_width.dart';
import '../../ui/widgets/selectable_paragraphs.dart';
import '../settings/settings_controller.dart';
import 'hadith_actions.dart';
import 'hadith_image.dart';
import 'hadith_providers.dart';
import 'hadith_widgets.dart';

/// One hadith, read in full, with the hadith before and after it in its
/// book a swipe away.
class HadithDetailScreen extends ConsumerStatefulWidget {
  const HadithDetailScreen({
    required this.collection,
    required this.number,
    super.key,
  });

  final HadithCollection collection;

  /// As sunnah.com numbers it ("1", "8a").
  final String number;

  @override
  ConsumerState<HadithDetailScreen> createState() => _HadithDetailScreenState();
}

class _HadithDetailScreenState extends ConsumerState<HadithDetailScreen> {
  final _selection = GlobalKey<SelectionAreaState>();
  PageController? _pages;
  int _index = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _shown(HadithEntry entry) => ref
      .read(lastHadithProvider.notifier)
      .save(entry.collection, entry.number);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final installed = ref
        .watch(installedHadithProvider)
        .contains(widget.collection);
    final opened = installed
        ? ref
              .watch(hadithStoreProvider)
              .byNumber(widget.collection, widget.number)
        : null;

    if (opened == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              installed
                  ? l10n.hadithNotFound(
                      l10n.hadithCollection(widget.collection),
                    )
                  : l10n.hadithNotDownloaded(
                      l10n.hadithCollection(widget.collection),
                    ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final book = ref.watch(
      hadithBookProvider((widget.collection, opened.book)),
    );
    final hadiths = book.hadiths;
    final chapters = {for (final c in book.chapters) c.id: c};
    if (_pages == null) {
      _index = hadiths
          .indexWhere((h) => h.sequence == opened.sequence)
          .clamp(0, hadiths.length - 1);
      _pages = PageController(initialPage: _index);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _shown(hadiths[_index]);
      });
    }
    final current = hadiths[_index];
    final bookmarked =
        ref
            .watch(hadithBookmarkKeysProvider)
            .value
            ?.contains('${current.collection.id}:${current.number}') ??
        false;

    return Scaffold(
      appBar: AppBar(
        // The number large, the collection under it: both always fit.
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.number, key: const ValueKey('hadith-number')),
            Text(
              l10n.hadithCollection(current.collection),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.display,
            icon: const Icon(Icons.text_fields),
            onPressed: () => showHadithDisplaySheet(context),
          ),
          IconButton(
            key: const ValueKey('hadith-bookmark'),
            tooltip: bookmarked ? l10n.removeBookmark : l10n.bookmarkHadith,
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_add_outlined,
            ),
            onPressed: () => _toggleBookmark(current),
          ),
          PopupMenuButton<void>(
            key: const ValueKey('hadith-menu'),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => _share(current),
                child: Text(l10n.share),
              ),
              PopupMenuItem(
                onTap: () => showHadithImage(context, current),
                child: Text(l10n.shareAsImage),
              ),
              PopupMenuItem(
                onTap: () => _copy(current),
                child: Text(l10n.copy),
              ),
              PopupMenuItem(
                onTap: () =>
                    ref.read(externalLinkLauncherProvider)(current.source),
                child: Text(l10n.verifySource),
              ),
            ],
          ),
        ],
      ),
      // Everything on the page can be selected and copied. Around the pages,
      // never inside one: an area inside would take the sideways swipe.
      body: SelectionArea(
        key: _selection,
        child: PageView.builder(
          key: const ValueKey('hadith-pages'),
          controller: _pages,
          itemCount: hadiths.length,
          onPageChanged: (index) {
            _selection.currentState?.selectableRegion
              ?..hideToolbar()
              ..clearSelection();
            setState(() => _index = index);
            _shown(hadiths[index]);
          },
          itemBuilder: (context, index) => _HadithPage(
            entry: hadiths[index],
            chapter: chapters[hadiths[index].chapter],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleBookmark(HadithEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = await ref
        .read(hadithBookmarkRepositoryProvider)
        .toggle(entry.collection, entry.number);
    messenger.showToast(added ? l10n.bookmarkAdded : l10n.bookmarkRemoved);
  }

  /// The texts shown, with the citation and the sunnah.com link.
  String _payload(HadithEntry entry) {
    final s = ref.read(settingsControllerProvider);
    return hadithPayload(
      arabic: s.hadithArabic ? entry.arabic : null,
      // Arabic alone when that is all the reader shows.
      translation: s.hadithArabic && !s.hadithUrdu && !s.hadithEnglish
          ? null
          : hadithTranslation(s, entry),
      citation: entry.citation,
      source: entry.source,
    );
  }

  Future<void> _copy(HadithEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _payload(entry)));
    messenger.showToast(l10n.copied);
  }

  Future<void> _share(HadithEntry entry) => SharePlus.instance
      .share(ShareParams(text: _payload(entry), subject: entry.citation))
      .then((_) {});
}

class _HadithPage extends StatelessWidget {
  const _HadithPage({required this.entry, required this.chapter});

  final HadithEntry entry;
  final HadithChapter? chapter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chapter = this.chapter;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return ListView(
      key: ValueKey('hadith-page-${entry.number}'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: readableChildren([
        SelectableParagraphs(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.hadithBookNumber(entry.book)}'
                      '${chapter == null || chapter.number.isEmpty ? '' : ' · ${l10n.hadithChapter} ${chapter.number}'}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  HadithGradeChip(entry: entry),
                ],
              ),
              if (chapter != null &&
                  (chapter.arabic.isNotEmpty ||
                      chapter.english.isNotEmpty)) ...[
                const SizedBox(height: 8),
                if (chapter.arabic.isNotEmpty)
                  HadithArabicText(chapter.arabic, fontSize: 26),
                if (chapter.english.isNotEmpty)
                  Text(
                    chapter.english,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
              const Divider(height: 28),
              HadithTexts(entry: entry),
              const SizedBox(height: 16),
              Text(
                l10n.hadithTranslationCredit(
                  _englishTranslator(entry.collection),
                  _urduTranslator(entry.collection),
                ),
                style: muted,
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

String _englishTranslator(HadithCollection collection) => switch (collection) {
  HadithCollection.bukhari => 'Muhammad Muhsin Khan',
  HadithCollection.muslim => 'Abdul Hamid Siddiqui',
};

String _urduTranslator(HadithCollection collection) => switch (collection) {
  HadithCollection.bukhari => 'Maulana Muhammad Dawood Raz',
  HadithCollection.muslim => 'Sultan Mahmood Jalalpuri',
};
