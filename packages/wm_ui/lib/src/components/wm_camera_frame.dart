import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

enum WmFrameShape {
  /// Landscape rectangle with corner guides, for ID documents.
  document,

  /// Portrait oval with a progress ring, for the liveness check.
  face,
}

/// Framing guide laid over a camera preview ([child]). When there is no
/// camera (simulator) it shows a placeholder, so the flow still works.
class WmCameraFrame extends StatelessWidget {
  const WmCameraFrame({
    super.key,
    this.shape = WmFrameShape.document,
    this.child,
    this.placeholder = 'Camera preview',
    this.progress = 0,
    this.semanticLabel,
  });

  final WmFrameShape shape;
  final Widget? child;
  final String placeholder;

  /// 0 to 1. Only drawn for the face oval.
  final double progress;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final isFace = shape == WmFrameShape.face;

    final content = child ??
        Container(
          color: c.neutralContainer,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(WmSpacing.lg),
          child: Text(
            placeholder,
            textAlign: TextAlign.center,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: isFace ? 3 / 4 : 1.586,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: isFace
                  ? ClipOval(child: content)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(WmRadius.card),
                      child: content,
                    ),
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: _FramePainter(
                  shape: shape,
                  color: c.primary,
                  trackColor: c.border,
                  progress: progress.clamp(0.0, 1.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({
    required this.shape,
    required this.color,
    required this.trackColor,
    required this.progress,
  });

  final WmFrameShape shape;
  final Color color;
  final Color trackColor;
  final double progress;

  static const double _stroke = 4;
  static const double _corner = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (shape == WmFrameShape.face) {
      canvas.drawOval(rect, paint..color = trackColor);
      if (progress > 0) {
        canvas.drawArc(
          rect,
          -math.pi / 2,
          2 * math.pi * progress,
          false,
          paint..color = color,
        );
      }
      return;
    }

    paint.color = color;
    final l = rect.left, t = rect.top, r = rect.right, b = rect.bottom;
    final path = Path()
      ..moveTo(l, t + _corner)
      ..lineTo(l, t)
      ..lineTo(l + _corner, t)
      ..moveTo(r - _corner, t)
      ..lineTo(r, t)
      ..lineTo(r, t + _corner)
      ..moveTo(r, b - _corner)
      ..lineTo(r, b)
      ..lineTo(r - _corner, b)
      ..moveTo(l + _corner, b)
      ..lineTo(l, b)
      ..lineTo(l, b - _corner);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.progress != progress;
}
