import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

/// WCAG contrast ratio between two colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  // WCAG AA: 4.5:1 for normal text.
  const minRatio = 4.5;

  void checkPalette(String name, WmColors c) {
    final pairs = <String, List<Color>>{
      'textPrimary on background': [c.textPrimary, c.background],
      'textPrimary on surface': [c.textPrimary, c.surface],
      'textSecondary on background': [c.textSecondary, c.background],
      'textSecondary on surface': [c.textSecondary, c.surface],
      'onPrimary on primary': [c.onPrimary, c.primary],
      'onPrimary on primaryPressed': [c.onPrimary, c.primaryPressed],
      'primary on background': [c.primary, c.background],
      'primary on surface': [c.primary, c.surface],
      'error on background': [c.error, c.background],
      'error on surface': [c.error, c.surface],
      'success on successContainer': [c.success, c.successContainer],
      'warning on warningContainer': [c.warning, c.warningContainer],
      'error on errorContainer': [c.error, c.errorContainer],
      'textSecondary on neutralContainer': [c.textSecondary, c.neutralContainer],
    };

    for (final entry in pairs.entries) {
      test('$name: ${entry.key} meets WCAG AA', () {
        final ratio = contrast(entry.value[0], entry.value[1]);
        expect(
          ratio,
          greaterThanOrEqualTo(minRatio),
          reason: '${entry.key} is ${ratio.toStringAsFixed(2)}:1',
        );
      });
    }
  }

  checkPalette('light', WmColors.light);
  checkPalette('dark', WmColors.dark);
}
