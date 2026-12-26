import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../domain/models/translation_edition.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/clearable_selection_area.dart';
import '../../ui/widgets/readable_width.dart';
import '../audio/recitation_controller.dart';
import '../audio/recitation_follow.dart';
import '../settings/settings_controller.dart';
import '../word_by_word/word_by_word_sheet.dart';
import 'ayah_tile.dart';
import 'pinch_text_size.dart';
import 'reader_items.dart';
import 'surah_header.dart';
import 'verse_actions.dart';

/// The scrolling body shared by the surah and juz readers.
///
/// Built lazily with a positioned list, so jumping to any verse (even 2:286)
/// is exact without laying out everything before it. Reports the first fully
/// visible verse, debounced, so the screen can save the reading position.
class ReaderView extends ConsumerStatefulWidget {
  const ReaderView({
    required this.content,
    required this.onVisibleAyah,
    this.onCurrentAyah,
    this.initialVerseKey,
    this.highlightInitial = false,
    this.footer,
    super.key,
  });

  final ReaderContent content;

  /// Called (debounced) with the first fully visible verse.
  final ValueChanged<AyahItem> onVisibleAyah;

  /// Called at once (not debounced) whenever the verse at the top changes,
  /// e.g. for a progress line or the title's position.
  final ValueChanged<AyahItem>? onCurrentAyah;

  /// Where to open; the top of the content when null.
  final String? initialVerseKey;

  /// Briefly highlight the initial verse (when the reader was sent to it).
  final bool highlightInitial;

  /// Shown after the last verse, e.g. previous/next navigation.
  final Widget? footer;

  @override
  ConsumerState<ReaderView> createState() => ReaderViewState();
}

class ReaderViewState extends ConsumerState<ReaderView> {
  final _scroll = ItemScrollController();
  final _positions = ItemPositionsListener.create();

  String? _highlighted;
  Timer? _highlightTimer;
  Timer? _debounce;
  AyahItem? _current;

  /// Whether scrolling here should move the saved reading position. A
  /// reader opened at the top (from the surah list, search, a shortcut) only
  /// starts once the reader actually scrolls, recites or jumps, so glancing
  /// at a surah never overwrites the place Continue reading resumes.
  late bool _tracking = widget.initialVerseKey != null;

  static const _highlightDuration = Duration(milliseconds: 2500);
  static const _saveDelay = Duration(milliseconds: 600);

  /// Everything the tiles read, refreshed by every build.
  late _ViewSettings _view;

  /// The verse at the top of the screen right now.
  AyahItem? get currentAyah => _current;

  @override
  void initState() {
    super.initState();
    _positions.itemPositions.addListener(_onPositionsChanged);
    final initial = widget.initialVerseKey;
    if (initial != null && widget.highlightInitial) _highlight(initial);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_onPositionsChanged);
    _highlightTimer?.cancel();
    // Leaving within the save delay must not lose the reader's place.
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      if (_current case final current?) widget.onVisibleAyah(current);
    }
    super.dispose();
  }

  /// Scrolls so [verseKey] is at the top, and highlights it.
  void jumpToVerse(String verseKey, {bool highlight = true}) {
    _tracking = true;
    final index = _indexFor(verseKey);
    if (index == null || !_scroll.isAttached) return;
    _scroll.jumpTo(index: index);
    if (highlight) _highlight(verseKey);
  }

  /// Smoothly back to the top: the surah header (or the juz's first item).
  void scrollToStart() {
    if (!_scroll.isAttached) return;
    _scroll.scrollTo(
      index: 0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  /// List index to open at for [verseKey]. The first verse of a surah opens at
  /// its header, so the surah name and basmalah are not scrolled past.
  int? _indexFor(String verseKey) {
    final index = widget.content.indexOf(verseKey);
    if (index == null) return null;
    final previous = index > 0 ? widget.content.items[index - 1] : null;
    return previous is SurahHeaderItem ? index - 1 : index;
  }

  void _highlight(String verseKey) {
    _highlightTimer?.cancel();
    setState(() => _highlighted = verseKey);
    _highlightTimer = Timer(_highlightDuration, () {
      if (mounted) setState(() => _highlighted = null);
    });
  }

  /// Recites from list index [index] to the end of this screen's content.
  void _playFrom(int index) {
    _tracking = true;
    ref.read(recitationControllerProvider.notifier).playVerses([
      for (final item in widget.content.items.skip(index))
        if (item is AyahItem) (item.surah, item.ayah.ayahNumber),
    ]);
  }

  /// Keeps the verse being recited on screen.
  /// Keeps the verse being recited in view, in the upper part of the
  /// screen so the verses after it show too. A verse already there stays
  /// put; and a reader who has just scrolled away is not pulled back.
  void _follow(String verseKey) {
    final index = _indexFor(verseKey);
    if (index == null || !_scroll.isAttached) return;
    if (recitationFollowPaused(_lastUserScroll)) return;
    final target = widget.content.indexOf(verseKey);
    final comfortable = _positions.itemPositions.value.any(
      (p) =>
          p.index == target &&
          p.itemLeadingEdge >= -0.001 &&
          p.itemLeadingEdge <= recitationFollowBand,
    );
    if (comfortable) return;
    _tracking = true;
    _scroll.scrollTo(
      index: index,
      alignment: index == target ? recitationFollowAlignment : 0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  void _onPositionsChanged() {
    final visible = _positions.itemPositions.value.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final items = widget.content.items;

    AyahItem? fullyVisible;
    AyahItem? partlyVisible;
    for (final position in visible) {
      if (position.index >= items.length) continue;
      final item = items[position.index];
      if (item is! AyahItem || position.itemTrailingEdge <= 0) continue;
      partlyVisible ??= item;
      if (position.itemLeadingEdge >= -0.001) {
        fullyVisible = item;
        break;
      }
    }
    // A verse taller than the screen is never fully visible; use the one the
    // reader is inside.
    final current = fullyVisible ?? partlyVisible;
    if (current == null || current.ayah.id == _current?.ayah.id) return;
    _current = current;
    widget.onCurrentAyah?.call(current);
    if (_tracking) _scheduleSave(current);
  }

  void _scheduleSave(AyahItem item) {
    _debounce?.cancel();
    _debounce = Timer(_saveDelay, () => widget.onVisibleAyah(item));
  }

  /// The reader's own drag or fling (not a programmatic scroll).
  /// When the reader last scrolled by hand.
  DateTime? _lastUserScroll;

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.direction != ScrollDirection.idle) {
      _lastUserScroll = DateTime.now();
    }
    if (!_tracking && notification.direction != ScrollDirection.idle) {
      _tracking = true;
      _onPositionsChanged();
      if (_current case final current?) _scheduleSave(current);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final (arabicFontSize, translationFontSize, showMarkers) = ref.watch(
      settingsControllerProvider.select(
        (s) => (s.arabicFontSize, s.translationFontSize, s.showMarkers),
      ),
    );
    final (recitingKey, recitingNow) = ref.watch(
      recitationControllerProvider.select(
        (s) => (s.current?.verseKey, s.playing),
      ),
    );
    _view = (
      arabicFontSize: arabicFontSize,
      translationFontSize: translationFontSize,
      showMarkers: showMarkers,
      bookmarked: ref.watch(bookmarkedKeysProvider).value ?? const {},
      editionNames: {
        for (final e
            in ref.watch(editionsProvider).value ??
                const <TranslationEdition>[])
          e.id: e.name,
      },
      recitingKey: recitingKey,
      recitingNow: recitingNow,
    );
    final items = widget.content.items;
    final initial = widget.initialVerseKey;
    ref.listen(
      recitationControllerProvider.select((s) => s.current?.verseKey),
      (_, verseKey) {
        if (verseKey != null) _follow(verseKey);
      },
    );

    return NotificationListener<UserScrollNotification>(
      onNotification: _onUserScroll,
      child: PinchTextSize(
        scroll: _scroll,
        positions: _positions,
        child: ScrollablePositionedList.builder(
          itemScrollController: _scroll,
          itemPositionsListener: _positions,
          initialScrollIndex: initial == null ? 0 : (_indexFor(initial) ?? 0),
          itemCount: items.length + 1,
          padding: const EdgeInsets.only(bottom: 24).withSafeBottom(context),
          itemBuilder: (context, index) => ReadableWidth(
            child: index == items.length
                ? widget.footer ?? const SizedBox(height: 24)
                : _item(context, index),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final items = widget.content.items;
    return switch (items[index]) {
      SurahHeaderItem(:final surah) => SurahHeader(
        surah: surah,
        arabicFontSize: _view.arabicFontSize,
      ),
      ContinuingSurahItem(:final surah, :final fromAyah) => ContinuingSurahCard(
        surah: surah,
        fromAyah: fromAyah,
      ),
      final AyahItem item => Column(
        children: [
          if (_markersFor(l10n, item) case final markers?)
            MarkerDivider(markers)
          else if (index > 0 && items[index - 1] is AyahItem)
            const Divider(indent: 16, endIndent: 16),
          AyahTile(
            key: AyahTile.keyFor(item.ayah.verseKey),
            ayah: item.ayah,
            surah: item.surah,
            arabicFontSize: _view.arabicFontSize,
            translationFontSize: _view.translationFontSize,
            editionNames: _view.editionNames,
            highlighted: _highlighted == item.ayah.verseKey,
            bookmarked: _view.bookmarked.contains(item.ayah.verseKey),
            recitation: _view.recitingKey != item.ayah.verseKey
                ? AyahRecitation.idle
                : _view.recitingNow
                ? AyahRecitation.playing
                : AyahRecitation.paused,
            onPlay: _view.recitingKey == item.ayah.verseKey
                ? ref.read(recitationControllerProvider.notifier).togglePlay
                : () => _playFrom(index),
            onActions: () => _showActions(item, index),
            onTap: () {
              if (ClearableSelectionArea.clear(context)) return;
              _showActions(item, index);
            },
            onLongPress: () {
              ClearableSelectionArea.clear(context);
              showWordByWord(context, ayah: item.ayah, surah: item.surah);
            },
            onOpenDetail: () => context.push(
              AppRoutes.ayah(item.ayah.surahNumber, item.ayah.ayahNumber),
            ),
          ),
        ],
      ),
    };
  }

  Future<void> _showActions(AyahItem item, int index) => showVerseActions(
    context,
    ayah: item.ayah,
    surah: item.surah,
    onPlay: () => _playFrom(index),
  );

  /// "Juz 2 · Hizb 3 · Page 22" where any of them changes, when markers are
  /// on; null otherwise.
  String? _markersFor(AppLocalizations l10n, AyahItem item) {
    if (!_view.showMarkers) return null;
    final markers = [
      if (item.showJuz) l10n.juzNumber(item.ayah.juz),
      if (item.showHizb) l10n.hizbNumber(item.ayah.hizb),
      if (item.showPage) l10n.pageNumber(item.ayah.page),
    ];
    return markers.isEmpty ? null : markers.join(' · ');
  }
}

/// What every verse tile on screen reads, gathered once per build.
typedef _ViewSettings = ({
  double arabicFontSize,
  double translationFontSize,
  bool showMarkers,
  Set<String> bookmarked,
  Map<String, String> editionNames,
  String? recitingKey,
  bool recitingNow,
});
