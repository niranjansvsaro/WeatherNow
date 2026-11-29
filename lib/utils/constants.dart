/// Application-wide constants for WeatherNow.
class AppConstants {
  AppConstants._();

  static const String appName = 'WeatherNow';
  static const String appVersion = '1.0.0';
  static const String weatherProvider = 'Open-Meteo';

  // Open-Meteo API configuration
  static const String weatherBaseUrl = 'api.open-meteo.com';
  static const String weatherForecastPath = '/v1/forecast';
  static const String geocodingBaseUrl = 'geocoding-api.open-meteo.com';
  static const String geocodingSearchPath = '/v1/search';

  static const Duration apiTimeout = Duration(seconds: 12);

  // SharedPreferences storage keys
  static const String prefUseFahrenheit = 'use_fahrenheit';
  static const String prefIsDarkMode = 'is_dark_mode';
  static const String prefUseCurrentLocation = 'use_current_location';
  static const String prefSelectedCity = 'selected_city';
  static const String prefRecentCities = 'recent_cities';
  static const int maxRecentCities = 5;

  /// Converts temperature from Celsius to Fahrenheit.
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
}
