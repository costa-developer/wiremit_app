import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// Segmented progress bar with a caption, for example
/// "Step 1 of 3: Identity document". [current] counts from 1.
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final caption = 'Step $current of $total: $label';

    return Semantics(
      label: caption,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: WmSpacing.sm),
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i < current ? c.primary : c.border,
                      borderRadius: BorderRadius.circular(WmRadius.pill),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
