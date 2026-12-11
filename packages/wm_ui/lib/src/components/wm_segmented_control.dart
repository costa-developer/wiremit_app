import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import '../tokens/wm_typography.dart';

/// Pill-shaped picker, for example Passport / National ID / Licence.
class WmSegmentedControl extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.semanticLabel,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(WmSpacing.xs),
        decoration: BoxDecoration(
          color: c.neutralContainer,
          borderRadius: BorderRadius.circular(WmRadius.pill),
        ),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: _Segment(
                  label: labels[i],
                  selected: i == selectedIndex,
                  onTap: () => onChanged(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wm;
    const shape = StadiumBorder();
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
        decoration: ShapeDecoration(
          color: selected ? c.primary : Colors.transparent,
          shape: shape,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WmSpacing.sm,
                vertical: WmSpacing.sm,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: WmTypography.button.copyWith(
                    color: selected ? c.onPrimary : c.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
