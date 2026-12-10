import 'package:flutter/material.dart';

/// Liquid Glass color tokens and Material 3 themes matching the WeatherNow
/// Level 3 Google Stitch design system (`12188459927482166121`).
class AppColors {
  AppColors._();

  // Core Brand & Semantic Accents
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDeep = Color(0xFF004AC6);
  static const Color secondary = Color(0xFF38BDF8);
  static const Color secondaryCyan = Color(0xFF7BD0FF);
  static const Color stitchSky = Color(0xFF8ED5FF);
  static const Color tertiaryAmber = Color(0xFFFFC42F);
  static const Color tertiaryAmberDeep = Color(0xFFF9BD22);
  static const Color tertiaryFixed = Color(0xFFFFDF9F);
  static const Color success = Color(0xFF16A34A);
  static const Color successMint = Color(0xFF34D399);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Light Mode Liquid Glass Surface Tokens
  static const Color lightBackground = Color(0xFFF5F8FF);
  static const Color lightSurfaceLow = Color(0xFFF1F4FB);
  static const Color lightSurfaceContainer = Color(0xFFEBEEF5);
  static const Color lightSurfaceHigh = Color(0xFFE5E8EF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimaryText = Color(0xFF172554);
  static const Color lightSecondaryText = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightPrimaryFixed = Color(0xFFDBE1FF);
  static const Color lightSecondaryFixed = Color(0xFFC4E7FF);

  // Dark Mode Liquid Glass Surface Tokens (Stitch L3 Midnight Obsidian)
  static const Color darkBackground = Color(0xFF0A1326);
  static const Color darkSurfaceLowest = Color(0xFF050E21);
  static const Color darkSurfaceLow = Color(0xFF131B2F);
  static const Color darkSurfaceContainer = Color(0xFF171F33);
  static const Color darkSurfaceHigh = Color(0xFF212A3E);
  static const Color darkSurfaceHighest = Color(0xFF2C3449);
  static const Color darkCard = Color(0xFF171F33);
  static const Color darkPrimaryText = Color(0xFFDAE2FD);
  static const Color darkSecondaryText = Color(0xFFBDC8D1);
  static const Color darkBorder = Color(0xFF3E484F);
  static const Color darkPrimary = Color(0xFF8ED5FF);
  static const Color darkSecondaryPeriwinkle = Color(0xFFB4C5FF);
  static const Color darkPrimaryContainer = Color(0xFF38BDF8);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: const Color(0xFF001E2C),
      tertiary: AppColors.tertiaryAmberDeep,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightPrimaryText,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      cardColor: AppColors.lightCard,
      dividerColor: AppColors.lightBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.lightPrimaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: _buildTextTheme(
        primaryText: AppColors.lightPrimaryText,
        secondaryText: AppColors.lightSecondaryText,
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkPrimaryContainer,
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: const Color(0xFF00354A),
      primaryContainer: AppColors.darkPrimaryContainer,
      secondary: AppColors.darkSecondaryPeriwinkle,
      onSecondary: const Color(0xFF002A78),
      tertiary: AppColors.tertiaryAmber,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkPrimaryText,
      error: AppColors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardColor: AppColors.darkCard,
      dividerColor: AppColors.darkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkPrimaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: _buildTextTheme(
        primaryText: AppColors.darkPrimaryText,
        secondaryText: AppColors.darkSecondaryText,
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 64,
        fontWeight: FontWeight.w300,
        letterSpacing: -1.6,
        height: 1.05,
        color: primaryText,
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        color: primaryText,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        color: primaryText,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: primaryText,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: secondaryText,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryText,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: primaryText,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: secondaryText,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: secondaryText,
      ),
    );
  }
}
