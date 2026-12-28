import 'package:flutter/material.dart';
import 'design_system.dart';

const _font = 'Outfit';

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: DesignColors.primary,
    onPrimary: DesignColors.onPrimary,
    primaryContainer: DesignColors.secondary,
    onPrimaryContainer: DesignColors.primaryDark,
    secondary: DesignColors.primary,
    onSecondary: DesignColors.onPrimary,
    secondaryContainer: DesignColors.secondary,
    onSecondaryContainer: DesignColors.primaryDark,
    surface: DesignColors.surface,
    onSurface: DesignColors.textPrimary,
    onSurfaceVariant: DesignColors.textSecondary,
    surfaceContainerHighest: DesignColors.secondary,
    outline: DesignColors.textTertiary,
    outlineVariant: DesignColors.divider,
    error: DesignColors.error,
    onError: DesignColors.onPrimary,
  );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );
  const buttonText = TextStyle(
    fontFamily: _font,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: _font,
    colorScheme: scheme,
    scaffoldBackgroundColor: DesignColors.background,
    textTheme: ThemeData.light().textTheme.apply(
      fontFamily: _font,
      bodyColor: DesignColors.textPrimary,
      displayColor: DesignColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: DesignColors.textPrimary,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _font,
        color: DesignColors.textPrimary,
        fontSize: 25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DesignColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: DesignColors.textSecondary),
      hintStyle: const TextStyle(color: DesignColors.textTertiary),
      prefixIconColor: DesignColors.primary,
      suffixIconColor: DesignColors.textSecondary,
      border: inputBorder(DesignColors.divider),
      enabledBorder: inputBorder(DesignColors.divider),
      focusedBorder: inputBorder(DesignColors.primary, 1.5),
      errorBorder: inputBorder(DesignColors.error),
      focusedErrorBorder: inputBorder(DesignColors.error, 1.5),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DesignColors.primary,
        foregroundColor: DesignColors.onPrimary,
        disabledBackgroundColor: DesignColors.secondary,
        disabledForegroundColor: DesignColors.textTertiary,
        elevation: 0,
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DesignColors.textPrimary,
        backgroundColor: DesignColors.surface,
        side: const BorderSide(color: DesignColors.divider),
        minimumSize: const Size(64, 50),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: DesignColors.primary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DesignColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Corners.lg),
        side: const BorderSide(color: DesignColors.divider),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DesignColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.lg)),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: DesignColors.primaryDark,
      contentTextStyle: const TextStyle(
        fontFamily: _font,
        color: DesignColors.onPrimary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: const DividerThemeData(color: DesignColors.divider),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: DesignColors.primary,
    ),
    checkboxTheme: const CheckboxThemeData(
      checkColor: WidgetStatePropertyAll(DesignColors.onPrimary),
    ),
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );
}
