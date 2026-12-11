import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

/// Loading placeholder: a rounded block that pulses softly.
/// Stands still when the system "reduce motion" setting is on.
/// Decorative: wrap a group of skeletons in one Semantics("Loading") label.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = WmRadius.input,
    this.circle = false,
  });

  /// Null means fill the available width.
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  // A loading pulse is slower than the 200 ms UI transitions on purpose.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Container(
            width: widget.circle ? widget.height : widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: Color.lerp(c.neutralContainer, c.border, t),
              shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius:
                  widget.circle ? null : BorderRadius.circular(widget.radius),
            ),
          );
        },
      ),
    );
  }
}
