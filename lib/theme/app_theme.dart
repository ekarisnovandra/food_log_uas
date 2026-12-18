import 'package:flutter/material.dart';

class AppColors {
  // Background & surface tokens
  static const surface = Color(0xFFF6F8F4);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFE4EAE0);

  // Primary text tokens (AA contrast on white & surface)
  static const ink = Color(0xFF16241B);
  static const secondary = Color(0xFF4E5F54);

  // Emerald (primary actions & active navigation)
  static const green = Color(0xFF23895A);
  static const greenLight = Color(0xFF2FA36A);
  static const darkGreen = Color(0xFF1B6B45);
  static const deepGreen = Color(0xFF1B6E46);
  static const softGreen = Color(0xFFE8F5E0);

  // Lime (progress, hero gradient & charts)
  static const lime = Color(0xFF53B82A);
  static const heroStart = Color(0xFFEAF8D6);
  static const heroEnd = Color(0xFFDCF3BE);
  static const heroBorder = Color(0xFFCEE9AE);
  static const barInactive = Color(0xFFCBE6B0);
  static const barActive = Color(0xFFB4DF8B);

  // Orange (exclusively for protein)
  static const orange = Color(0xFFE08A2E);
  static const orangeDark = Color(0xFFC97316);
  static const softOrange = Color(0xFFFFF2DF);

  // Destructive (delete / reset)
  static const danger = Color(0xFFDC2626);
  static const softDanger = Color(0xFFFEF2F2);
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    onPrimary: Colors.white,
    secondary: AppColors.lime,
    error: AppColors.danger,
    onError: Colors.white,
    surface: AppColors.card,
    onSurface: AppColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: colorScheme,
    dividerColor: AppColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: AppColors.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: AppColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      bodyMedium: TextStyle(color: AppColors.ink, fontSize: 14),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      hintStyle: const TextStyle(color: AppColors.secondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.green, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkGreen,
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkGreen,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}
