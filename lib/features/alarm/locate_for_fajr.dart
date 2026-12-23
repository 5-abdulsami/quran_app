import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../ui/toast.dart';
import '../location/place_provider.dart';

/// Finds the place for Fajr; says why, with the way to fix it, when it
/// cannot. True when it was found.
Future<bool> locateForFajr(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final locator = ref.read(placeLocatorProvider);
  final problem = await ref.read(placeProvider.notifier).locate();
  if (problem == null) return true;
  final (message, canFix) = switch (problem) {
    PlaceProblem.serviceOff => (l10n.fajrLocationOff, true),
    PlaceProblem.deniedForever => (l10n.fajrNeedsLocation, true),
    PlaceProblem.denied => (l10n.fajrNeedsLocation, false),
    PlaceProblem.failed => (l10n.fajrLocationFailed, false),
  };
  messenger.showToast(
    message,
    showFor: const Duration(seconds: 6),
    action: canFix
        ? SnackBarAction(
            label: l10n.qiblaOpenSettings,
            onPressed: () => locator.openSettingsFor(problem),
          )
        : null,
  );
  return false;
}
