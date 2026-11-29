import 'package:flutter/material.dart';

/// Metadata describing a mapped WMO weather condition.
class WeatherConditionInfo {
  final String label;
  final String shortLabel;
  final IconData icon;

  const WeatherConditionInfo({
    required this.label,
    required this.shortLabel,
    required this.icon,
  });
}

/// Maps Open-Meteo WMO weather interpretation codes to human-readable
/// descriptions and consistent rounded Material icons.
class WeatherCodeHelper {
  WeatherCodeHelper._();

  static WeatherConditionInfo fromCode(int code) {
    switch (code) {
      case 0:
        return const WeatherConditionInfo(
          label: 'Clear sky',
          shortLabel: 'Clear',
          icon: Icons.wb_sunny_rounded,
        );
      case 1:
        return const WeatherConditionInfo(
          label: 'Mainly clear',
          shortLabel: 'Clear',
          icon: Icons.wb_sunny_rounded,
        );
      case 2:
        return const WeatherConditionInfo(
          label: 'Partly cloudy',
          shortLabel: 'Partly Cloudy',
          icon: Icons.cloud_queue_rounded,
        );
      case 3:
        return const WeatherConditionInfo(
          label: 'Overcast',
          shortLabel: 'Overcast',
          icon: Icons.cloud_rounded,
        );
      case 45:
      case 48:
        return const WeatherConditionInfo(
          label: 'Fog',
          shortLabel: 'Fog',
          icon: Icons.blur_on_rounded,
        );
      case 51:
      case 53:
      case 55:
        return const WeatherConditionInfo(
          label: 'Drizzle',
          shortLabel: 'Drizzle',
          icon: Icons.grain_rounded,
        );
      case 56:
      case 57:
        return const WeatherConditionInfo(
          label: 'Freezing drizzle',
          shortLabel: 'Freezing',
          icon: Icons.ac_unit_rounded,
        );
      case 61:
      case 63:
      case 65:
        return const WeatherConditionInfo(
          label: 'Rain',
          shortLabel: 'Rain',
          icon: Icons.water_drop_rounded,
        );
      case 66:
      case 67:
        return const WeatherConditionInfo(
          label: 'Freezing rain',
          shortLabel: 'Freezing Rain',
          icon: Icons.ac_unit_rounded,
        );
      case 71:
      case 73:
      case 75:
        return const WeatherConditionInfo(
          label: 'Snow',
          shortLabel: 'Snow',
          icon: Icons.ac_unit_rounded,
        );
      case 77:
        return const WeatherConditionInfo(
          label: 'Snow grains',
          shortLabel: 'Snow',
          icon: Icons.ac_unit_rounded,
        );
      case 80:
      case 81:
      case 82:
        return const WeatherConditionInfo(
          label: 'Rain showers',
          shortLabel: 'Showers',
          icon: Icons.umbrella_rounded,
        );
      case 85:
      case 86:
        return const WeatherConditionInfo(
          label: 'Snow showers',
          shortLabel: 'Snow',
          icon: Icons.ac_unit_rounded,
        );
      case 95:
        return const WeatherConditionInfo(
          label: 'Thunderstorm',
          shortLabel: 'Storm',
          icon: Icons.thunderstorm_rounded,
        );
      case 96:
      case 99:
        return const WeatherConditionInfo(
          label: 'Thunderstorm with hail',
          shortLabel: 'Hail Storm',
          icon: Icons.thunderstorm_rounded,
        );
      default:
        return const WeatherConditionInfo(
          label: 'Weather unavailable',
          shortLabel: 'Unknown',
          icon: Icons.cloud_outlined,
        );
    }
  }
}
