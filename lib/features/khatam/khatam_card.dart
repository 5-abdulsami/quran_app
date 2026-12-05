import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../router.dart';
import '../daily/daily_providers.dart';
import 'khatam_controller.dart';
import 'khatam_screen.dart';

/// The home screen's Khatam card: an invitation to plan one, the next
/// reading of the plan running, or the plan's completion.
class KhatamCard extends ConsumerWidget {
  const KhatamCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plan = ref.watch(khatamControllerProvider);
    final today = ref.watch(todayProvider);
    final next = plan?.next;

    void open() => context.push(AppRoutes.khatam);

    final Widget content;
    if (plan == null) {
      content = Row(
        children: [
          Icon(Icons.flag_outlined, color: scheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.khatamPlanner, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  l10n.khatamPromo,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      );
    } else if (next == null) {
      content = Row(
        children: [
          Icon(Icons.workspace_premium, color: scheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              l10n.khatamComplete,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KhatamProgressRing(plan: plan, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.khatamPlanner} · '
                      '${l10n.khatamDayOf(plan.dayOn(today), plan.days)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    KhatamPaceChip(pace: plan.paceOn(today)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
          const Divider(height: 24),
          KhatamNextReading(plan: plan, portion: next, compact: true),
        ],
      );
    }

    return Card(
      key: const ValueKey('khatam-card'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(padding: const EdgeInsets.all(16), child: content),
      ),
    );
  }
}
