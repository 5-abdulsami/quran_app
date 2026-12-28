import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/dua.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/system_ui.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/theme/quran_typography.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/hero_backdrop.dart';
import '../../ui/widgets/ornament_divider.dart';
import '../../ui/widgets/readable_width.dart';

final duaCategoriesProvider = FutureProvider<List<DuaCategory>>(
  (ref) => ref.watch(duasRepositoryProvider).categories(),
);

IconData _iconOf(DuaCategory category) => switch (category.id) {
  'morning' => Icons.wb_twilight,
  'sleep' => Icons.bedtime_outlined,
  'home' => Icons.home_outlined,
  'prayer' => Icons.mosque_outlined,
  'after-prayer' => Icons.task_alt,
  'illness' => Icons.healing_outlined,
  'provision' => Icons.savings_outlined,
  'hardship' => Icons.support_outlined,
  'forgiveness' => Icons.favorite_outline,
  'family' => Icons.family_restroom,
  _ => Icons.wb_sunny_outlined,
};

/// Authentic duas from the Quran and hadith, by category.
class DuasScreen extends ConsumerWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.duas)),
      body: AsyncValueView(
        value: ref.watch(duaCategoriesProvider),
        data: (categories) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            24,
          ).withSafeBottom(context),
          itemCount: categories.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => ReadableWidth(
            child: i == 0 ? const _Header() : _CategoryCard(categories[i - 1]),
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
            'الأدعية الصحيحة',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            locale: QuranTypography.locale,
            style: TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: 34,
              height: 1.8,
              color: QuranColors.heroGold,
            ),
          ),
          Text(
            AppLocalizations.of(context).duasSource,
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard(this.category);

  final DuaCategory category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: ValueKey('dua-category-${category.id}'),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(_iconOf(category), size: 22, color: scheme.primary),
          ),
        ),
        title: Text(
          category.title.of(l10n.localeName),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(l10n.duasCount(category.duas.length)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.duaCategory(category.id)),
      ),
    );
  }
}
