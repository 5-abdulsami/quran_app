import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../domain/models/app_settings.dart';
import '../../ui/widgets/pinch_recognizer.dart';
import '../settings/settings_controller.dart';

/// Pinching [child], a positioned list of Quran text, changes the text size:
/// the Arabic and the translation together, or the mushaf's own size when
/// [mushaf]. What is between the fingers stays there as the text grows.
class PinchTextSize extends ConsumerStatefulWidget {
  const PinchTextSize({
    required this.scroll,
    required this.positions,
    required this.child,
    this.mushaf = false,
    super.key,
  });

  final ItemScrollController scroll;
  final ItemPositionsListener positions;
  final bool mushaf;
  final Widget child;

  @override
  ConsumerState<PinchTextSize> createState() => _PinchTextSizeState();
}

class _PinchTextSizeState extends ConsumerState<PinchTextSize> {
  /// The sizes when the pinch began.
  late AppSettings _start;

  /// The list item under the fingers then, and where they were: both as
  /// fractions of the list's height.
  ItemPosition? _item;
  double _focal = 0;

  double _arabicSize(AppSettings s) =>
      widget.mushaf ? s.mushafFontSize : s.arabicFontSize;

  void _onStart(Offset focal) {
    _start = ref.read(settingsControllerProvider);
    final box = context.findRenderObject()! as RenderBox;
    _focal = box.globalToLocal(focal).dy / box.size.height;
    _item = widget.positions.itemPositions.value
        .where(
          (p) => p.itemLeadingEdge <= _focal && p.itemTrailingEdge >= _focal,
        )
        .firstOrNull;
  }

  void _onUpdate(double scale) {
    // Whole steps: each one lays the text out again and is saved.
    double sized(double size) => (size * scale).roundToDouble();
    final controller = ref.read(settingsControllerProvider.notifier);
    final before = ref.read(settingsControllerProvider);
    if (widget.mushaf) {
      controller.setMushafFontSize(sized(_start.mushafFontSize)).ignore();
    } else {
      controller
          .setReaderFontSizes(
            arabic: sized(_start.arabicFontSize),
            translation: sized(_start.translationFontSize),
          )
          .ignore();
    }
    final after = ref.read(settingsControllerProvider);
    if (!identical(before, after)) _keepInPlace(after);
  }

  /// Puts the item under the fingers back where they are, in the same frame
  /// as its new size.
  void _keepInPlace(AppSettings now) {
    final item = _item;
    if (item == null || !widget.scroll.isAttached) return;
    // Bigger text is both wider and taller, so a passage's height grows with
    // the square of its size.
    final growth = _arabicSize(now) / _arabicSize(_start);
    widget.scroll.jumpTo(
      index: item.index,
      alignment: _focal - (_focal - item.itemLeadingEdge) * growth * growth,
    );
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    gestures: {
      PinchGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<PinchGestureRecognizer>(
            PinchGestureRecognizer.new,
            (pinch) => pinch
              ..onStart = _onStart
              ..onUpdate = _onUpdate,
          ),
    },
    child: widget.child,
  );
}
