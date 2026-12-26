import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/surah.dart';
import '../../domain/surah_filter.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/app_shell.dart';
import '../../ui/keyboard.dart';
import '../../ui/widgets/async_value_view.dart';
import '../audio/audio_downloads.dart';
import 'surah_actions.dart';
import 'surah_list_tile.dart';

/// All 114 surahs, filterable by name or number and by revelation place.
class SurahIndexScreen extends ConsumerStatefulWidget {
  const SurahIndexScreen({this.embedded = false, super.key});

  /// Inside the Quran tab, which brings its own app bar: the list only.
  final bool embedded;

  @override
  ConsumerState<SurahIndexScreen> createState() => _SurahIndexScreenState();
}

class _SurahIndexScreenState extends ConsumerState<SurahIndexScreen> {
  /// From this width the list shows two columns.
  static const double _twoColumnWidth = 720;

  /// A row's height, grown with the system text size.
  static double _rowExtent(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(96);

  final _query = TextEditingController();
  RevelationFilter _revelation = RevelationFilter.all;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final surahs = ref.watch(surahsProvider);
    final saved = ref.watch(downloadedSurahsProvider);

    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onTapOutside: dismissKeyboard,
            controller: _query,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.filterSurahs,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clear,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(_query.clear),
                    ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              for (final (filter, label) in [
                (RevelationFilter.all, l10n.filterAll),
                (RevelationFilter.makki, l10n.makki),
                (RevelationFilter.madani, l10n.madani),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _revelation == filter,
                  onSelected: (_) => setState(() => _revelation = filter),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: AsyncValueView(
            value: surahs,
            onRetry: () => ref.invalidate(surahsProvider),
            data: (all) {
              final visible = filterSurahs(
                all,
                query: _query.text,
                revelation: _revelation,
              );
              Widget tile(Surah surah) => SurahListTile(
                surah: surah,
                audioSaved: saved.contains(surah.number),
                onTap: () => context.push(AppRoutes.surah(surah.number)),
                onLongPress: () => showSurahActions(context, surah),
              );
              // Two columns where there is room (tablets, landscape).
              return LayoutBuilder(
                builder: (context, constraints) =>
                    constraints.maxWidth >= _twoColumnWidth
                    ? GridView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: _rowExtent(context),
                        ),
                        itemCount: visible.length,
                        itemBuilder: (context, index) => tile(visible[index]),
                      )
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: visible.length,
                        itemBuilder: (context, index) => tile(visible[index]),
                      ),
              );
            },
          ),
        ),
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.surahs),
        actions: const [SettingsAction()],
      ),
      body: body,
    );
  }
}
