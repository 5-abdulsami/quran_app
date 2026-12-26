import 'package:flutter/gestures.dart';

/// Two fingers spreading or closing. Unlike a [ScaleGestureRecognizer] it
/// takes the gesture as soon as the second finger lands, so a pinch never
/// scrolls the list under it, presses a button or selects text; with one
/// finger it stays out of the way.
class PinchGestureRecognizer extends OneSequenceGestureRecognizer {
  PinchGestureRecognizer({super.debugOwner});

  /// Two fingers are down, centred on this global position.
  void Function(Offset focal)? onStart;

  /// How far apart they are now, relative to the start (1 = the same).
  void Function(double scale)? onUpdate;

  final _fingers = <int, Offset>{};
  double? _startSpan;

  /// Fingers landing closer than this would make the scale jump about.
  static const _minSpan = 24.0;

  double get _span {
    final [a, b, ...] = _fingers.values.toList();
    return (a - b).distance.clamp(_minSpan, double.infinity);
  }

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _fingers[event.pointer] = event.position;
    if (_fingers.length != 2) return;
    resolve(GestureDisposition.accepted);
    _startSpan = _span;
    final [a, b] = _fingers.values.toList();
    onStart?.call((a + b) / 2);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _fingers[event.pointer] = event.position;
      if (_startSpan case final start?) onUpdate?.call(_span / start);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _fingers.remove(event.pointer);
      _startSpan = null;
      stopTrackingPointer(event.pointer);
    }
  }

  /// Losing one finger to a scroll that had already begun does not end it:
  /// the second finger can still land and pinch.
  @override
  void rejectGesture(int pointer) {}

  @override
  void didStopTrackingLastPointer(int pointer) =>
      resolve(GestureDisposition.rejected);

  @override
  String get debugDescription => 'pinch';
}
