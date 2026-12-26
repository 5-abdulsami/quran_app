import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../juz/juz_index_screen.dart';
import '../surahs/surah_index_screen.dart';

/// How the Quran tab lists the Quran.
enum QuranView { surahs, juz }

/// The Quran tab's last view, remembered between visits.
class QuranViewController extends Notifier<QuranView> {
  static const _key = 'quran.view';

  @override
  QuranView build() => QuranView.values.firstWhere(
    (v) => v.name == ref.read(sharedPreferencesProvider).getString(_key),
    orElse: () => QuranView.surahs,
  );

  void select(QuranView view) {
    state = view;
    ref.read(sharedPreferencesProvider).setString(_key, view.name).ignore();
  }
}

final quranViewProvider = NotifierProvider<QuranViewController, QuranView>(
  QuranViewController.new,
);

/// The Quran tab: the surahs or the juz, one switch apart, each keeping its
/// own scroll position; and the mushaf a tap away.
class QuranIndexScreen extends ConsumerStatefulWidget {
  const QuranIndexScreen({this.initialView, super.key});

  /// Shown first when the tab is opened at a view ("/juz"); else the last.
  final QuranView? initialView;

  @override
  ConsumerState<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends ConsumerState<QuranIndexScreen> {
  /// Below this height the switch between surahs and juz is left out.
  static const double _switchMinHeight = 120;

  @override
  void initState() {
    super.initState();
    if (widget.initialView case final view?) {
      // Not during build: providers cannot change then.
      Future(() => ref.read(quranViewProvider.notifier).select(view));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(quranViewProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navQuran),
        actions: [
          IconButton(
            tooltip: l10n.mushaf,
            icon: const Icon(Icons.auto_stories_outlined),
            onPressed: () => context.push(AppRoutes.mushaf()),
          ),
          const SettingsAction(),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            // Sideways with the keyboard open, the search field needs the room.
            if (constraints.maxHeight >= _switchMinHeight)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<QuranView>(
                    key: const ValueKey('quran-view'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: QuranView.surahs,
                        label: Text(l10n.surahs),
                      ),
                      ButtonSegment(
                        value: QuranView.juz,
                        label: Text(l10n.navJuz),
                      ),
                    ],
                    selected: {view},
                    onSelectionChanged: (s) =>
                        ref.read(quranViewProvider.notifier).select(s.single),
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: view.index,
                children: const [
                  SurahIndexScreen(embedded: true),
                  JuzIndexScreen(embedded: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
