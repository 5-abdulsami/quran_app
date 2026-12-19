import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/hadith/hadith_citation.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../domain/models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/translate_icon.dart';
import '../settings/settings_controller.dart';
import 'hadith_image.dart';
import 'hadith_providers.dart';

/// The translations of [entry] the reader shows; the one there is when they
/// show none.
String hadithTranslation(AppSettings settings, HadithEntry entry) {
  final urdu = entry.urdu;
  final shown = [
    if (settings.hadithUrdu && urdu != null) urdu,
    if (settings.hadithEnglish && entry.english.isNotEmpty) entry.english,
  ];
  return shown.isEmpty ? urdu ?? entry.english : shown.join('\n\n');
}

/// Opens a hadith's actions: copy, share, bookmark. The same long-press menu
/// a verse has in a list (showVerseActions).
///
/// Copied and shared text always ends with the citation and its link.
Future<void> showHadithActions(BuildContext context, HadithEntry entry) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _HadithActionsSheet(entry: entry),
    );

class _HadithActionsSheet extends ConsumerWidget {
  const _HadithActionsSheet({required this.entry});

  final HadithEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final bookmarked =
        ref
            .watch(hadithBookmarkKeysProvider)
            .value
            ?.contains('${entry.collection.id}:${entry.number}') ??
        false;
    final translation = hadithTranslation(
      ref.watch(settingsControllerProvider),
      entry,
    );

    String payload({String? arabic, String? translation}) => hadithPayload(
      arabic: arabic,
      translation: translation,
      citation: entry.citation,
      source: entry.source,
    );

    Future<void> copy(String text) async {
      Navigator.of(context).pop();
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showToast(l10n.copied);
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                '${l10n.hadithCollection(entry.collection)} ${entry.number}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            ListTile(
              key: const ValueKey('hadith-copy-arabic'),
              leading: const Icon(Icons.content_copy),
              title: Text(l10n.copyArabic),
              onTap: () => copy(payload(arabic: entry.arabic)),
            ),
            ListTile(
              key: const ValueKey('hadith-copy-translation'),
              leading: const TranslateIcon(),
              title: Text(l10n.copyTranslation),
              onTap: () => copy(payload(translation: translation)),
            ),
            ListTile(
              key: const ValueKey('hadith-copy-both'),
              leading: const Icon(Icons.copy_all),
              title: Text(l10n.copyBoth),
              onTap: () =>
                  copy(payload(arabic: entry.arabic, translation: translation)),
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(l10n.share),
              onTap: () {
                Navigator.of(context).pop();
                SharePlus.instance.share(
                  ShareParams(
                    text: payload(
                      arabic: entry.arabic,
                      translation: translation,
                    ),
                    subject: entry.citation,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(l10n.shareAsImage),
              onTap: () {
                // The screen underneath opens it: this sheet is closing.
                final host = Navigator.of(context).context;
                Navigator.of(context).pop();
                showHadithImage(host, entry);
              },
            ),
            ListTile(
              leading: Icon(
                bookmarked
                    ? Icons.bookmark_remove
                    : Icons.bookmark_add_outlined,
              ),
              title: Text(
                bookmarked ? l10n.removeBookmark : l10n.bookmarkHadith,
              ),
              onTap: () async {
                final repo = ref.read(hadithBookmarkRepositoryProvider);
                Navigator.of(context).pop();
                final added = await repo.toggle(entry.collection, entry.number);
                messenger.showToast(
                  added ? l10n.bookmarkAdded : l10n.bookmarkRemoved,
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
