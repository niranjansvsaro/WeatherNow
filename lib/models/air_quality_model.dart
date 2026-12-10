import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Supported Air Quality Index scales returned by Open-Meteo.
enum AqiScale {
  usAqi,
  europeanAqi;

  String get displayLabel =>
      this == AqiScale.usAqi ? 'US AQI' : 'European AQI';
}

/// Categorized air quality classification & general health guidance.
class AqiCategoryInfo {
  final String label;
  final String summary;
  final String guidance;
  final Color color;

  const AqiCategoryInfo({
    required this.label,
    required this.summary,
    required this.guidance,
    required this.color,
  });
}

/// Parses and represents live air-quality telemetry from the Open-Meteo
/// `/v1/air-quality` API. Never invents or hardcodes pollutant values.
class AirQualityModel {
  final int? usAqi;
  final int? europeanAqi;
  final double? pm25;
  final double? pm10;
  final double? carbonMonoxide;
  final double? nitrogenDioxide;
  final double? ozone;
  final String pm25Unit;
  final String pm10Unit;
  final String coUnit;
  final String no2Unit;
  final String o3Unit;
  final DateTime fetchedAt;

  const AirQualityModel({
    this.usAqi,
    this.europeanAqi,
    this.pm25,
    this.pm10,
    this.carbonMonoxide,
    this.nitrogenDioxide,
    this.ozone,
    this.pm25Unit = 'μg/m³',
    this.pm10Unit = 'μg/m³',
    this.coUnit = 'μg/m³',
    this.no2Unit = 'μg/m³',
    this.o3Unit = 'μg/m³',
    required this.fetchedAt,
  });

  factory AirQualityModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final currentRaw = json['current'];
    if (currentRaw is! Map<String, dynamic>) {
      throw const FormatException(
        'Missing current air quality object in response.',
      );
    }

    final unitsRaw = json['current_units'];
    final units = unitsRaw is Map<String, dynamic>
        ? unitsRaw
        : const <String, dynamic>{};

    final usAqi = _readOptionalInt(currentRaw, 'us_aqi');
    final euAqi = _readOptionalInt(currentRaw, 'european_aqi');
    final pm25 = _readOptionalDouble(currentRaw, 'pm2_5');
    final pm10 = _readOptionalDouble(currentRaw, 'pm10');
    final co = _readOptionalDouble(currentRaw, 'carbon_monoxide');
    final no2 = _readOptionalDouble(currentRaw, 'nitrogen_dioxide');
    final o3 = _readOptionalDouble(currentRaw, 'ozone');

    if (usAqi == null &&
        euAqi == null &&
        pm25 == null &&
        pm10 == null &&
        co == null &&
        no2 == null &&
        o3 == null) {
      throw const FormatException('Air quality measurements unavailable.');
    }

    return AirQualityModel(
      usAqi: usAqi,
      europeanAqi: euAqi,
      pm25: pm25,
      pm10: pm10,
      carbonMonoxide: co,
      nitrogenDioxide: no2,
      ozone: o3,
      pm25Unit: _readUnit(units, 'pm2_5'),
      pm10Unit: _readUnit(units, 'pm10'),
      coUnit: _readUnit(units, 'carbon_monoxide'),
      no2Unit: _readUnit(units, 'nitrogen_dioxide'),
      o3Unit: _readUnit(units, 'ozone'),
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }

  /// Returns the numeric index for [scale], falling back only if explicitly
  /// queried via [valueForScale]. Never mixes US and European labels.
  int? valueForScale(AqiScale scale) {
    return scale == AqiScale.usAqi ? usAqi : europeanAqi;
  }

  /// Normalized 0.0–1.0 position along the visual AQI scale bar.
  double normalizedPosition(AqiScale scale) {
    final value = valueForScale(scale);
    if (value == null) return 0.0;
    final maxScale = scale == AqiScale.usAqi ? 300.0 : 120.0;
    return (value / maxScale).clamp(0.0, 1.0);
  }

  AqiCategoryInfo categoryForScale(AqiScale scale) {
    final val = valueForScale(scale);
    if (val == null) {
      return const AqiCategoryInfo(
        label: 'Unavailable',
        summary: 'No index reading reported for this scale.',
        guidance:
            'Air quality index data is currently unavailable for this location.',
        color: AppColors.secondary,
      );
    }

    if (scale == AqiScale.usAqi) {
      return _usCategory(val);
    }
    return _europeanCategory(val);
  }

  static AqiCategoryInfo _usCategory(int aqi) {
    if (aqi <= 50) {
      return const AqiCategoryInfo(
        label: 'Good',
        summary:
            'Clean, crisp air with minimal particulate matter. Ideal conditions for outdoor activities.',
        guidance:
            'Air quality is satisfactory and poses little or no risk. Enjoy outdoor workouts, cycling, or opening windows for fresh ventilation.',
        color: AppColors.successMint,
      );
    }
    if (aqi <= 100) {
      return const AqiCategoryInfo(
        label: 'Moderate',
        summary:
            'Acceptable air quality overall, with mild particulate presence for unusually sensitive groups.',
        guidance:
            'Most people can stay active outdoors normally. Unusually sensitive individuals should monitor breathing comfort during prolonged exertion.',
        color: AppColors.tertiaryAmber,
      );
    }
    if (aqi <= 150) {
      return const AqiCategoryInfo(
        label: 'Sensitive',
        summary:
            'Elevated pollutants may affect children, older adults, or respiratory-sensitive people.',
        guidance:
            'Consider shortening intense outdoor workouts if you are sensitive to airborne particulates.',
        color: Color(0xFFFB923C),
      );
    }
    if (aqi <= 200) {
      return const AqiCategoryInfo(
        label: 'Unhealthy',
        summary:
            'Increased particulate or ozone concentration across the local area.',
        guidance:
            'Reduce prolonged or heavy outdoor exertion and prefer indoor ventilation.',
        color: AppColors.error,
      );
    }
    if (aqi <= 300) {
      return const AqiCategoryInfo(
        label: 'Very Unhealthy',
        summary: 'High air pollution levels affecting all groups outdoors.',
        guidance:
            'Avoid strenuous outdoor exercise and keep windows closed where possible.',
        color: Color(0xFFC084FC),
      );
    }
    return const AqiCategoryInfo(
      label: 'Hazardous',
      summary: 'Severe particulate concentration detected by regional sensors.',
      guidance:
          'Limit outdoor exposure and remain indoors with filtered air when available.',
      color: Color(0xFFE11D48),
    );
  }

  static AqiCategoryInfo _europeanCategory(int eaqi) {
    if (eaqi <= 20) {
      return const AqiCategoryInfo(
        label: 'Good',
        summary: 'Very low pollutant concentrations on the European AQI scale.',
        guidance:
            'Air quality is good for outdoor activities and natural indoor ventilation.',
        color: AppColors.successMint,
      );
    }
    if (eaqi <= 40) {
      return const AqiCategoryInfo(
        label: 'Fair',
        summary: 'Low to moderate levels within comfortable European thresholds.',
        guidance:
            'Favorable conditions for everyday outdoor plans and exercise.',
        color: AppColors.darkPrimary,
      );
    }
    if (eaqi <= 60) {
      return const AqiCategoryInfo(
        label: 'Moderate',
        summary: 'Noticeable background particulates or ozone levels.',
        guidance:
            'General outdoor activity is fine; sensitive groups may prefer lighter exertion.',
        color: AppColors.tertiaryAmber,
      );
    }
    if (eaqi <= 80) {
      return const AqiCategoryInfo(
        label: 'Poor',
        summary: 'Elevated air pollution on the European AQI scale.',
        guidance:
            'Consider reducing intense or prolonged outdoor physical activity.',
        color: Color(0xFFFB923C),
      );
    }
    if (eaqi <= 100) {
      return const AqiCategoryInfo(
        label: 'Very Poor',
        summary: 'High pollutant concentrations may reduce air comfort.',
        guidance:
            'Minimize prolonged outdoor exertion and favor indoor activities.',
        color: AppColors.error,
      );
    }
    return const AqiCategoryInfo(
      label: 'Extremely Poor',
      summary: 'Severe pollution reading on the European AQI scale.',
      guidance: 'Avoid outdoor exertion and limit time spent outside.',
      color: Color(0xFFE11D48),
    );
  }

  static int? _readOptionalInt(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is int) return val;
    if (val is num) return val.round();
    return null;
  }

  static double? _readOptionalDouble(Map<String, dynamic> map, String key) {
    final val = map[key];
    return val is num ? val.toDouble() : null;
  }

  static String _readUnit(Map<String, dynamic> units, String key) {
    final val = units[key];
    if (val is String && val.trim().isNotEmpty) {
      return val.trim();
    }
    return 'μg/m³';
  }
}
