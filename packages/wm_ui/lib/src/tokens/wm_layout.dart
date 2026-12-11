import 'package:flutter/material.dart';

/// Spacing on a 4 pt grid, plus the screen padding from the brief.
abstract final class WmSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screen = 20;
}

/// Corner radii: inputs 8, cards 12, buttons and chips are pills.
abstract final class WmRadius {
  static const double input = 8;
  static const double card = 12;
  static const double pill = 999;
}

/// Sizes that must not change per component.
abstract final class WmSizes {
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double icon = 24;
  static const double iconStroke = 1.5;
}

/// Motion: 200 ms, ease-out. Respects the system "reduce motion" setting.
abstract final class WmMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  /// Returns [Duration.zero] when the user has reduced motion switched on.
  static Duration of(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
