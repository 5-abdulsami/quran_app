import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../l10n/generated/app_localizations.dart';

/// Shows [child] up to [collapsedHeight], fading out at the bottom, with a
/// "Show more" toggle. A child that already fits is shown whole, with no
/// toggle.
class ExpandableSection extends StatefulWidget {
  const ExpandableSection({
    required this.child,
    this.collapsedHeight = 220,
    this.startsOpen = false,
    super.key,
  });

  final Widget child;
  final double collapsedHeight;

  /// Shown whole at first, with "Show less".
  final bool startsOpen;

  @override
  State<ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<ExpandableSection> {
  late bool _expanded = widget.startsOpen;
  double? _naturalHeight;

  bool get _overflows =>
      _naturalHeight != null && _naturalHeight! > widget.collapsedHeight + 24;

  void _onMeasured(Size size) {
    if (size.height != _naturalHeight && mounted) {
      setState(() => _naturalHeight = size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clamp = _overflows && !_expanded;
    // One tree shape in every state, so the child keeps its state when the
    // section opens or closes.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: clamp ? widget.collapsedHeight : null,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.7, 1],
                colors: [
                  Colors.black,
                  if (clamp) Colors.transparent else Colors.black,
                ],
              ).createShader(rect),
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: double.infinity,
                  fit: OverflowBoxFit.deferToChild,
                  child: _SizeReporter(
                    onSize: _onMeasured,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_overflows)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('expandable-toggle'),
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(clamp ? Icons.expand_more : Icons.expand_less),
              label: Text(clamp ? l10n.showMore : l10n.showLess),
            ),
          ),
      ],
    );
  }
}

/// Reports its child's laid-out size after every layout that changes it.
class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) => renderObject.onSize = onSize;
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onSize);

  ValueChanged<Size> onSize;
  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reported) return;
    _reported = size;
    final reported = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onSize(reported));
  }
}
