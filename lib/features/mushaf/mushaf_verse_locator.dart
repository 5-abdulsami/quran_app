import 'package:flutter/rendering.dart';

import '../../domain/models/ayah.dart';

/// One laid-out run of verses: a surah's ayat on a mushaf page, as one
/// paragraph.
abstract interface class MushafTextLayout {
  /// In reading order; never empty.
  List<Ayah> get ayahs;

  /// Where each of [ayahs] begins in the paragraph's text.
  List<int> get verseStarts;

  /// The laid-out paragraph, or null while it is not on screen.
  RenderParagraph? get paragraph;
}

/// Finds verses on screen in the mushaf, whose pages are flowing text, not
/// one widget per verse: which verse is at a given height, and where a
/// verse begins. Lets the mushaf save, and return to, the exact verse being
/// read rather than just its page.
class MushafVerseLocator {
  final _layouts = <MushafTextLayout>{};

  void register(MushafTextLayout layout) => _layouts.add(layout);
  void unregister(MushafTextLayout layout) => _layouts.remove(layout);

  /// The verse being read at global height [y]: the first to begin on the
  /// line at [y], or the one that line is in, or else the first verse
  /// below [y].
  Ayah? verseAt(double y) {
    Ayah? below;
    double? belowTop;
    for (final layout in _layouts) {
      final paragraph = _laidOut(layout);
      if (paragraph == null) continue;
      final top = paragraph.localToGlobal(Offset.zero).dy;
      final bottom = top + paragraph.size.height;
      if (y >= top && y < bottom) {
        // The line's extent: the text at its two edges.
        final [a, b] = [
          for (final x in [1.0, paragraph.size.width - 1])
            paragraph.getPositionForOffset(Offset(x, y - top)).offset,
        ];
        return _ayahOnLine(
          layout,
          TextRange(start: a < b ? a : b, end: (a < b ? b : a) + 1),
        );
      }
      if (top >= y && (belowTop == null || top < belowTop)) {
        belowTop = top;
        below = layout.ayahs.first;
      }
    }
    return below;
  }

  /// The global height of the top of [verseKey]'s first line, if it is laid
  /// out.
  double? topOf(String verseKey) {
    for (final layout in _layouts) {
      final index = layout.ayahs.indexWhere((a) => a.verseKey == verseKey);
      if (index < 0) continue;
      final paragraph = _laidOut(layout);
      if (paragraph == null) return null;
      // The whole verse: its first character alone can be a mark with no
      // box of its own.
      final starts = layout.verseStarts;
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: starts[index],
          extentOffset: index + 1 < starts.length
              ? starts[index + 1]
              : paragraph.text.toPlainText().length,
        ),
      );
      if (boxes.isEmpty) return null;
      final top = boxes.map((b) => b.top).reduce((a, b) => a < b ? a : b);
      return paragraph.localToGlobal(Offset(0, top)).dy;
    }
    return null;
  }

  static RenderParagraph? _laidOut(MushafTextLayout layout) {
    final paragraph = layout.paragraph;
    return paragraph != null && paragraph.attached && paragraph.hasSize
        ? paragraph
        : null;
  }

  /// The first verse to begin on [line], or else the verse the line is in.
  /// So a verse brought to the top (by its first line) is the one read
  /// back: the same view saves the same verse.
  static Ayah _ayahOnLine(MushafTextLayout layout, TextRange line) {
    final starts = layout.verseStarts;
    var index = 0;
    for (var i = 0; i < starts.length; i++) {
      if (starts[i] >= line.end) break;
      index = i;
      if (starts[i] >= line.start) break;
    }
    return layout.ayahs[index];
  }
}
