import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

enum WmStatus { pending, paid, active, failed, cancelled }

/// Pill chip that shows a status. Colours come from the semantic tokens.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip({super.key, required this.status, this.label});

  final WmStatus status;

  /// Overrides the default label (for example "In Apple Wallet").
  final String? label;

  String get _defaultLabel => switch (status) {
        WmStatus.pending => 'Pending',
        WmStatus.paid => 'Paid',
        WmStatus.active => 'Active',
        WmStatus.failed => 'Failed',
        WmStatus.cancelled => 'Cancelled',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.wm;

    final (Color background, Color foreground) = switch (status) {
      WmStatus.pending => (c.warningContainer, c.warning),
      WmStatus.paid || WmStatus.active => (c.successContainer, c.success),
      WmStatus.failed => (c.errorContainer, c.error),
      WmStatus.cancelled => (c.neutralContainer, c.textSecondary),
    };

    final text = label ?? _defaultLabel;

    return Semantics(
      label: 'Status: $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(WmRadius.pill),
        ),
        child: Text(
          text,
          style: WmTypography.caption.copyWith(
            color: foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
