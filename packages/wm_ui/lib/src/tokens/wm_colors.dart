import 'package:flutter/material.dart';

/// Semantic colour tokens. Components read these, never raw hex values.
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.error,
    required this.errorContainer,
    required this.neutralContainer,
  });

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color error;
  final Color errorContainer;
  final Color neutralContainer;

  static const light = WmColors(
    primary: Color(0xFF00665F),
    primaryPressed: Color(0xFF004D48),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF7F9F9),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF101818),
    textSecondary: Color(0xFF4A5858),
    border: Color(0xFFD5DDDD),
    success: Color(0xFF0B6B3A),
    successContainer: Color(0xFFDDF5E7),
    warning: Color(0xFF8A5A00),
    warningContainer: Color(0xFFFCEFD0),
    error: Color(0xFFB3261E),
    errorContainer: Color(0xFFFBE4E2),
    neutralContainer: Color(0xFFE8EDED),
  );

  static const dark = WmColors(
    primary: Color(0xFF5BD3C7),
    primaryPressed: Color(0xFF3CB5AA),
    onPrimary: Color(0xFF00201D),
    background: Color(0xFF0E1414),
    surface: Color(0xFF172020),
    textPrimary: Color(0xFFF1F5F5),
    textSecondary: Color(0xFFA9B8B8),
    border: Color(0xFF2C3A3A),
    success: Color(0xFF5FD08A),
    successContainer: Color(0xFF12301F),
    warning: Color(0xFFF2B84B),
    warningContainer: Color(0xFF3A2D0E),
    error: Color(0xFFFF8A80),
    errorContainer: Color(0xFF3F1A17),
    neutralContainer: Color(0xFF243030),
  );

  @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? error,
    Color? errorContainer,
    Color? neutralContainer,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
      neutralContainer: neutralContainer ?? this.neutralContainer,
    );
  }

  @override
  WmColors lerp(ThemeExtension<WmColors>? other, double t) {
    if (other is! WmColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return WmColors(
      primary: mix(primary, other.primary),
      primaryPressed: mix(primaryPressed, other.primaryPressed),
      onPrimary: mix(onPrimary, other.onPrimary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      border: mix(border, other.border),
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      warning: mix(warning, other.warning),
      warningContainer: mix(warningContainer, other.warningContainer),
      error: mix(error, other.error),
      errorContainer: mix(errorContainer, other.errorContainer),
      neutralContainer: mix(neutralContainer, other.neutralContainer),
    );
  }
}
