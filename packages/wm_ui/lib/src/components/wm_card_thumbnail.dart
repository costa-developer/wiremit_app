import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import 'wm_card_tile.dart';

/// Tiny card image for summaries: brand mark and last four digits only.
/// Decorative, because the text next to it already describes the card.
class WmCardThumbnail extends StatelessWidget {
  const WmCardThumbnail({super.key, required this.last4, this.width = 72});

  final String last4;
  final double width;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: 'Poppins',
      color: WmCardTile.brandInk,
      fontSize: 10,
      height: 1.3,
      fontWeight: FontWeight.w600,
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: 1.586,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(WmRadius.input),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [WmCardTile.brandTop, WmCardTile.brandBottom],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(WmSpacing.sm),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'wiremit',
                      textScaler: TextScaler.noScaling,
                      style: style,
                    ),
                    const SizedBox(height: WmSpacing.sm),
                    Text(
                      '•••• $last4',
                      textScaler: TextScaler.noScaling,
                      style: style,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
