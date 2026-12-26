import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/quran/references.dart';
import '../../data/reading_position_repository.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/bookmark.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/readable_width.dart';
import '../audio/player_bar.dart';
import '../audio/recitation_controller.dart';
import '../audio/recitation_follow.dart';
import '../reader/pinch_text_size.dart';
import '../reader/reader_controls.dart';
import '../stats/reading_stats.dart';
import 'mushaf_ayah_sheet.dart';
import 'mushaf_page_view.dart';
import 'mushaf_providers.dart';
import 'mushaf_verse_locator.dart';

/// The mushaf, page after page in one vertical scroll: Arabic only, as
/// printed, for reading without translations in the way. A tap on a verse
/// shows its translation; the text is selectable throughout.
///
/// Like the readers, it opens at the top unless sent to a verse (Continue
/// reading), which it then brings to the top of the screen, and saves the
/// place only once the reader actually reads: the verse at the top of the
/// screen, not just its page.
class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({this.initialPage = 1, this.initialVerseKey, super.key});

  /// 1..[mushafPageCount].
  final int initialPage;

  /// Briefly tinted on arrival, when the reader was sent to a verse.
  final String? initialVerseKey;

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen>
    with KeepAwakeWhileReading, TimesReading {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final _locator = MushafVerseLocator();
  final _listKey = GlobalKey();

  /// Captured once, so the final save can run while the screen is closing,
  /// when `ref` can no longer be used.
  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  late final ReadingPositionRepository _saved = _container.read(
    readingPositionRepositoryProvider,
  );

  /// The page at the top of the screen.
  late int _page = widget.initialPage;

  /// The verse at the top of the screen, once known: what is saved.
  Ayah? _top;

  /// The reader has scrolled by hand, so arrival no longer moves the page.
  var _userScrolled = false;

  /// See ReaderView: no saving until the reader scrolls, recites or jumps.
  late bool _tracking = widget.initialVerseKey != null;

  late String? _marked = widget.initialVerseKey;
  Timer? _unmark;
  Timer? _debounce;

  static const _markDuration = Duration(milliseconds: 2500);
  static const _saveDelay = Duration(milliseconds: 600);

  @override
  void initState() {
    super.initState();
    _container; // Resolve before any dispose-time save needs them.
    _saved;
    _positions.itemPositions.addListener(_onPositionsChanged);
    if (_marked != null) {
      _unmark = Timer(_markDuration, () => setState(() => _marked = null));
    }
    if (widget.initialVerseKey case final verseKey?) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _bringToTop(verseKey).ignore(),
      );
    }
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onPositionsChanged);
    _unmark?.cancel();
    // Leaving within the save delay must not lose the reader's place.
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      _save();
    }
    super.dispose();
  }

  /// The top of the list on screen, and its height.
  (double, double)? get _viewport {
    final box = _listKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return (box.localToGlobal(Offset.zero).dy, box.size.height);
  }

  /// A little room above the verse brought to the top, so its line is not
  /// flush with the app bar.
  static const _topMargin = 12.0;

  /// Scrolls so [verseKey] starts at the top of the screen, once its page
  /// has loaded and been laid out.
  Future<void> _bringToTop(String verseKey) async {
    await ref.read(mushafPageProvider(widget.initialPage).future);
    // One frame to build the page, one to lay it out.
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _userScrolled || !_scroll.isAttached) return;
    final viewport = _viewport;
    final verseTop = _locator.topOf(verseKey);
    final index = widget.initialPage - 1;
    final item = _positions.itemPositions.value
        .where((p) => p.index == index)
        .firstOrNull;
    if (viewport == null || verseTop == null || item == null) return;
    final (top, height) = viewport;
    final shift = verseTop - top - _topMargin;
    if (shift.abs() < 1) return;
    _scroll.jumpTo(
      index: index,
      alignment: item.itemLeadingEdge - shift / height,
    );
  }

  /// The verse at the top of the screen, if its page is laid out.
  Ayah? _verseAtTop() {
    final viewport = _viewport;
    if (viewport == null) return null;
    return _locator.verseAt(viewport.$1 + _topMargin);
  }

  /// The current page is the one taking up most of the screen: right as
  /// pages scroll past, and right at the end, where the last page cannot
  /// reach the top.
  void _onPositionsChanged() {
    ItemPosition? best;
    var bestShare = 0.0;
    for (final p in _positions.itemPositions.value) {
      final share =
          (p.itemTrailingEdge.clamp(0, 1) - p.itemLeadingEdge.clamp(0, 1))
              .toDouble();
      if (share > bestShare) {
        bestShare = share;
        best = p;
      }
    }
    if (best == null) return;
    final page = best.index + 1;
    if (page != _page) setState(() => _page = page);
    if (_tracking) _scheduleSave();
  }

  void _scheduleSave() {
    // Found now, while the pages are laid out: the screen may be gone by
    // the time the save runs.
    _top = _verseAtTop() ?? _top;
    _debounce?.cancel();
    _debounce = Timer(_saveDelay, _save);
  }

  /// Saves the verse at the top of the screen, or else the first verse of
  /// the page on screen, once that page has loaded.
  void _save() {
    // Found again now if the screen is still up: a page that was still
    // loading when the save was scheduled has been laid out since.
    if (mounted) _top = _verseAtTop() ?? _top;
    final verse =
        _top ?? _container.read(mushafPageProvider(_page)).value?.firstAyah;
    if (verse != null) {
      _saved.save(ReadingMode.page, verse.page, verse.verseKey).ignore();
    }
  }

  /// When the reader last scrolled by hand.
  DateTime? _lastUserScroll;

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.idle) return false;
    _userScrolled = true;
    _lastUserScroll = DateTime.now();
    if (!_tracking) {
      _tracking = true;
      _scheduleSave();
    }
    return false;
  }

  void _jumpToPage(int page) {
    _tracking = true;
    _userScrolled = true;
    _scroll.jumpTo(index: page - 1);
  }

  void _scrollToStart() => _scroll.scrollTo(
    index: 0,
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeInOutCubic,
  );

  /// Keeps the verse being recited in view, verse by verse (a page is
  /// several screens long): in the upper part of the screen, so the verses
  /// after it show too. A verse already there stays put; and a reader who
  /// has just scrolled away is not pulled back.
  Future<void> _follow(String verseKey) async {
    if (recitationFollowPaused(_lastUserScroll)) return;
    final ayah = await ref.read(quranRepositoryProvider).ayah(verseKey);
    if (ayah == null || !mounted || !_scroll.isAttached) return;
    final index = ayah.page - 1;
    const duration = Duration(milliseconds: 450);

    if (!_alignVerse(verseKey, index, duration)) {
      // Its page is not laid out: bring the page, then the verse.
      _tracking = true;
      await _scroll.scrollTo(
        index: index,
        duration: duration,
        curve: Curves.easeInOut,
      );
      await ref.read(mushafPageProvider(ayah.page).future);
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
      if (mounted && _scroll.isAttached) {
        _alignVerse(verseKey, index, duration);
        // The page loaded after the scroll: note the place now.
        _scheduleSave();
      }
    }
  }

  /// Scrolls [verseKey] (on the page at list [index]) near the top of the
  /// screen unless it is already in view. False when it is not laid out.
  bool _alignVerse(String verseKey, int index, Duration duration) {
    final viewport = _viewport;
    final verseTop = _locator.topOf(verseKey);
    final item = _positions.itemPositions.value
        .where((p) => p.index == index)
        .firstOrNull;
    if (viewport == null || verseTop == null || item == null) return false;
    final (top, height) = viewport;
    final from = (verseTop - top) / height;
    if (from >= 0 && from <= recitationFollowBand) return true;
    _tracking = true;
    final shift = from - recitationFollowAlignment;
    _scroll
        .scrollTo(
          index: index,
          alignment: item.itemLeadingEdge - shift,
          duration: duration,
          curve: Curves.easeInOut,
        )
        .ignore();
    return true;
  }

  /// The surah reader, at the first verse of the page on screen.
  void _openTranslationView() {
    final first = ref.read(mushafPageProvider(_page)).value?.firstAyah;
    if (first == null) return;
    context.pushReplacement(
      AppRoutes.surah(first.surahNumber, ayah: first.ayahNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final top = ref.watch(mushafPageProvider(_page)).value;
    final reciting = ref.watch(
      recitationControllerProvider.select((s) => s.current?.verseKey),
    );
    ref.listen(
      recitationControllerProvider.select((s) => s.current?.verseKey),
      (_, verseKey) {
        if (verseKey != null) _follow(verseKey).ignore();
      },
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        // Tapping the title goes to any page.
        title: Tooltip(
          message: l10n.goToPage,
          child: InkWell(
            key: const ValueKey('mushaf-title'),
            borderRadius: BorderRadius.circular(8),
            onTap: () async {
              final page = await showGoToNumberDialog(
                context,
                title: l10n.goToPage,
                label: l10n.pageNumberRange(mushafPageCount),
                max: mushafPageCount,
              );
              if (page != null) _jumpToPage(page);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.pageNumber(_page)),
                        if (top != null)
                          Text(
                            '${top.sections.first.surah.nameSimple} · '
                            '${l10n.juzNumber(top.juz)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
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
            tooltip: l10n.textSize,
            icon: const Icon(Icons.text_fields),
            onPressed: () => showTextSizeSheet(context, mushaf: true),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: l10n.moreOptions,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _openTranslationView,
                child: Text(l10n.translationView),
              ),
              PopupMenuItem(
                value: _scrollToStart,
                child: Text(l10n.backToStart),
              ),
              PopupMenuItem(
                value: () => context.push(AppRoutes.settings),
                child: Text(l10n.settings),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: RecitationPlayerBarScope.isProvided(context)
          ? null
          : const RecitationPlayerBar(safeBottom: true),
      body: SelectionArea(
        child: NotificationListener<UserScrollNotification>(
          onNotification: _onUserScroll,
          child: PinchTextSize(
            mushaf: true,
            scroll: _scroll,
            positions: _positions,
            child: ScrollablePositionedList.builder(
              key: _listKey,
              itemScrollController: _scroll,
              itemPositionsListener: _positions,
              initialScrollIndex: widget.initialPage - 1,
              itemCount: mushafPageCount,
              padding: const EdgeInsets.symmetric(
                vertical: 6,
              ).withSafeBottom(context),
              itemBuilder: (context, index) => ReadableWidth(
                child: MushafPageView(
                  page: index + 1,
                  locator: _locator,
                  markedVerseKey: reciting ?? _marked,
                  onAyahTap: (ayah, surah) =>
                      showMushafAyahSheet(context, ayah: ayah, surah: surah),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
