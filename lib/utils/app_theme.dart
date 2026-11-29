import 'package:flutter/material.dart';

/// Color tokens and Material 3 light/dark themes aligned with the WeatherNow
/// Google Stitch design system.
class AppColors {
  AppColors._();

  // Brand & Semantic colors
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDeep = Color(0xFF004AC6);
  static const Color secondary = Color(0xFF38BDF8);
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFEF4444);

  // Light surface palette
  static const Color lightBackground = Color(0xFFF5F8FF);
  static const Color lightSurfaceLow = Color(0xFFF1F4FB);
  static const Color lightSurfaceContainer = Color(0xFFEBEEF5);
  static const Color lightSurfaceHigh = Color(0xFFE5E8EF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimaryText = Color(0xFF172554);
  static const Color lightSecondaryText = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightPrimaryFixed = Color(0xFFDBE1FF);
  static const Color lightSecondaryFixed = Color(0xFFC4E7FF);

  // Dark surface palette
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurfaceLow = Color(0xFF111A2E);
  static const Color darkSurfaceContainer = Color(0xFF17223B);
  static const Color darkSurfaceHigh = Color(0xFF1E2B4A);
  static const Color darkCard = Color(0xFF141E36);
  static const Color darkPrimaryText = Color(0xFFF1F5F9);
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF233252);
  static const Color darkPrimary = Color(0xFF3B82F6);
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
        backgroundColor: AppColors.lightBackground,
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
      seedColor: AppColors.darkPrimary,
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: const Color(0xFF001E2C),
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
        backgroundColor: AppColors.darkBackground,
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
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.05,
        color: primaryText,
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: primaryText,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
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
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryText,
      ),
    );
  }
}
