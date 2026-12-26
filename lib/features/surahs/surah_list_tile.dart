import 'package:flutter/material.dart';

import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/l10n_labels.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/widgets/number_medallion.dart';

/// One row of the surah index (also used in search results).
///
/// The Arabic name is the plain name in Amiri Quran, not a calligraphic glyph:
/// at list size the calligraphy is an illegible smudge (as the web notes).
class SurahListTile extends StatelessWidget {
  const SurahListTile({
    required this.surah,
    required this.onTap,
    this.onLongPress,
    this.audioSaved = false,
    super.key,
  });

  final Surah surah;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Its recitation is saved for offline listening.
  final bool audioSaved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: NumberMedallion(surah.number),
      title: Text(
        surah.nameSimple,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      // Two fixed lines, so no phrase is broken and every row is even.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            surah.nameTranslated,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  '${l10n.revelationShort(surah.revelationPlace)} · '
                  '${l10n.versesCount(surah.ayahCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (audioSaved)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Icon(
                    Icons.download_done,
                    size: 16,
                    color: theme.colorScheme.primary,
                    semanticLabel: l10n.downloaded,
                  ),
                ),
            ],
          ),
        ],
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 140),
        child: Text(
          surah.nameArabic,
          textDirection: TextDirection.rtl,
          locale: QuranTypography.locale,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: TextStyle(
            fontFamily: QuranTypography.fontOf(context).family,
            fontSize: 22,
            height: 1.6,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
