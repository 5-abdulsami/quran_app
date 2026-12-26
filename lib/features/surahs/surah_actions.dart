import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/surah.dart';
import '../../domain/quick_access.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/toast.dart';
import '../settings/settings_controller.dart';

/// Opens a surah's actions: adding it to, or removing it from, the home
/// screen's quick access.
Future<void> showSurahActions(BuildContext context, Surah surah) =>
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => _SurahActionsSheet(surah),
    );

class _SurahActionsSheet extends ConsumerWidget {
  const _SurahActionsSheet(this.surah);

  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = SurahShortcut(surah.number);
    final added = ref.watch(
      settingsControllerProvider.select((s) => s.quickAccess.contains(item)),
    );
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                '${surah.number}. ${surah.nameSimple}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(),
            ListTile(
              key: const ValueKey('toggle-quick-access'),
              leading: Icon(
                added ? Icons.remove_circle_outline : Icons.add_circle_outline,
              ),
              title: Text(added ? l10n.quickAccessRemove : l10n.quickAccessAdd),
              onTap: () {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(context).pop();
                ref
                    .read(settingsControllerProvider.notifier)
                    .toggleQuickAccess(item);
                messenger.showToast(
                  added ? l10n.quickAccessRemoved : l10n.quickAccessAdded,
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
