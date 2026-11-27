import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import 'reader_items.dart';

/// Opened by tapping a reader's title: type any reference ("2:255",
/// "Yaseen", "juz 30"), or tap a verse number of the surah / juz on screen.
///
/// A verse on this screen is scrolled to in place ([onJump]); anything else
/// opens its own reader.
Future<void> showReaderJumpSheet(
  BuildContext context, {
  required ReaderContent content,
  required ValueChanged<String> onJump,
  String? currentVerseKey,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.75,
    maxChildSize: 0.95,
    builder: (context, scroll) => _JumpSheet(
      scroll: scroll,
      content: content,
      onJump: onJump,
      currentVerseKey: currentVerseKey,
    ),
  ),
);

class _JumpSheet extends ConsumerStatefulWidget {
  const _JumpSheet({
    required this.scroll,
    required this.content,
    required this.onJump,
    required this.currentVerseKey,
  });

  final ScrollController scroll;
  final ReaderContent content;
  final ValueChanged<String> onJump;
  final String? currentVerseKey;

  @override
  ConsumerState<_JumpSheet> createState() => _JumpSheetState();
}

class _JumpSheetState extends ConsumerState<_JumpSheet> {
  final _field = TextEditingController();
  String? _error;

  /// The verses on screen, grouped by surah, in order.
  late final List<(Surah, List<int>)> _groups = _groupBySurah();

  List<(Surah, List<int>)> _groupBySurah() {
    final groups = <(Surah, List<int>)>[];
    for (final item in widget.content.items) {
      if (item is! AyahItem) continue;
      if (groups.isEmpty || groups.last.$1.number != item.surah.number) {
        groups.add((item.surah, []));
      }
      groups.last.$2.add(item.ayah.ayahNumber);
    }
    return groups;
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _jump(String verseKey) {
    Navigator.of(context).pop();
    widget.onJump(verseKey);
  }

  Future<void> _submit(String text) async {
    if (text.trim().isEmpty) return;
    final names = await ref.read(surahNameIndexProvider.future);
    final target = parseNavigationTarget(text, names: names);
    if (!mounted) return;
    if (target == null) {
      setState(() => _error = AppLocalizations.of(context).invalidReference);
      return;
    }
    final here = switch (target) {
      VerseTarget(:final surah, :final ayah) => '$surah:$ayah',
      SurahTarget(:final surah) => '$surah:1',
      JuzTarget() => null,
    };
    if (here != null && widget.content.indexOf(here) != null) {
      _jump(here);
      return;
    }
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    await router.push(AppRoutes.forTarget(target));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return CustomScrollView(
      controller: widget.scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(
            child: TextField(
              key: const ValueKey('jump-field'),
              controller: _field,
              onTapOutside: dismissKeyboard,
              textInputAction: TextInputAction.go,
              onSubmitted: _submit,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: l10n.goToVerse,
                hintText: l10n.goToVerseHint,
                errorText: _error,
                prefixIcon: const Icon(Icons.near_me_outlined),
                suffixIcon: IconButton(
                  tooltip: l10n.goTo,
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () => _submit(_field.text),
                ),
              ),
            ),
          ),
        ),
        for (final (surah, ayahs) in _groups) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${surah.number}. ${surah.nameSimple}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisExtent: 48,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: ayahs.length,
              itemBuilder: (context, i) {
                final key = '${surah.number}:${ayahs[i]}';
                final current = key == widget.currentVerseKey;
                return Semantics(
                  button: true,
                  selected: current,
                  label: l10n.verseSemantics(surah.nameSimple, ayahs[i]),
                  excludeSemantics: true,
                  child: Material(
                    color: current
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: ValueKey('jump-$key'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _jump(key),
                      child: Center(
                        child: Text(
                          '${ayahs[i]}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: current
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: 16 + bottom)),
      ],
    );
  }
}
