// Gentle Garden theme: sage green, warm ivory, peach and lavender.
//
// All colours live here so every screen stays consistent. Text colours
// were checked for contrast (test/theme_contrast_test.dart). Light sage,
// peach and lavender are for backgrounds only; text and buttons use the
// deep shades.
//
// Safety colours (warning signs, emergency) stay clearly red on purpose.

import 'package:flutter/material.dart';

class AppColors {
  // Base
  static const ivory = Color(0xFFFBF7F0); // page background
  static const white = Color(0xFFFFFFFF); // cards
  static const ink = Color(0xFF2F3B32); // main text
  static const inkSoft = Color(0xFF55655A); // supporting text
  static const border = Color(0xFFE3DDD0); // hairlines on cards
  static const outline = Color(0xFF7D8C80); // field and button outlines

  // Sage
  static const sage = Color(0xFFA8BFA3); // decorative fills only
  static const sageSoft = Color(0xFFE7EEE4);
  static const sageDeep = Color(0xFF4E6B53); // buttons, labels, links

  // Peach
  static const peach = Color(0xFFF7D3C1);
  static const peachSoft = Color(0xFFFBE9DF);
  static const peachDeep = Color(0xFF8A4B32); // text and icons on peach

  // Lavender
  static const lavender = Color(0xFFD9D0EE);
  static const lavenderSoft = Color(0xFFEEE9F8);
  static const lavenderDeep = Color(0xFF584A85); // text and icons on lavender

  // Safety (kept red)
  static const danger = Color(0xFF9B2C2C);
  static const dangerSoft = Color(0xFFFCE8E6);
  static const dangerBorder = Color(0xFFE7B3AE);

  // Roles used by notices across screens
  static const noticeBg = peachSoft; // general "please note" boxes
  static const draftBg = peach; // DRAFT / not yet reviewed labels
  static const calmBg = lavenderSoft; // gentle secondary information
  static const dangerBg = dangerSoft; // emergency cards
}

class AppTheme {
  static const double radius = 18;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.sageDeep).copyWith(
      primary: AppColors.sageDeep,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.sageSoft,
      onPrimaryContainer: AppColors.ink,
      secondary: AppColors.lavenderDeep,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.lavenderSoft,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.peachDeep,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.peachSoft,
      onTertiaryContainer: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.danger,
      surface: AppColors.ivory,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkSoft,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.white,
      surfaceContainer: AppColors.white,
      surfaceContainerHigh: AppColors.sageSoft,
      surfaceContainerHighest: AppColors.sageSoft,
      outline: AppColors.outline,
      outlineVariant: AppColors.border,
    );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.ivory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.sageDeep,
        textColor: AppColors.ink,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 24,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.ink,
          selectedBackgroundColor: AppColors.sageSoft,
          selectedForegroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.white
              : AppColors.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.sageDeep
              : AppColors.sageSoft,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.sageDeep),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: rounded,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: rounded,
          side: const BorderSide(color: AppColors.outline),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.sageDeep,
        foregroundColor: AppColors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.sageSoft,
        side: const BorderSide(color: AppColors.border),
        shape: rounded,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
    );
  }
}
