import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// Circle with initials, such as "RM". Decorative: screen readers skip it.
class WmInitialsAvatar extends StatelessWidget {
  const WmInitialsAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.neutralContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          _initials,
          style: WmTypography.body.copyWith(
            color: c.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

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
