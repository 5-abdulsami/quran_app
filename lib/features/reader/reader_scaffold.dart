import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/reading_position_repository.dart';
import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/clearable_selection_area.dart';
import '../audio/player_bar.dart';
import '../stats/reading_stats.dart';
import 'reader_controls.dart';
import 'reader_display_sheet.dart';
import 'reader_footer.dart';
import 'reader_items.dart';
import 'reader_jump_sheet.dart';
import 'reader_providers.dart';
import 'reader_view.dart';
import 'swipe_between.dart';

/// An extra item in a reader's overflow menu.
class ReaderMenuAction {
  const ReaderMenuAction(this.label, this.onSelected);
  final String label;
  final void Function(AyahItem? current) onSelected;
}

/// Everything the surah and juz readers share: the top bar (which slides
/// away while reading and returns on the first scroll back), a thin progress
/// line, the jump sheet behind the title, the "Aa" display sheet, saving the
/// position as the reader scrolls (for Continue reading), and keeping the
/// screen awake.
///
/// A reader opens at the top unless it is given a verse: only Continue
/// reading (and links to a verse) pass one, so opening a surah from the
/// index, search or a shortcut always starts at its beginning.
class ReaderScaffold extends ConsumerStatefulWidget {
  const ReaderScaffold({
    required this.title,
    required this.content,
    required this.mode,
    required this.ref,
    this.subtitleFor,
    this.initialVerseKey,
    this.menuActions = const [],
    this.previous,
    this.next,
    super.key,
  });

  final String title;

  /// The line under the title for the verse at the top of the screen (e.g.
  /// "33:57 · Juz 22 · Page 426").
  final String? Function(AyahItem? current)? subtitleFor;

  final AsyncValue<ReaderContent> content;

  /// What is being read, for saving the position.
  final ReadingMode mode;
  final int ref;

  /// Open (and highlight) this verse; otherwise open at the top.
  final String? initialVerseKey;

  final List<ReaderMenuAction> menuActions;

  /// The surah or juz before and after this one: opened by the buttons under
  /// the last verse, or by swiping sideways.
  final ReaderNeighbour? previous;
  final ReaderNeighbour? next;

  @override
  ConsumerState<ReaderScaffold> createState() => _ReaderScaffoldState();
}

class _ReaderScaffoldState extends ConsumerState<ReaderScaffold>
    with KeepAwakeWhileReading, TimesReading {
  final _readerKey = GlobalKey<ReaderViewState>();

  /// The verse at the top of the screen, for the subtitle and progress line.
  final _current = ValueNotifier<AyahItem?>(null);

  /// Whether the top bar is showing (it hides while reading forward).
  final _barVisible = ValueNotifier(true);

  /// Captured once, so the final save can run while the screen is closing.
  late final ReadingPositionRepository _positions = ref.read(
    readingPositionRepositoryProvider,
  );

  @override
  void initState() {
    super.initState();
    _positions; // Resolve before any dispose-time save needs it.
  }

  @override
  void dispose() {
    _current.dispose();
    _barVisible.dispose();
    super.dispose();
  }

  void _savePosition(AyahItem item) =>
      _positions.save(widget.mode, widget.ref, item.ayah.verseKey);

  /// Reading forward hides the bar; any scroll back brings it back.
  bool _onUserScroll(UserScrollNotification notification) {
    switch (notification.direction) {
      case ScrollDirection.reverse:
        _barVisible.value = false;
      case ScrollDirection.forward:
        _barVisible.value = true;
      case ScrollDirection.idle:
        break;
    }
    return false;
  }

  void _openJumpSheet() {
    final content = widget.content.value;
    if (content == null) return;
    showReaderJumpSheet(
      context,
      content: content,
      currentVerseKey: _current.value?.ayah.verseKey,
      onJump: (verseKey) => _readerKey.currentState?.jumpToVerse(verseKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attribution =
        ref.watch(visibleAttributionsProvider).value ?? const [];
    return Scaffold(
      // Inside the tab shell the shell's bar is used.
      bottomNavigationBar: RecitationPlayerBarScope.isProvided(context)
          ? null
          : const RecitationPlayerBar(safeBottom: true),
      body: Column(
        children: [
          _ReaderTopBar(
            visible: _barVisible,
            progress: _current,
            content: widget.content.value,
            appBar: _appBar(context),
          ),
          Expanded(
            child: NotificationListener<UserScrollNotification>(
              onNotification: _onUserScroll,
              child: AsyncValueView(
                value: widget.content,
                // Arabic and translations can be selected and copied
                // anywhere.
                data: (content) => ClearableSelectionArea(
                  child: SwipeBetween(
                    previous: widget.previous,
                    next: widget.next,
                    child: ReaderView(
                      key: _readerKey,
                      content: content,
                      initialVerseKey: widget.initialVerseKey,
                      highlightInitial: widget.initialVerseKey != null,
                      onVisibleAyah: _savePosition,
                      onCurrentAyah: (item) => _current.value = item,
                      footer: ReaderFooter(
                        attribution: attribution,
                        previousLabel: widget.previous?.label,
                        onPrevious: widget.previous?.open,
                        nextLabel: widget.next?.label,
                        onNext: widget.next?.open,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppBar(
      primary: false,
      titleSpacing: 0,
      title: Tooltip(
        message: l10n.goToVerse,
        child: InkWell(
          key: const ValueKey('reader-title'),
          borderRadius: BorderRadius.circular(8),
          onTap: _openJumpSheet,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ValueListenableBuilder(
                    valueListenable: _current,
                    builder: (context, current, _) {
                      final subtitle = widget.subtitleFor?.call(current);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          key: const ValueKey('reader-display'),
          tooltip: l10n.display,
          icon: const Icon(Icons.text_fields),
          onPressed: () => showReaderDisplaySheet(context),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: l10n.moreOptions,
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            for (final action in widget.menuActions)
              PopupMenuItem(
                value: () => action.onSelected(
                  _readerKey.currentState?.currentAyah ??
                      widget.content.value?.ayahAtOrAfter(0),
                ),
                child: Text(action.label),
              ),
            PopupMenuItem(
              value: () => _readerKey.currentState?.scrollToStart(),
              child: Text(l10n.backToStart),
            ),
            PopupMenuItem(
              value: () => context.push(AppRoutes.settings),
              child: Text(l10n.settings),
            ),
          ],
        ),
      ],
    );
  }
}

/// The status-bar inset, then the app bar (sliding closed while reading),
/// then a thin line showing how far through the surah or juz the top verse
/// is.
class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.visible,
    required this.progress,
    required this.content,
    required this.appBar,
  });

  final ValueListenable<bool> visible;
  final ValueListenable<AyahItem?> progress;
  final ReaderContent? content;
  final AppBar appBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: visible,
              builder: (context, shown, child) => ClipRect(
                child: AnimatedAlign(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  heightFactor: shown ? 1 : 0,
                  child: child,
                ),
              ),
              child: appBar,
            ),
            ValueListenableBuilder(
              valueListenable: progress,
              builder: (context, current, _) {
                final value = current == null || content == null
                    ? 0.0
                    : content!.progressOf(current.ayah.verseKey);
                return Semantics(
                  label: AppLocalizations.of(
                    context,
                  ).progressRead((value * 100).round()),
                  child: LinearProgressIndicator(
                    key: const ValueKey('reader-progress'),
                    value: value,
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
