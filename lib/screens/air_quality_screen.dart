import 'package:flutter/material.dart';

import '../models/air_quality_model.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/weather_background_helper.dart';
import '../widgets/animated_weather_background.dart';
import '../widgets/charts/air_quality_indicator.dart';
import '../widgets/glass/glass_button.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/weather_header.dart';

/// Screen 3 – Air Quality Dashboard matching Stitch L3
/// (`ee1c0508a2334426a336a84e74df0180`).
///
/// Clearly separates and labels US AQI vs European AQI, displays live PM2.5,
/// PM10, CO, NO2, and O3 readings with exact Open-Meteo units, and shows an
/// unavailable state when air quality telemetry cannot be retrieved.
class AirQualityScreen extends StatelessWidget {
  final CityModel city;
  final WeatherModel? weather;
  final AirQualityModel? airQuality;
  final bool isLoading;
  final String? errorMessage;
  final AqiScale selectedScale;
  final ValueChanged<AqiScale> onScaleChanged;
  final VoidCallback onRetry;
  final bool animationsEnabled;
  final bool reducedMotion;

  const AirQualityScreen({
    super.key,
    required this.city,
    this.weather,
    required this.airQuality,
    required this.isLoading,
    required this.errorMessage,
    required this.selectedScale,
    required this.onScaleChanged,
    required this.onRetry,
    this.animationsEnabled = true,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final weatherCode = weather?.weatherCode ?? 2;
    final isDay = weather?.isDay ?? true;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: weatherCode,
      isDay: isDay,
      brightness: brightness,
    );
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    return Scaffold(
      body: AnimatedWeatherBackground(
        weatherCode: weatherCode,
        isDay: isDay,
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
                            'Air Quality',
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
                    GlassIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Refresh air quality',
                      isLoading: isLoading,
                      onPressed: onRetry,
                      size: 38,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildBody(
                  context: context,
                  bgTheme: bgTheme,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  accent: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required WeatherBackgroundTheme bgTheme,
    required Color primaryText,
    required Color mutedText,
    required Color accent,
  }) {
    if (isLoading && airQuality == null) {
      return Center(
        child: GlassCard(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: accent),
              const SizedBox(height: 16),
              Text(
                'Loading live air quality...',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: primaryText),
              ),
            ],
          ),
        ),
      );
    }

    if (airQuality == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            borderRadius: 24,
            surfaceColor: bgTheme.cardSurface,
            borderColor: bgTheme.cardBorder,
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.16),
                  ),
                  child: Icon(Icons.air_rounded, size: 38, color: accent),
                ),
                const SizedBox(height: 18),
                Text(
                  'Air quality unavailable',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(color: primaryText),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage ??
                      'Open-Meteo air quality readings could not be retrieved for this location.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: mutedText),
                ),
                const SizedBox(height: 20),
                GlassButton(
                  label: 'Try Again',
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final aq = airQuality!;
    final aqiVal = aq.valueForScale(selectedScale);
    final category = aq.categoryForScale(selectedScale);

    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Scale selector pill (US AQI vs European AQI — never mixed)
            GlassContainer(
              borderRadius: 999,
              surfaceColor: bgTheme.cardSurface,
              borderColor: bgTheme.cardBorder,
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: _ScaleChip(
                      label: 'US AQI',
                      selected: selectedScale == AqiScale.usAqi,
                      accent: accent,
                      mutedText: mutedText,
                      onTap: () => onScaleChanged(AqiScale.usAqi),
                    ),
                  ),
                  Expanded(
                    child: _ScaleChip(
                      label: 'European AQI',
                      selected: selectedScale == AqiScale.europeanAqi,
                      accent: accent,
                      mutedText: mutedText,
                      onTap: () => onScaleChanged(AqiScale.europeanAqi),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Hero AQI Card
            GlassCard(
              borderRadius: 24,
              surfaceColor: bgTheme.cardSurface,
              borderColor: bgTheme.cardBorder,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AIR QUALITY INDEX',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: mutedText,
                              letterSpacing: 0.8,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: category.color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: category.color.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.eco_outlined,
                              size: 14,
                              color: category.color,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              category.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: category.color,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        aqiVal != null ? '$aqiVal' : '--',
                        style:
                            Theme.of(context).textTheme.displayLarge?.copyWith(
                                  color: primaryText,
                                  fontSize: 56,
                                  fontWeight: FontWeight.w300,
                                ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        selectedScale.displayLabel.toUpperCase(),
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: mutedText,
                                  letterSpacing: 0.8,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.summary,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: mutedText,
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 16),
                  AirQualityIndicatorBar(
                    airQuality: aq,
                    scale: selectedScale,
                    mutedTextColor: mutedText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pollutant Breakdown header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pollutant Breakdown',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: primaryText, fontSize: 17),
                ),
                Text(
                  'Updated ${WeatherHeader.formatTimeLabel(aq.fetchedAt)}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: _PollutantCard(
                    title: 'PM2.5',
                    value: aq.pm25?.toStringAsFixed(1),
                    unit: aq.pm25Unit,
                    icon: Icons.blur_circular_rounded,
                    fraction: ((aq.pm25 ?? 0) / 75.0).clamp(0.0, 1.0),
                    barColor: accent,
                    bgTheme: bgTheme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PollutantCard(
                    title: 'PM10',
                    value: aq.pm10?.toStringAsFixed(1),
                    unit: aq.pm10Unit,
                    icon: Icons.grain_rounded,
                    fraction: ((aq.pm10 ?? 0) / 150.0).clamp(0.0, 1.0),
                    barColor: accent,
                    bgTheme: bgTheme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PollutantCard(
                    title: 'CO',
                    value: aq.carbonMonoxide?.toStringAsFixed(0),
                    unit: aq.coUnit,
                    icon: Icons.air_rounded,
                    fraction:
                        ((aq.carbonMonoxide ?? 0) / 1000.0).clamp(0.0, 1.0),
                    barColor: AppColors.darkSecondaryPeriwinkle,
                    bgTheme: bgTheme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PollutantCard(
                    title: 'NO2',
                    value: aq.nitrogenDioxide?.toStringAsFixed(1),
                    unit: aq.no2Unit,
                    icon: Icons.cloud_queue_rounded,
                    fraction:
                        ((aq.nitrogenDioxide ?? 0) / 100.0).clamp(0.0, 1.0),
                    barColor: AppColors.darkSecondaryPeriwinkle,
                    bgTheme: bgTheme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Ozone (O3) full width glass panel
            GlassCard(
              borderRadius: 20,
              surfaceColor: bgTheme.cardSurface,
              borderColor: bgTheme.cardBorder,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryAmber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.wb_sunny_outlined,
                      color: AppColors.tertiaryAmber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OZONE (O₃)',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: mutedText,
                                    letterSpacing: 0.7,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          aq.ozone == null
                              ? 'Reading unavailable'
                              : aq.ozone! > 120
                                  ? 'Elevated ground-level ozone'
                                  : 'Normal ground-level ozone',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: mutedText,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        aq.ozone != null ? aq.ozone!.toStringAsFixed(0) : '--',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: primaryText),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        aq.o3Unit,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: mutedText),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Health Guidance Card
            GlassCard(
              borderRadius: 22,
              surfaceColor: bgTheme.cardSurface,
              borderColor: bgTheme.cardBorder,
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: category.color.withValues(alpha: 0.16),
                    ),
                    child: Icon(
                      Icons.directions_run_rounded,
                      color: category.color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Health Guidance',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: primaryText, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          category.guidance,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: mutedText,
                                    height: 1.45,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScaleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color mutedText;
  final VoidCallback onTap;

  const _ScaleChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.mutedText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected
                    ? (isDark ? const Color(0xFF002438) : Colors.white)
                    : mutedText,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _PollutantCard extends StatelessWidget {
  final String title;
  final String? value;
  final String unit;
  final IconData icon;
  final double fraction;
  final Color barColor;
  final WeatherBackgroundTheme bgTheme;

  const _PollutantCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.fraction,
    required this.barColor,
    required this.bgTheme,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;

    return GlassCard(
      borderRadius: 20,
      surfaceColor: bgTheme.cardSurface,
      borderColor: bgTheme.cardBorder,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: mutedText,
                      letterSpacing: 0.7,
                    ),
              ),
              Icon(icon, size: 17, color: barColor),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value ?? '--',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: value != null ? fraction.clamp(0.06, 1.0) : 0.0,
              minHeight: 5,
              backgroundColor: mutedText.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}
