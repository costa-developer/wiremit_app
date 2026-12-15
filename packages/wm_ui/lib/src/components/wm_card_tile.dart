import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

/// Wiremit card face. The number is always masked unless [revealedNumber]
/// is given. Use [compact] for dashboard rows, full size for the card screen.
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.last4,
    required this.holderName,
    required this.expiry,
    this.compact = false,
    this.revealedNumber,
  });

  final String last4;
  final String holderName;

  /// Display text such as "08/29".
  final String expiry;
  final bool compact;

  /// Full card number shown only after the user has authenticated.
  final String? revealedNumber;

  // Card artwork is brand imagery: same in light and dark.
  static const Color brandTop = Color(0xFF1D4745);
  static const Color brandBottom = Color(0xFF0B1B1B);
  static const Color brandInk = Color(0xFFFFFFFF);
  static const double _aspectRatio = 1.586;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    final pad = compact ? WmSpacing.md : WmSpacing.lg;
    final small = compact ? 10.0 : 13.0;
    final brand = compact ? 13.0 : 17.0;
    final number = compact ? 13.0 : 20.0;
    final caption = compact ? 7.0 : 8.5;

    final maskedNumber = compact ? '•••• $last4' : '••••  ••••  ••••  $last4';

    TextStyle ink(double size, {FontWeight weight = FontWeight.w400}) =>
        WmTypography.body.copyWith(
          fontSize: size,
          height: 1.3,
          fontWeight: weight,
          color: brandInk,
        );

    TextStyle label() => WmTypography.body.copyWith(
      fontSize: caption,
      height: 1.2,
      letterSpacing: 1.0,
      fontWeight: FontWeight.w500,
      color: brandInk.withValues(alpha: 0.6),
    );

    return Semantics(
      label:
          'Wiremit Visa card ending $last4, in the name of $holderName, '
          'expires $expiry',
      excludeSemantics: true,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: scaler),
        child: AspectRatio(
          aspectRatio: _aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(WmRadius.card),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(WmRadius.card),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [brandTop, brandBottom],
                      ),
                    ),
                  ),
                  // Soft diagonal sheen across the upper half.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0.0, 0.45, 0.55, 1.0],
                        colors: [
                          Colors.white.withValues(alpha: 0.14),
                          Colors.white.withValues(alpha: 0.03),
                          Colors.transparent,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Large faint rings, like the guilloche on printed cards.
                  Positioned(
                    right: -40,
                    top: -50,
                    child: _Ring(size: 190, alpha: 0.06),
                  ),
                  Positioned(
                    right: -10,
                    top: -20,
                    child: _Ring(size: 130, alpha: 0.05),
                  ),
                  // Thin top highlight edge.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(pad),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'wiremit',
                              style: ink(brand, weight: FontWeight.w600),
                            ),
                            Text(
                              'VISA',
                              style: ink(
                                brand,
                                weight: FontWeight.w700,
                              ).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _Chip(width: compact ? 26 : 38),
                            SizedBox(width: compact ? 6 : 10),
                            Icon(
                              Icons.contactless_outlined,
                              size: compact ? 16 : 24,
                              color: brandInk.withValues(alpha: 0.75),
                            ),
                          ],
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            revealedNumber ?? maskedNumber,
                            style: ink(number, weight: FontWeight.w500)
                                .copyWith(
                                  letterSpacing: compact ? 0.5 : 1.5,
                                  fontFamily: 'monospace',
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x66000000),
                                      offset: Offset(0, 1),
                                      blurRadius: 1.5,
                                    ),
                                  ],
                                ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('CARD HOLDER', style: label()),
                                  Text(
                                    holderName.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: ink(small, weight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: WmSpacing.sm),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('VALID THRU', style: label()),
                                Text(
                                  expiry,
                                  style: ink(small, weight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: alpha),
          width: 1.5,
        ),
      ),
    );
  }
}

/// EMV chip: gold plate with the contact lines etched in.
class _Chip extends StatelessWidget {
  const _Chip({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 0.78;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9CE86), Color(0xFFB8913F), Color(0xFFD9B864)],
        ),
        border: Border.all(
          color: const Color(0xFF7A5E22).withValues(alpha: 0.5),
          width: 0.6,
        ),
      ),
      child: CustomPaint(painter: _ChipLines()),
    );
  }
}

class _ChipLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF6B4F1A).withValues(alpha: 0.55)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    canvas.drawLine(Offset(0, h * 0.5), Offset(w, h * 0.5), p);
    canvas.drawLine(Offset(w * 0.34, 0), Offset(w * 0.34, h), p);
    canvas.drawLine(Offset(w * 0.66, 0), Offset(w * 0.66, h), p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.25, w * 0.32, h * 0.5),
        Radius.circular(w * 0.08),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
