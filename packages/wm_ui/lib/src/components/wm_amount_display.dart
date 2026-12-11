import 'package:flutter/material.dart';

import '../formatters/money_formatter.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// Shows an amount in the Display style with tabular figures.
/// [minorUnits] is money in cents. When [hidden] is true the value is masked.
class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.minorUnits,
    this.currency = 'USD',
    this.hidden = false,
    this.style,
  });

  final int minorUnits;
  final String currency;
  final bool hidden;

  /// Override the style (for example a smaller size in a list row).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final base = (style ?? WmTypography.display).copyWith(color: c.textPrimary);

    final visibleText = MoneyFormatter.format(minorUnits, currency: currency);
    final text = hidden ? '$currency ••••••' : visibleText;
    final spoken = hidden ? 'Balance hidden' : visibleText;

    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: AnimatedSwitcher(
        duration: WmMotion.of(context),
        child: Text(
          text,
          key: ValueKey(text),
          style: base,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
