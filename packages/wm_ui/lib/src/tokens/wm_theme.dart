import 'package:flutter/material.dart';

import 'wm_colors.dart';
import 'wm_typography.dart';

/// Builds the light and dark [ThemeData] from the tokens.
/// Change a value in the token files and the whole app follows.
abstract final class WmTheme {
  static ThemeData get light => _build(WmColors.light, Brightness.light);
  static ThemeData get dark => _build(WmColors.dark, Brightness.dark);

  static ThemeData _build(WmColors c, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.primary,
      brightness: brightness,
    ).copyWith(
      primary: c.primary,
      onPrimary: c.onPrimary,
      surface: c.surface,
      onSurface: c.textPrimary,
      error: c.error,
      outline: c.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: WmTypography.family,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      dividerColor: c.border,
      textTheme: TextTheme(
        displayLarge: WmTypography.display.copyWith(color: c.textPrimary),
        titleLarge: WmTypography.title.copyWith(color: c.textPrimary),
        titleMedium: WmTypography.heading.copyWith(color: c.textPrimary),
        bodyMedium: WmTypography.body.copyWith(color: c.textPrimary),
        bodySmall: WmTypography.caption.copyWith(color: c.textSecondary),
        labelLarge: WmTypography.button.copyWith(color: c.textPrimary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: WmTypography.heading.copyWith(color: c.textPrimary),
      ),
      extensions: [c],
    );
  }
}

/// Shortcut: `context.wm.primary` instead of looking up the extension.
extension WmThemeContext on BuildContext {
  WmColors get wm => Theme.of(this).extension<WmColors>()!;
}
