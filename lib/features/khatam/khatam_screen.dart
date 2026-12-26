import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/khatam/khatam_plan.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/widgets/readable_width.dart';
import '../daily/daily_providers.dart';
import 'khatam_controller.dart';

/// Plan a Khatam, follow it day by day, and finish it.
class KhatamScreen extends ConsumerWidget {
  const KhatamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(khatamControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.khatamPlanner),
        actions: [
          if (plan != null && !plan.finished)
            PopupMenuButton<void>(
              key: const ValueKey('khatam-menu'),
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () => _confirmEnd(context, ref),
                  child: Text(l10n.khatamEnd),
                ),
              ],
            ),
        ],
      ),
      body: switch (plan) {
        null => const _Setup(),
        final p when p.finished => const _Complete(),
        final p => _Active(plan: p),
      },
    );
  }

  static Future<void> _confirmEnd(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final end = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        content: Text(l10n.khatamEndConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.khatamEnd),
          ),
        ],
      ),
    );
    if (end ?? false) await ref.read(khatamControllerProvider.notifier).end();
  }
}

// --- Planning ----------------------------------------------------------------

class _Setup extends ConsumerStatefulWidget {
  const _Setup();

  @override
  ConsumerState<_Setup> createState() => _SetupState();
}

class _SetupState extends ConsumerState<_Setup> {
  int _days = KhatamPlan.defaultDays;

  void _set(int days) => setState(
    () => _days = days.clamp(KhatamPlan.minDays, KhatamPlan.maxDays),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final end = DateTime(today.year, today.month, today.day + _days - 1);
    final dates = MaterialLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: readableChildren([
        Text(
          l10n.khatamPromo,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.khatamSetupTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: l10n.decrease,
              icon: const Icon(Icons.remove),
              onPressed: _days > KhatamPlan.minDays
                  ? () => _set(_days - 1)
                  : null,
            ),
            const SizedBox(width: 20),
            // Scales down rather than push the buttons off a narrow screen
            // (or one with very large text).
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 120),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    l10n.khatamDays(_days),
                    key: const ValueKey('khatam-days'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            IconButton.filledTonal(
              tooltip: l10n.increase,
              icon: const Icon(Icons.add),
              onPressed: _days < KhatamPlan.maxDays
                  ? () => _set(_days + 1)
                  : null,
            ),
          ],
        ),
        Slider(
          value: _days.toDouble(),
          min: KhatamPlan.minDays.toDouble(),
          max: 120,
          onChanged: (v) => _set(v.round()),
          semanticFormatterCallback: (v) => l10n.khatamDays(v.round()),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final days in KhatamPlan.presets)
              ChoiceChip(
                label: Text(l10n.khatamDays(days)),
                selected: _days == days,
                onSelected: (_) => _set(days),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Fact(
                  icon: Icons.menu_book_outlined,
                  text: l10n.khatamPagesPerDay(
                    (mushafPageCount / _days).ceil(),
                  ),
                ),
                const SizedBox(height: 10),
                _Fact(
                  icon: Icons.event_outlined,
                  text: l10n.khatamStartsToday(dates.formatMediumDate(end)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const ValueKey('khatam-start'),
          icon: const Icon(Icons.flag_outlined),
          label: Text(l10n.khatamStart),
          onPressed: () =>
              ref.read(khatamControllerProvider.notifier).start(_days),
        ),
      ]),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(child: Text(text)),
    ],
  );
}

// --- Following the plan ------------------------------------------------------

class _Active extends ConsumerWidget {
  const _Active({required this.plan});

  final KhatamPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final next = plan.next!;
    final dates = MaterialLocalizations.of(context);
    final controller = ref.read(khatamControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: readableChildren([
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                KhatamProgressRing(plan: plan, size: 76),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.khatamDayOf(plan.dayOn(today), plan.days),
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      KhatamPaceChip(pace: plan.paceOn(today)),
                      const SizedBox(height: 6),
                      Text(
                        '${l10n.khatamReadCount(plan.completed, plan.days)}'
                        ' · ${l10n.khatamFinishBy(dates.formatMediumDate(plan.end))}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        KhatamNextReading(plan: plan, portion: next),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.khatamAllReadings,
            style: theme.textTheme.titleMedium,
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final portion in plan.portions)
                CheckboxListTile(
                  key: ValueKey('khatam-day-${portion.day}'),
                  controlAffinity: ListTileControlAffinity.leading,
                  value: plan.done.contains(portion.index),
                  onChanged: (_) => controller.toggle(portion.index),
                  title: Text(
                    '${l10n.khatamDayLabel(portion.day)} · '
                    '${khatamPagesLabel(l10n, portion)}',
                  ),
                  subtitle: Text(
                    dates.formatMediumDate(plan.dateOf(portion.index)),
                  ),
                  secondary: IconButton(
                    tooltip: l10n.khatamRead,
                    icon: const Icon(Icons.chrome_reader_mode_outlined),
                    onPressed: () =>
                        context.push(AppRoutes.mushaf(page: portion.fromPage)),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// "Pages 101–120", or "Page 604".
String khatamPagesLabel(AppLocalizations l10n, KhatamPortion portion) =>
    portion.fromPage == portion.toPage
    ? l10n.khatamOnePage(portion.fromPage)
    : l10n.khatamPages(portion.fromPage, portion.toPage);

/// The next reading: its pages and verses, to open or tick off.
class KhatamNextReading extends ConsumerWidget {
  const KhatamNextReading({
    required this.plan,
    required this.portion,
    this.compact = false,
    super.key,
  });

  final KhatamPlan plan;
  final KhatamPortion portion;

  /// On the home screen: no heading, smaller.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verses = ref
        .watch(khatamPortionVersesProvider((portion.fromPage, portion.toPage)))
        .value;
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    String name(int surah) =>
        surahs.elementAtOrNull(surah - 1)?.nameSimple ?? '';
    final span = switch (verses) {
      (final first, final last) when first.surahNumber == last.surahNumber =>
        '${name(first.surahNumber)} ${first.verseKey} – ${last.verseKey}',
      (final first, final last) =>
        '${name(first.surahNumber)} ${first.verseKey} – '
            '${name(last.surahNumber)} ${last.verseKey}',
      null => '',
    };

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact)
          Text(
            '${l10n.khatamNextReading} · ${l10n.khatamDayLabel(portion.day)}',
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
          ),
        if (!compact) const SizedBox(height: 6),
        Text(
          khatamPagesLabel(l10n, portion),
          style: compact
              ? theme.textTheme.titleSmall
              : theme.textTheme.titleLarge,
        ),
        if (span.isNotEmpty)
          Text(
            span,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        SizedBox(height: compact ? 10 : 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const ValueKey('khatam-read'),
              icon: const Icon(Icons.menu_book, size: 18),
              label: Text(l10n.khatamRead),
              onPressed: () =>
                  context.push(AppRoutes.mushaf(page: portion.fromPage)),
            ),
            OutlinedButton.icon(
              key: const ValueKey('khatam-mark-read'),
              icon: const Icon(Icons.check, size: 18),
              label: Text(l10n.khatamMarkRead),
              onPressed: () => ref
                  .read(khatamControllerProvider.notifier)
                  .toggle(portion.index),
            ),
          ],
        ),
      ],
    );

    return compact
        ? body
        : Card(
            color: scheme.primaryContainer.withValues(alpha: 0.55),
            child: Padding(padding: const EdgeInsets.all(16), child: body),
          );
  }
}

/// How much of the plan is read, as a ring with the percentage inside.
class KhatamProgressRing extends StatelessWidget {
  const KhatamProgressRing({required this.plan, this.size = 56, super.key});

  final KhatamPlan plan;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = (plan.progress * 100).round();
    return Semantics(
      label: AppLocalizations.of(context).progressRead(percent),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: plan.progress,
              strokeWidth: size / 11,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
            Center(
              child: Text(
                '$percent%',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "On track", "2 days behind" or "1 day ahead".
class KhatamPaceChip extends StatelessWidget {
  const KhatamPaceChip({required this.pace, super.key});

  final KhatamPace pace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (text, color) = switch (pace) {
      KhatamOnTrack() => (l10n.khatamOnTrack, scheme.primary),
      KhatamAhead(:final days) => (l10n.khatamAhead(days), scheme.primary),
      KhatamBehind(:final days) => (l10n.khatamBehind(days), scheme.error),
    };
    return Text(
      text,
      key: const ValueKey('khatam-pace'),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
    );
  }
}

// --- Finished ---------------------------------------------------------------

class _Complete extends ConsumerWidget {
  const _Complete();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.workspace_premium,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(l10n.khatamComplete, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
              l10n.khatamCompleteBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            FilledButton(
              key: const ValueKey('khatam-new'),
              onPressed: () =>
                  ref.read(khatamControllerProvider.notifier).end(),
              child: Text(l10n.khatamNewPlan),
            ),
          ],
        ),
      ),
    );
  }
}
