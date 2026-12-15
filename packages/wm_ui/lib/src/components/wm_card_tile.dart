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

    final maskedNumber =
        compact ? '•••• $last4' : '••••  ••••  ••••  $last4';

    TextStyle ink(double size, {FontWeight weight = FontWeight.w400}) =>
        WmTypography.body.copyWith(
          fontSize: size,
          height: 1.3,
          fontWeight: weight,
          color: brandInk,
        );

    return Semantics(
      label: 'Wiremit Visa card ending $last4, in the name of $holderName, '
          'expires $expiry',
      excludeSemantics: true,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: scaler),
        child: AspectRatio(
          aspectRatio: _aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(WmRadius.card),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [brandTop, brandBottom],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('wiremit', style: ink(brand, weight: FontWeight.w600)),
                      Text(
                        'VISA',
                        style: ink(brand, weight: FontWeight.w600).copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      revealedNumber ?? maskedNumber,
                      style: ink(number, weight: FontWeight.w500).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          holderName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ink(small),
                        ),
                      ),
                      const SizedBox(width: WmSpacing.sm),
                      Text(expiry, style: ink(small)),
                    ],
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
