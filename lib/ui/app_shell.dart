import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/audio/audio_downloads.dart';
import '../features/audio/player_bar.dart';
import '../l10n/generated/app_localizations.dart';
import 'keyboard.dart';
import 'toast.dart';

/// One top-level tab, shared by the bottom bar and the side rail.
typedef _Destination = ({
  IconData icon,
  IconData selectedIcon,
  String Function(AppLocalizations) label,
});

final List<_Destination> _destinations = [
  (
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: (l10n) => l10n.navHome,
  ),
  (
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
    label: (l10n) => l10n.navQuran,
  ),
  (
    icon: Icons.format_quote_outlined,
    selectedIcon: Icons.format_quote,
    label: (l10n) => l10n.navHadith,
  ),
  (
    icon: Icons.search,
    selectedIcon: Icons.search,
    label: (l10n) => l10n.navSearch,
  ),
  (
    icon: Icons.bookmark_outline,
    selectedIcon: Icons.bookmark,
    label: (l10n) => l10n.navSaved,
  ),
];

/// The frame around the five top-level tabs: a bottom bar on phones, a side
/// rail on tablets and wide screens.
///
/// Back on a tab's first page returns to Home. On Home the first press shows
/// "Press back again to exit", and a second within [exitWindow] leaves the
/// app (with the system's predictive-back animation).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// From this width the tabs move to a side rail.
  static const double railBreakpoint = 600;

  /// How long a second back press on Home has to follow the first.
  static const exitWindow = Duration(seconds: 2);

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  StatefulNavigationShell get shell => widget.shell;

  @override
  void initState() {
    super.initState();
    // Finish recitation downloads an earlier session left unfinished.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(audioDownloadsProvider.notifier).resumePending();
    });
  }

  /// Set by a back press on Home: until it lapses, the next one leaves.
  Timer? _exitArmed;

  @override
  void dispose() {
    _exitArmed?.cancel();
    super.dispose();
  }

  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    dismissKeyboard();
    if (shell.currentIndex != 0) {
      shell.goBranch(0);
      return;
    }
    // On Home: the first press only warns, and lets the next one through.
    ScaffoldMessenger.of(context).showToast(
      AppLocalizations.of(context).pressBackAgainToExit,
      showFor: AppShell.exitWindow,
    );
    setState(() {
      _exitArmed = Timer(AppShell.exitWindow, () {
        if (mounted) setState(() => _exitArmed = null);
      });
    });
  }

  /// Re-tapping the current tab returns it to its first page. The keyboard
  /// closes so it never follows the user to another tab.
  void _select(int index) {
    dismissKeyboard();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppShell.railBreakpoint;
    return PopScope(
      canPop: shell.currentIndex == 0 && _exitArmed != null,
      onPopInvokedWithResult: _onBack,
      child: wide ? _withRail(l10n) : _withBottomBar(l10n),
    );
  }

  Widget _withBottomBar(AppLocalizations l10n) => Scaffold(
    body: RecitationPlayerBarScope(child: shell),
    bottomNavigationBar: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const RecitationPlayerBar(),
        // Five tabs share the width, so labels are short and their text
        // scale is capped: a large system font must not push them
        // off-screen.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: _FloatingBar(
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label(l10n),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _withRail(AppLocalizations l10n) => Scaffold(
    body: Row(
      children: [
        SafeArea(
          right: false,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -0.6,
              // Sideways, the player bar or the keyboard leaves it less height
              // than its tabs need.
              scrollable: true,
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label(l10n)),
                  ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: RecitationPlayerBarScope(child: shell)),
      ],
    ),
    bottomNavigationBar: const RecitationPlayerBar(safeBottom: true),
  );
}

/// The bottom bar as a rounded pill floating above the page, clear of the
/// system's gesture area.
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 4, 12, bottom + 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(34),
            // The safe area is handled above, so the bar keeps its height.
            // Inset, so the selected tab's pill never meets the rounded
            // ends.
            child: ColoredBox(
              color:
                  theme.navigationBarTheme.backgroundColor ??
                  theme.colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The app-bar button that opens Settings, shown on every tab.
class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).settings,
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => context.push('/settings'),
  );
}
