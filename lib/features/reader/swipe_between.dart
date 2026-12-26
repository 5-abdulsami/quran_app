import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Where a swipe leads: the surah or juz's name, and how to open it.
typedef ReaderNeighbour = ({String label, VoidCallback open});

/// Swiping sideways opens the next or previous surah (or juz). The side it
/// leads to follows the app's direction, as its Next button does: in English
/// a swipe to the left goes forward, in Urdu and Arabic one to the right.
///
/// While the finger moves, the name of what would open shows at that edge; it
/// fills in once letting go will open it, so a stray swipe is easy to take
/// back.
class SwipeBetween extends StatefulWidget {
  const SwipeBetween({
    required this.child,
    this.previous,
    this.next,
    super.key,
  });

  final ReaderNeighbour? previous;
  final ReaderNeighbour? next;
  final Widget child;

  @override
  State<SwipeBetween> createState() => _SwipeBetweenState();
}

class _SwipeBetweenState extends State<SwipeBetween> {
  /// How far the finger has moved, towards the right.
  final _dragged = ValueNotifier<double>(0);

  static const _showAfter = 16.0;
  static const _openAfter = 96.0;

  /// A quick flick opens too, once the name has shown.
  static const _flick = 700.0;

  @override
  void dispose() {
    _dragged.dispose();
    super.dispose();
  }

  ReaderNeighbour? _towards(double dx) =>
      (dx < 0) == (Directionality.of(context) == TextDirection.ltr)
      ? widget.next
      : widget.previous;

  void _onUpdate(DragUpdateDetails details) {
    final before = _dragged.value;
    final now = before + details.delta.dx;
    _dragged.value = now;
    if (before.abs() < _openAfter &&
        now.abs() >= _openAfter &&
        _towards(now) != null) {
      HapticFeedback.selectionClick();
    }
  }

  void _onEnd(DragEndDetails details) {
    final dx = _dragged.value;
    _dragged.value = 0;
    final velocity = details.primaryVelocity ?? 0;
    final flicked =
        dx.abs() >= _showAfter &&
        velocity.abs() >= _flick &&
        velocity.sign == dx.sign;
    // Flicking back takes the swipe back.
    final returned = velocity.abs() >= _flick && velocity.sign != dx.sign;
    if (flicked || (dx.abs() >= _openAfter && !returned)) {
      _towards(dx)?.open();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    // Screen readers have the Previous and Next buttons.
    excludeFromSemantics: true,
    onHorizontalDragUpdate: _onUpdate,
    onHorizontalDragEnd: _onEnd,
    onHorizontalDragCancel: () => _dragged.value = 0,
    child: Stack(
      children: [
        Positioned.fill(child: widget.child),
        Positioned.fill(
          child: IgnorePointer(
            child: ValueListenableBuilder(
              valueListenable: _dragged,
              builder: (context, dx, _) {
                final neighbour = _towards(dx);
                if (neighbour == null || dx.abs() < _showAfter) {
                  return const SizedBox.shrink();
                }
                return Align(
                  alignment: dx < 0
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: _Destination(
                    label: neighbour.label,
                    toTheRight: dx < 0,
                    ready: dx.abs() >= _openAfter,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    ),
  );
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.label,
    required this.toTheRight,
    required this.ready,
  });

  final String label;
  final bool toTheRight;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = ready ? scheme.onPrimary : scheme.onPrimaryContainer;
    // Drawn left to right, so the arrow is always on the outer side.
    final arrow = Icon(
      toTheRight ? Icons.chevron_right : Icons.chevron_left,
      color: ink,
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ready ? scheme.primary : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        spacing: 4,
        children: [
          if (!toTheRight) arrow,
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(color: ink),
            ),
          ),
          if (toTheRight) arrow,
        ],
      ),
    );
  }
}
