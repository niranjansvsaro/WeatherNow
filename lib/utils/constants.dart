import 'package:flutter/material.dart';

/// Theme preference options supported by WeatherNow.
enum AppThemePreference {
  light,
  dark,
  system;

  String get storageValue => name;

  String get label {
    switch (this) {
      case AppThemePreference.light:
        return 'Light';
      case AppThemePreference.dark:
        return 'Dark';
      case AppThemePreference.system:
        return 'System';
    }
  }

  ThemeMode get themeMode {
    switch (this) {
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
      case AppThemePreference.system:
        return ThemeMode.system;
    }
  }

  static AppThemePreference fromStorage(String? value) {
    switch (value) {
      case 'light':
        return AppThemePreference.light;
      case 'dark':
        return AppThemePreference.dark;
      case 'system':
        return AppThemePreference.system;
      default:
        return AppThemePreference.system;
    }
  }
}

/// Application-wide constants and formatting helpers for WeatherNow Level 3.
class AppConstants {
  AppConstants._();

  static const String appName = 'WeatherNow';
  static const String appVersion = '3.0.0';
  static const String weatherProvider = 'Open-Meteo';

  // Open-Meteo Forecast & Geocoding endpoints
  static const String weatherBaseUrl = 'api.open-meteo.com';
  static const String weatherForecastPath = '/v1/forecast';
  static const String geocodingBaseUrl = 'geocoding-api.open-meteo.com';
  static const String geocodingSearchPath = '/v1/search';

  // Open-Meteo Air Quality endpoint
  static const String airQualityBaseUrl = 'air-quality-api.open-meteo.com';
  static const String airQualityPath = '/v1/air-quality';

  static const Duration apiTimeout = Duration(seconds: 12);

  // SharedPreferences storage keys (Level 1-3 backwards compatible)
  static const String prefUseFahrenheit = 'use_fahrenheit';
  static const String prefIsDarkMode = 'is_dark_mode';
  static const String prefThemeMode = 'theme_mode';
  static const String prefAnimationsEnabled = 'animations_enabled';
  static const String prefReducedMotion = 'reduced_motion';
  static const String prefUseCurrentLocation = 'use_current_location';
  static const String prefSelectedCity = 'selected_city';
  static const String prefDefaultCity = 'default_city';
  static const String prefRecentCities = 'recent_cities';
  static const String prefFavoriteCities = 'favorite_cities';
  static const String prefUseEuropeanAqi = 'use_european_aqi';

  // Notification preference keys
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefRainRemindersEnabled = 'rain_reminders_enabled';
  static const String prefDailySummaryEnabled = 'daily_summary_enabled';
  static const String prefTempShiftAlertsEnabled = 'temp_shift_alerts_enabled';
  static const String prefDailySummaryHour = 'daily_summary_hour';
  static const String prefDailySummaryMinute = 'daily_summary_minute';
  static const String prefNotificationHistory = 'notification_history';

  static const int maxRecentCities = 5;
  static const int maxFavoriteCities = 12;
  static const int maxNotificationHistory = 25;

  /// Converts temperature from Celsius to Fahrenheit: F = (C * 9 / 5) + 32.
  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9.0 / 5.0) + 32.0;
  }

  /// Formats a Celsius temperature according to the selected unit.
  static String formatTemperature(
    double celsius, {
    required bool useFahrenheit,
    bool includeUnit = true,
  }) {
    final value = useFahrenheit ? celsiusToFahrenheit(celsius) : celsius;
    final rounded = value.round();
    if (!includeUnit) return '$rounded°';
    return '$rounded°${useFahrenheit ? 'F' : 'C'}';
  }

  /// Formats a temperature delta (e.g. `+3°C` or `-2°F`).
  static String formatTemperatureDelta(
    double deltaCelsius, {
    required bool useFahrenheit,
  }) {
    final delta = useFahrenheit ? deltaCelsius * 9.0 / 5.0 : deltaCelsius;
    final rounded = delta.round();
    final sign = rounded > 0 ? '+' : '';
    return '$sign$rounded°${useFahrenheit ? 'F' : 'C'}';
  }

  /// Formats a UV index value into a human-readable severity category.
  static String uvCategoryLabel(double uvIndex) {
    if (uvIndex < 3) return 'Low';
    if (uvIndex < 6) return 'Moderate';
    if (uvIndex < 8) return 'High';
    if (uvIndex < 11) return 'Very High';
    return 'Extreme';
  }

  /// Converts wind azimuth degrees (`0–360`) into an 8- or 16-point compass code.
  static String windCompassDirection(double degrees) {
    const dirs = [
      'N',
      'NNE',
      'NE',
      'ENE',
      'E',
      'ESE',
      'SE',
      'SSE',
      'S',
      'SSW',
      'SW',
      'WSW',
      'W',
      'WNW',
      'NW',
      'NNW',
    ];
    final normalized = ((degrees % 360) + 360) % 360;
    final idx = ((normalized + 11.25) / 22.5).floor() % 16;
    return dirs[idx];
  }

  /// Formats visibility in meters to kilometers (e.g. `14 km` or `4.5 km`).
  static String formatVisibilityKm(double meters) {
    final km = meters / 1000.0;
    if (km >= 10) {
      return '${km.toStringAsFixed(0)} km';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  /// Formats barometric pressure in hPa (`1012 hPa`) with a short condition tag.
  static String pressureCategoryLabel(double hpa) {
    if (hpa >= 1020) return 'High';
    if (hpa >= 1008) return 'Steady';
    return 'Low';
  }

  /// Parses an ISO-8601 local timestamp returned by Open-Meteo (`YYYY-MM-DDTHH:MM`).
  static DateTime? tryParseApiDateTime(dynamic raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }
}
