import 'package:flutter/painting.dart';

/// Type scale from the brief. Font is Poppins, bundled with the app.
/// Line height in Flutter is a multiplier, so height = lineHeight / size.
/// Colour is intentionally left out: components apply it from WmColors.
abstract final class WmTypography {
  static const String family = 'Poppins';

  /// 32 / 40, SemiBold. Amounts and balances, with tabular figures.
  static const display = TextStyle(
    fontFamily: family,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 22 / 28, SemiBold. Screen titles, liveness prompts.
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );

  /// 17 / 24, Medium. Section headings, app bar.
  static const heading = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );

  /// 15 / 22, Regular. Default text.
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );

  /// 13 / 18, Regular. Hints, labels, metadata.
  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  /// 15 / 20, SemiBold. Buttons.
  static const button = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );
}
