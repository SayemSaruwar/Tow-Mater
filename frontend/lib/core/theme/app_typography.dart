import 'package:flutter/material.dart';

/// Design-system type scale mapped onto Material's TextTheme slots.
///
/// displayLarge   Large title   34 / 800, -3.5% tracking
/// headlineLarge  Home title    30 / 800
/// titleLarge     Section title 19 / 700
/// titleMedium    Card title    17 / 600
/// titleSmall     Row title     15 / 600
/// bodyLarge      Body          15 / 400
/// bodyMedium     Caption       13 / 400
/// labelSmall     Label         11.5 / 600
/// labelLarge     Chip          14 / 500
class AppTypography {
  static const String fontFamily = 'Inter';

  static TextTheme textTheme(Color ink) {
    TextStyle s(double size, FontWeight w, {double? tracking}) => TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: w,
          color: ink,
          letterSpacing: tracking == null ? null : size * tracking,
        );
    return TextTheme(
      displayLarge: s(34, FontWeight.w800, tracking: -0.035),
      headlineLarge: s(30, FontWeight.w800),
      titleLarge: s(19, FontWeight.w700),
      titleMedium: s(17, FontWeight.w600),
      titleSmall: s(15, FontWeight.w600),
      bodyLarge: s(15, FontWeight.w400),
      bodyMedium: s(13, FontWeight.w400),
      labelSmall: s(11.5, FontWeight.w600),
      labelLarge: s(14, FontWeight.w500),
    );
  }
}
