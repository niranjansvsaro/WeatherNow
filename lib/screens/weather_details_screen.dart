import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_background_helper.dart';
import '../widgets/animated_weather_background.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/weather_header.dart';

/// Screen 4 – Liquid Glass Weather Details matching Stitch L3
/// (`a6f4c3a92dd244a6b043855d12eba957`).
///
/// Displays strictly real API values:
/// - Feels-like temperature & heat index / wind-chill delta
/// - Humidity & dew point
/// - UV Index & category bar
/// - Wind speed & direction compass dial (`wind_direction_10m`)
/// - Sunrise & Sunset solar trajectory arc
/// - Precipitation probability & amount
/// - Visibility (ONLY shown when API provides it)
/// - Barometric pressure (ONLY shown when API provides it)
class WeatherDetailsScreen extends StatelessWidget {
  final CityModel city;
  final WeatherModel weather;
  final bool useFahrenheit;
  final bool animationsEnabled;
  final bool reducedMotion;

  const WeatherDetailsScreen({
    super.key,
    required this.city,
    required this.weather,
    required this.useFahrenheit,
    this.animationsEnabled = true,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: weather.weatherCode,
      isDay: weather.isDay,
      brightness: brightness,
      windSpeedKmh: weather.windSpeedKmh,
    );
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    const accent = AppColors.darkPrimary;

    final uv = weather.currentUvIndex;
    final rainPct = weather.currentPrecipitationProbability;
    final rainMm = weather.currentPrecipitationMm;
    final visibilityMeters = weather.currentVisibilityMeters;
    final pressureHpa = weather.surfacePressureHpa;
    final dewPointC = weather.currentDewPointCelsius;
    final sunrise = weather.todaySunrise;
    final sunset = weather.todaySunset;
    final feelsDiffC =
        weather.apparentTemperatureCelsius - weather.temperatureCelsius;

    return Scaffold(
      body: AnimatedWeatherBackground(
        weatherCode: weather.weatherCode,
        isDay: weather.isDay,
        animationsEnabled: animationsEnabled,
        reducedMotion: reducedMotion,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.arrow_back_rounded, color: primaryText),
                      tooltip: 'Back',
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Details',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: primaryText),
                          ),
                          Text(
                            city.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: bgTheme.cardSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: bgTheme.cardBorder),
                      ),
                      child: Text(
                        '${useFahrenheit ? '°F' : '°C'} / km/h',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Feels-Like Hero Card
                      GlassCard(
                        borderRadius: 22,
                        surfaceColor: bgTheme.cardSurface,
                        borderColor: bgTheme.cardBorder,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.thermostat_rounded,
                                      size: 16,
                                      color: AppColors.tertiaryAmber,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'FEELS-LIKE TEMPERATURE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: mutedText,
                                            letterSpacing: 0.7,
                                          ),
                                    ),
                                  ],
                                ),
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiaryAmber
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    weather.condition.icon,
                                    color: AppColors.tertiaryAmber,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  weather.formattedFeelsLike(
                                    useFahrenheit: useFahrenheit,
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        color: primaryText,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w300,
                                      ),
                                ),
                                const SizedBox(width: 12),
                                if (feelsDiffC.abs() >= 0.8)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.tertiaryAmber
                                          .withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${AppConstants.formatTemperatureDelta(feelsDiffC, useFahrenheit: useFahrenheit)} Perceived',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppColors.tertiaryAmber,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _feelsLikeSummary(
                                actualC: weather.temperatureCelsius,
                                feelsC: weather.apparentTemperatureCelsius,
                                humidity: weather.relativeHumidity,
                                useFahrenheit: useFahrenheit,
                              ),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: mutedText),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Row: Humidity Ring + UV Index
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: GlassCard(
                                borderRadius: 20,
                                surfaceColor: bgTheme.cardSurface,
                                borderColor: bgTheme.cardBorder,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'HUMIDITY',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(color: mutedText),
                                        ),
                                        Icon(
                                          Icons.water_drop_outlined,
                                          size: 17,
                                          color: accent,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${weather.relativeHumidity}%',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    color: primaryText,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            if (dewPointC != null)
                                              Text(
                                                'Dew ${AppConstants.formatTemperature(dewPointC, useFahrenheit: useFahrenheit)}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: mutedText,
                                                    ),
                                              ),
                                          ],
                                        ),
                                        SizedBox(
                                          width: 38,
                                          height: 38,
                                          child: CircularProgressIndicator(
                                            value: (weather.relativeHumidity /
                                                    100.0)
                                                .clamp(0.0, 1.0),
                                            strokeWidth: 4.5,
                                            backgroundColor:
                                                mutedText.withValues(alpha: 0.2),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      weather.relativeHumidity >= 75
                                          ? 'High atmospheric moisture'
                                          : weather.relativeHumidity >= 45
                                              ? 'Balanced humidity'
                                              : 'Dry atmospheric air',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: mutedText),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GlassCard(
                                borderRadius: 20,
                                surfaceColor: bgTheme.cardSurface,
                                borderColor: bgTheme.cardBorder,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'UV INDEX',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(color: mutedText),
                                        ),
                                        const Icon(
                                          Icons.wb_sunny_outlined,
                                          size: 17,
                                          color: AppColors.tertiaryAmber,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          uv != null
                                              ? uv.toStringAsFixed(0)
                                              : '--',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: primaryText,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          uv != null
                                              ? AppConstants.uvCategoryLabel(uv)
                                              : 'N/A',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                color: AppColors.tertiaryAmber,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.secondary,
                                              AppColors.tertiaryAmber,
                                              AppColors.error,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      uv == null
                                          ? 'UV data unavailable'
                                          : uv >= 6
                                              ? 'Sun protection recommended'
                                              : 'Low to moderate solar UV',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: mutedText),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Wind Speed & Direction Compass Dial
                      GlassCard(
                        borderRadius: 20,
                        surfaceColor: bgTheme.cardSurface,
                        borderColor: bgTheme.cardBorder,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.air_rounded,
                                        size: 16,
                                        color: accent,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'WIND SPEED & DIRECTION',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: mutedText,
                                              letterSpacing: 0.6,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '${weather.windSpeedKmh.round()} km/h',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: primaryText,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      if (weather.windDirectionCompass != null) ...[
                                        const SizedBox(width: 10),
                                        Text(
                                          '${weather.windDirectionCompass} ${weather.windDirectionDegrees!.round()}°',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(color: accent),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _windDescription(weather.windSpeedKmh),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: mutedText),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 82,
                              height: 82,
                              child: CustomPaint(
                                painter: _CompassDialPainter(
                                  degrees: weather.windDirectionDegrees,
                                  accentColor: accent,
                                  mutedColor: mutedText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Sun Trajectory Card (Sunrise & Sunset)
                      _SunTrajectoryCard(
                        bgTheme: bgTheme,
                        sunrise: sunrise,
                        sunset: sunset,
                        locationNow: weather.locationNow,
                      ),
                      const SizedBox(height: 12),

                      // Precipitation & (API-backed) Visibility row
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: GlassCard(
                                borderRadius: 20,
                                surfaceColor: bgTheme.cardSurface,
                                borderColor: bgTheme.cardBorder,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'PRECIPITATION',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(color: mutedText),
                                        ),
                                        Icon(
                                          Icons.umbrella_outlined,
                                          size: 17,
                                          color: accent,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      rainPct != null ? '$rainPct%' : '--',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: primaryText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      rainMm != null
                                          ? '${rainMm.toStringAsFixed(1)} mm expected'
                                          : 'Hourly forecast chance',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: mutedText),
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: ((rainPct ?? 0) / 100.0)
                                            .clamp(0.0, 1.0),
                                        minHeight: 5,
                                        backgroundColor:
                                            mutedText.withValues(alpha: 0.18),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(accent),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (visibilityMeters != null) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: GlassCard(
                                  borderRadius: 20,
                                  surfaceColor: bgTheme.cardSurface,
                                  borderColor: bgTheme.cardBorder,
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'VISIBILITY',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(color: mutedText),
                                          ),
                                          Icon(
                                            Icons.visibility_outlined,
                                            size: 17,
                                            color: accent,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        AppConstants.formatVisibilityKm(
                                          visibilityMeters,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: primaryText,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        visibilityMeters >= 10000
                                            ? 'Clear horizon'
                                            : visibilityMeters >= 4000
                                                ? 'Moderate visibility'
                                                : 'Reduced visibility',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: mutedText),
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: LinearProgressIndicator(
                                          value: (visibilityMeters / 20000.0)
                                              .clamp(0.1, 1.0),
                                          minHeight: 5,
                                          backgroundColor:
                                              mutedText.withValues(alpha: 0.18),
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Barometric Pressure — ONLY shown when API provides it
                      if (pressureHpa != null) ...[
                        const SizedBox(height: 12),
                        GlassCard(
                          borderRadius: 20,
                          surfaceColor: bgTheme.cardSurface,
                          borderColor: bgTheme.cardBorder,
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.speed_rounded,
                                  color: accent,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'BAROMETRIC PRESSURE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: mutedText,
                                            letterSpacing: 0.7,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          '${pressureHpa.round()} hPa',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(color: primaryText),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                accent.withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            AppConstants.pressureCategoryLabel(
                                              pressureHpa,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(color: accent),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _windDescription(double speedKmh) {
    if (speedKmh >= 40) return 'Strong surface winds across the area';
    if (speedKmh >= 20) return 'Moderate steady surface breeze';
    if (speedKmh >= 8) return 'Light refreshing coastal breeze';
    return 'Calm wind conditions';
  }

  static String _feelsLikeSummary({
    required double actualC,
    required double feelsC,
    required int humidity,
    required bool useFahrenheit,
  }) {
    final actualStr = AppConstants.formatTemperature(
      actualC,
      useFahrenheit: useFahrenheit,
    );
    final diff = feelsC - actualC;
    if (diff >= 1.5) {
      return 'Humidity ($humidity%) reduces cooling, making the $actualStr air feel warmer.';
    }
    if (diff <= -1.5) {
      return 'Surface wind cools exposed skin below the $actualStr air temperature.';
    }
    return 'Matches the $actualStr ambient temperature closely.';
  }
}

class _CompassDialPainter extends CustomPainter {
  final double? degrees;
  final Color accentColor;
  final Color mutedColor;

  const _CompassDialPainter({
    required this.degrees,
    required this.accentColor,
    required this.mutedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = mutedColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    const cardinals = [('N', 0.0), ('E', 90.0), ('S', 180.0), ('W', 270.0)];
    for (final (label, deg) in cardinals) {
      final rad = (deg - 90) * math.pi / 180.0;
      final pos = Offset(
        center.dx + math.cos(rad) * (radius - 10),
        center.dy + math.sin(rad) * (radius - 10),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: label == 'N' ? accentColor : mutedColor,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    if (degrees != null) {
      final rad = (degrees! - 90) * math.pi / 180.0;
      final tip = Offset(
        center.dx + math.cos(rad) * (radius * 0.52),
        center.dy + math.sin(rad) * (radius * 0.52),
      );
      final tail = Offset(
        center.dx - math.cos(rad) * (radius * 0.38),
        center.dy - math.sin(rad) * (radius * 0.38),
      );
      canvas.drawLine(
        tail,
        tip,
        Paint()
          ..color = accentColor
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(tip, 3.8, Paint()..color = accentColor);
    }
    canvas.drawCircle(center, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) {
    return oldDelegate.degrees != degrees ||
        oldDelegate.accentColor != accentColor;
  }
}

class _SunTrajectoryCard extends StatelessWidget {
  final WeatherBackgroundTheme bgTheme;
  final DateTime? sunrise;
  final DateTime? sunset;
  final DateTime locationNow;

  const _SunTrajectoryCard({
    required this.bgTheme,
    required this.sunrise,
    required this.sunset,
    required this.locationNow,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    final sunriseStr =
        sunrise != null ? WeatherHeader.formatTimeLabel(sunrise!) : '--:--';
    final sunsetStr =
        sunset != null ? WeatherHeader.formatTimeLabel(sunset!) : '--:--';

    double progress = 0.0;
    String daylightBadge = 'Solar schedule';
    if (sunrise != null && sunset != null && sunset!.isAfter(sunrise!)) {
      final span = sunset!.difference(sunrise!);
      final totalMinutes = span.inMinutes;
      final elapsedMinutes = locationNow.difference(sunrise!).inMinutes;
      if (totalMinutes > 0) {
        progress = (elapsedMinutes / totalMinutes).clamp(0.0, 1.0);
      }
      daylightBadge =
          '${span.inHours}h ${span.inMinutes.remainder(60)}m daylight';
    }

    return GlassCard(
      borderRadius: 20,
      surfaceColor: bgTheme.cardSurface,
      borderColor: bgTheme.cardBorder,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.wb_twilight_rounded,
                size: 17,
                color: AppColors.tertiaryAmber,
              ),
              const SizedBox(width: 6),
              Text(
                'SUNRISE & SUNSET',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: mutedText,
                      letterSpacing: 0.7,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.tertiaryAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  daylightBadge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.tertiaryAmber,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 76,
            child: CustomPaint(
              painter: _SunArcPainter(
                progress: progress,
                trackColor: mutedText.withValues(alpha: 0.25),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SUNRISE',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: mutedText),
                  ),
                  Text(
                    sunriseStr,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: primaryText),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'SUNSET',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: mutedText),
                  ),
                  Text(
                    sunsetStr,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: primaryText),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  final double progress;
  final Color trackColor;

  const _SunArcPainter({required this.progress, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(16, size.height - 10);
    final end = Offset(size.width - 16, size.height - 10);
    final control = Offset(size.width / 2, -size.height * 0.45);

    canvas.drawLine(
      Offset(8, size.height - 10),
      Offset(size.width - 8, size.height - 10),
      Paint()
        ..color = trackColor
        ..strokeWidth = 1,
    );

    final fullPath = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(
      fullPath,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    if (progress > 0) {
      final t = progress.clamp(0.0, 1.0);
      final sunPos = _evalQuadBezier(start, control, end, t);

      final activePath = Path()..moveTo(start.dx, start.dy);
      const steps = 24;
      for (var i = 1; i <= steps; i++) {
        final st = (i / steps) * t;
        final p = _evalQuadBezier(start, control, end, st);
        activePath.lineTo(p.dx, p.dy);
      }

      canvas.drawPath(
        activePath,
        Paint()
          ..shader = const LinearGradient(
            colors: [AppColors.secondary, AppColors.tertiaryAmber],
          ).createShader(Rect.fromPoints(start, end))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );

      canvas.drawCircle(
        sunPos,
        10,
        Paint()..color = AppColors.tertiaryAmber.withValues(alpha: 0.25),
      );
      canvas.drawCircle(sunPos, 6, Paint()..color = AppColors.tertiaryAmber);
      canvas.drawCircle(sunPos, 2.5, Paint()..color = Colors.white);
    }
  }

  Offset _evalQuadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final mt = 1 - t;
    return Offset(
      mt * mt * p0.dx + 2 * mt * t * p1.dx + t * t * p2.dx,
      mt * mt * p0.dy + 2 * mt * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor;
  }
}
