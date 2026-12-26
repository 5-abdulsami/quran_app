import 'package:flutter/material.dart';

import '../../core/quran/attribution.dart';
import '../../domain/models/translation_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import 'attribution_text.dart';

/// A translation's credit, kept short beside the text ("— Saheeh
/// International"), with the full licence-required credit one tap away.
///
/// The full credits also stay on About & Sources.
class TranslationCredit extends StatelessWidget {
  const TranslationCredit(this.edition, {super.key});

  final TranslationEdition edition;

  String _fullCredit(AppLocalizations l10n) => creditLine(
    translatorName: edition.translator,
    sourceName: edition.name,
    attribution: edition.attribution,
    translatedBy: l10n.translatedBy,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Flexible(
          child: Text(
            '— ${edition.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ),
        IconButton(
          tooltip: l10n.sourceDetails,
          visualDensity: VisualDensity.compact,
          iconSize: 16,
          color: muted,
          icon: const Icon(Icons.info_outline),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              scrollable: true,
              title: Text(edition.name),
              content: AttributionText(_fullCredit(l10n)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.close),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
