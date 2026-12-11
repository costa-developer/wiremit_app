import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';
import 'wm_avatar.dart';

/// Row with optional leading widget, title, subtitle and trailing widget.
/// Tappable when [onTap] is set, and then it keeps a 48 px touch target.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Spoken text for the whole row. Defaults to title and subtitle.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WmSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: WmSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: WmTypography.body.copyWith(color: c.textPrimary),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style:
                          WmTypography.caption.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: WmSpacing.md),
              Flexible(
                flex: 0,
                child: Align(alignment: Alignment.centerRight, child: trailing),
              ),
            ],
          ],
        ),
      ),
    );

    final label = semanticLabel ?? (subtitle == null ? title : '$title, $subtitle');

    if (onTap == null) {
      return Semantics(label: label, container: true, child: row);
    }

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(WmRadius.card),
        onTap: onTap,
        child: row,
      ),
    );
  }
}
