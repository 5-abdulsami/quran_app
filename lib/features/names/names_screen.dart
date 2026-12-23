import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/divine_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/system_ui.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/theme/translation_typography.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/hero_backdrop.dart';
import '../../ui/widgets/number_medallion.dart';
import '../../ui/widgets/ornament_divider.dart';
import '../../ui/widgets/readable_width.dart';

final divineNamesProvider = FutureProvider<List<DivineName>>(
  (ref) => ref.watch(divineNamesRepositoryProvider).all(),
);

const _arabicFont = 'ScheherazadeNew';

/// The 99 Names of Allah, each with its Urdu and English meaning.
class NamesScreen extends ConsumerWidget {
  const NamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.namesOfAllah)),
      body: AsyncValueView(
        value: ref.watch(divineNamesProvider),
        // The names and meanings can be selected and copied.
        data: (names) => SelectionArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              24,
            ).withSafeBottom(context),
            itemCount: names.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => ReadableWidth(
              child: i == 0 ? const _Header() : _NameCard(names[i - 1]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => HeroPattern(
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        children: [
          const OrnamentDivider(),
          const Text(
            'الأسماء الحسنى',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            locale: QuranTypography.locale,
            style: TextStyle(
              fontFamily: _arabicFont,
              fontSize: 34,
              height: 1.8,
              color: QuranColors.heroGold,
            ),
          ),
          Text(
            AppLocalizations.of(context).namesSource,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: QuranColors.heroInk.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One Name: Latin letters and English on one side, the Arabic and Urdu on
/// the other, each side in its own reading direction.
class _NameCard extends StatelessWidget {
  const _NameCard(this.name);

  final DivineName name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final urdu = TranslationTypography.scriptFor(
      language: 'ur',
      isRtl: true,
      urduFont: TranslationFontScope.of(context),
    );
    return Card(
      key: ValueKey('name-${name.number}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
        // The same in every app language: Latin left, Arabic right.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              NumberMedallion(name.number, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.latin,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name.english,
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      name.arabic,
                      textDirection: TextDirection.rtl,
                      locale: QuranTypography.locale,
                      style: TextStyle(
                        fontFamily: _arabicFont,
                        fontSize: 27,
                        height: 1.6,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      TranslationTypography.displayText(name.urdu, urdu),
                      textDirection: TextDirection.rtl,
                      style: TranslationTypography.style(
                        context,
                        language: 'ur',
                        isRtl: true,
                        fontSize: 15,
                        base: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
