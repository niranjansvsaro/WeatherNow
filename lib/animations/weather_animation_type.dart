import 'package:flutter/material.dart';

import '../utils/weather_code_helper.dart';

/// All 10 atmospheric background environments supported by WeatherNow Level 3.
enum WeatherAnimationType {
  sunny,
  partlyCloudy,
  cloudy,
  rain,
  heavyRain,
  thunderstorm,
  snow,
  fog,
  clearNight,
  windy;

  String get label {
    switch (this) {
      case WeatherAnimationType.sunny:
        return 'Sunny';
      case WeatherAnimationType.partlyCloudy:
        return 'Partly Cloudy';
      case WeatherAnimationType.cloudy:
        return 'Cloudy';
      case WeatherAnimationType.rain:
        return 'Rain';
      case WeatherAnimationType.heavyRain:
        return 'Heavy Rain';
      case WeatherAnimationType.thunderstorm:
        return 'Thunderstorm';
      case WeatherAnimationType.snow:
        return 'Snow';
      case WeatherAnimationType.fog:
        return 'Fog / Mist';
      case WeatherAnimationType.clearNight:
        return 'Clear Night';
      case WeatherAnimationType.windy:
        return 'Windy';
    }
  }

  IconData get icon {
    switch (this) {
      case WeatherAnimationType.sunny:
        return Icons.wb_sunny_rounded;
      case WeatherAnimationType.partlyCloudy:
        return Icons.cloud_queue_rounded;
      case WeatherAnimationType.cloudy:
        return Icons.cloud_rounded;
      case WeatherAnimationType.rain:
        return Icons.water_drop_rounded;
      case WeatherAnimationType.heavyRain:
        return Icons.umbrella_rounded;
      case WeatherAnimationType.thunderstorm:
        return Icons.thunderstorm_rounded;
      case WeatherAnimationType.snow:
        return Icons.ac_unit_rounded;
      case WeatherAnimationType.fog:
        return Icons.blur_on_rounded;
      case WeatherAnimationType.clearNight:
        return Icons.nights_stay_rounded;
      case WeatherAnimationType.windy:
        return Icons.air_rounded;
    }
  }

  /// Broad category fallback for helper widgets that use [WeatherVisualType].
  WeatherVisualType toVisualType() {
    switch (this) {
      case WeatherAnimationType.sunny:
        return WeatherVisualType.sunny;
      case WeatherAnimationType.partlyCloudy:
        return WeatherVisualType.partlyCloudy;
      case WeatherAnimationType.cloudy:
      case WeatherAnimationType.fog:
      case WeatherAnimationType.windy:
        return WeatherVisualType.cloudy;
      case WeatherAnimationType.rain:
      case WeatherAnimationType.heavyRain:
        return WeatherVisualType.rainy;
      case WeatherAnimationType.thunderstorm:
        return WeatherVisualType.thunderstorm;
      case WeatherAnimationType.snow:
        return WeatherVisualType.snowy;
      case WeatherAnimationType.clearNight:
        return WeatherVisualType.night;
    }
  }
}

/// Deterministic detector mapping live Open-Meteo WMO codes, day/night flag,
/// and measured surface wind speed to one of the 10 [WeatherAnimationType]s.
///
/// Never uses random values or dummy defaults.
class WeatherAnimationDetector {
  WeatherAnimationDetector._();

  /// Sustained wind threshold (km/h) above which non-precipitating skies switch
  /// to the windy atmosphere animation.
  static const double windyThresholdKmh = 30.0;

  static WeatherAnimationType detect({
    required int weatherCode,
    required bool isDay,
    double? windSpeedKmh,
  }) {
    if (weatherCode >= 95 && weatherCode <= 99) {
      return WeatherAnimationType.thunderstorm;
    }
    if ((weatherCode >= 71 && weatherCode <= 77) ||
        weatherCode == 85 ||
        weatherCode == 86 ||
        weatherCode == 56 ||
        weatherCode == 57 ||
        weatherCode == 66 ||
        weatherCode == 67) {
      return WeatherAnimationType.snow;
    }
    if (weatherCode == 65 || weatherCode == 81 || weatherCode == 82) {
      return WeatherAnimationType.heavyRain;
    }
    if ((weatherCode >= 51 && weatherCode <= 55) ||
        weatherCode == 61 ||
        weatherCode == 63 ||
        weatherCode == 80) {
      return WeatherAnimationType.rain;
    }
    if (weatherCode == 45 || weatherCode == 48) {
      return WeatherAnimationType.fog;
    }
    if (windSpeedKmh != null && windSpeedKmh >= windyThresholdKmh) {
      return WeatherAnimationType.windy;
    }
    if (!isDay) {
      if (weatherCode == 3) {
        return WeatherAnimationType.cloudy;
      }
      return WeatherAnimationType.clearNight;
    }
    if (weatherCode == 0 || weatherCode == 1) {
      return WeatherAnimationType.sunny;
    }
    if (weatherCode == 2) {
      return WeatherAnimationType.partlyCloudy;
    }
    return WeatherAnimationType.cloudy;
  }
}
