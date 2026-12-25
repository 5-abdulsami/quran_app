import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/social_accounts.dart';

/// Opens [account] in its app, or in the browser.
class SocialLinkTile extends ConsumerWidget {
  const SocialLinkTile(this.account, {super.key});

  final SocialAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: Icon(account.icon, size: 22),
    title: Text(account.label),
    // Isolated left-to-right, so the @ stays in front in Urdu and Arabic.
    subtitle: Text('\u2066${account.handle}\u2069'),
    trailing: const Icon(Icons.open_in_new, size: 18),
    onTap: () async {
      final messenger = ScaffoldMessenger.of(context);
      final failed = AppLocalizations.of(context).openLinkFailed;
      final launch = ref.read(externalLinkLauncherProvider);
      final opened = await launch(
        Uri.parse(account.url),
      ).catchError((_) => false);
      if (!opened) messenger.showToast(failed);
    },
  );
}
