import 'package:flutter/material.dart';

abstract final class PettoColors {
  static const cream0 = Color(0xFFFDFAF5);
  static const cream1 = Color(0xFFF7F0E6);
  static const cream2 = Color(0xFFEDE2D0);
  static const cream3 = Color(0xFFDDD0B8);

  static const amber = Color(0xFFB8682A);
  static const amberLight = Color(0xFFD4864A);
  static const amberPale = Color(0xFFFBF0E2);

  static const terra = Color(0xFF9E3C2C);
  static const terraLight = Color(0xFFC85C48);
  static const terraPale = Color(0xFFFBF0EE);

  static const sage = Color(0xFF3D7248);
  static const sageLight = Color(0xFF5E9468);
  static const sagePale = Color(0xFFEAF4EC);
  static const sageBorder = Color(0xFFB8D8BC);

  static const dusk = Color(0xFF5C4C7A);
  static const duskPale = Color(0xFFF0EEF8);
  static const duskBorder = Color(0xFFC8C0DC);

  static const rose = Color(0xFFA84860);
  static const rosePale = Color(0xFFFAF0F4);
  static const roseBorder = Color(0xFFE0B0C0);

  static const ink0 = Color(0xFF1A1008);
  static const ink1 = Color(0xFF3C240E);
  static const ink2 = Color(0xFF7A5430);
  static const ink3 = Color(0xFFB09070);

  static const white = Colors.white;
  static const shadow = Color(0x141A1008);
}

abstract final class PettoTextStyles {
  static TextStyle display(
    Color color, {
    double size = 30,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.08,
      letterSpacing: -0.6,
      fontFamily: 'Georgia',
      fontStyle: fontStyle,
    );
  }

  static TextStyle heading(Color color, {double size = 18}) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.2,
      fontFamily: 'Georgia',
    );
  }

  static TextStyle body(
    Color color, {
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double height = 1.45,
  }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0.1,
    );
  }

  static TextStyle label(
    Color color, {
    double size = 11,
    FontWeight weight = FontWeight.w700,
    double spacing = 1.1,
  }) {
    return TextStyle(
      color: color,
      fontSize: size,
      fontWeight: weight,
      height: 1.2,
      letterSpacing: spacing,
    );
  }
}

ThemeData buildPettoTheme() {
  const outline = BorderSide(color: PettoColors.cream2, width: 1.4);

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: PettoColors.cream0,
    colorScheme: const ColorScheme.light(
      primary: PettoColors.amber,
      secondary: PettoColors.sage,
      surface: PettoColors.white,
      error: PettoColors.terra,
      onPrimary: PettoColors.white,
      onSecondary: PettoColors.white,
      onSurface: PettoColors.ink0,
      onError: PettoColors.white,
    ),
    textTheme: TextTheme(
      displayLarge: PettoTextStyles.display(PettoColors.ink0, size: 34),
      headlineMedium: PettoTextStyles.display(PettoColors.ink0, size: 28),
      titleLarge: PettoTextStyles.heading(PettoColors.ink0, size: 20),
      titleMedium: PettoTextStyles.heading(PettoColors.ink0, size: 16),
      bodyLarge: PettoTextStyles.body(PettoColors.ink1, size: 15),
      bodyMedium: PettoTextStyles.body(PettoColors.ink2, size: 14),
      labelLarge: PettoTextStyles.body(
        PettoColors.white,
        size: 15,
        weight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PettoColors.white,
      labelStyle: PettoTextStyles.body(
        PettoColors.ink3,
        size: 14,
        weight: FontWeight.w500,
      ),
      hintStyle: PettoTextStyles.body(
        PettoColors.ink3,
        size: 14,
        weight: FontWeight.w400,
      ),
      prefixIconColor: PettoColors.ink3,
      suffixIconColor: PettoColors.ink3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: outline,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: outline,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: PettoColors.amber, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: PettoColors.terra, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: PettoColors.terra, width: 1.6),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: PettoColors.ink0,
      contentTextStyle: PettoTextStyles.body(
        PettoColors.white,
        size: 13,
        weight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: PettoColors.white,
      selectedColor: PettoColors.amberPale,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: const BorderSide(color: PettoColors.cream2, width: 1.2),
      labelStyle: PettoTextStyles.body(
        PettoColors.ink1,
        size: 12,
        weight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
  );
}
