import 'package:flutter/material.dart';

/// Warm bronze-and-cream palette: cream pages, white cards, bronze actions.
class DesignColors {
  // Bronze. Text and icons placed on it use [onPrimary].
  static const Color primary = Color(0xFF8A5E38);
  static const Color primaryDark = Color(0xFF5A3C22);
  static const Color primaryLight = Color(0xFFD4A373);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Highlights. [accent] is decorative only: it is too pale for text on cream.
  static const Color accent = Color(0xFFC59B6D);
  static const Color accentSecondary = Color(0xFFB9553A); // Terracotta

  // Surfaces.
  static const Color background = Color(0xFFFAF6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFFF1E9E0);
  static const Color divider = Color(0xFFEAE1D8);

  // Status.
  static const Color error = Color(0xFFC94A4A);
  static const Color success = Color(0xFF3F7A5A);
  static const Color warning = Color(0xFF9A6412);

  // Text.
  static const Color textPrimary = Color(0xFF2C2219);
  static const Color textSecondary = Color(0xFF6E6053);
  static const Color textTertiary = Color(0xFF87786B);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFB98458), primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Darkens the lower part of a photo so white text stays readable.
  static const LinearGradient photoScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0, 0.35, 1],
    colors: [Color(0x40000000), Color(0x0D000000), Color(0xD91E140C)],
  );
}

class Corners {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 26;
}

class Spacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

class AppTypography {
  // Headings
  static const TextStyle largeTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: DesignColors.textPrimary,
    height: 1.1,
    letterSpacing: -0.5,
  );

  static const TextStyle title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: DesignColors.textPrimary,
    height: 1.2,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: DesignColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle subtitleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: DesignColors.textPrimary,
  );

  // Body
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: DesignColors.textSecondary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: DesignColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: DesignColors.textTertiary,
    letterSpacing: 0.5,
  );
}
