import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

enum WmButtonVariant { primary, secondary, text }

/// Primary (filled pill), secondary (outline pill) and text button.
/// Disabled when [onPressed] is null. Shows a small spinner while [isLoading].
class WmButton extends StatefulWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final bool isLoading;

  /// Fill the available width (primary and secondary usually do).
  final bool expand;
  final String? semanticLabel;

  @override
  State<WmButton> createState() => _WmButtonState();
}

class _WmButtonState extends State<WmButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    final isText = widget.variant == WmButtonVariant.text;

    final Color background;
    final Color foreground;
    BorderSide side = BorderSide.none;

    switch (widget.variant) {
      case WmButtonVariant.primary:
        background = !_enabled
            ? c.neutralContainer
            : (_pressed ? c.primaryPressed : c.primary);
        foreground = _enabled ? c.onPrimary : c.textSecondary;
      case WmButtonVariant.secondary:
        background = _pressed && _enabled ? c.neutralContainer : Colors.transparent;
        foreground = _enabled ? c.primary : c.textSecondary;
        side = BorderSide(
          color: _enabled ? c.primary : c.border,
          width: WmSizes.iconStroke,
        );
      case WmButtonVariant.text:
        background = _pressed && _enabled ? c.neutralContainer : Colors.transparent;
        foreground = _enabled ? c.primary : c.textSecondary;
    }

    final minHeight = isText ? WmSizes.minTouchTarget : WmSizes.buttonHeight;
    final shape = StadiumBorder(side: side);

    final content = Row(
      mainAxisSize: widget.expand && !isText ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          ),
          const SizedBox(width: WmSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: WmTypography.button.copyWith(color: foreground),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight,
          minWidth: WmSizes.minTouchTarget,
        ),
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          decoration: ShapeDecoration(color: background, shape: shape),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: shape,
              onTap: _enabled ? widget.onPressed : null,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.md,
                ),
                child: Center(widthFactor: 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
