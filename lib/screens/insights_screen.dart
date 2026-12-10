import 'package:flutter/material.dart';

import '../models/air_quality_model.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../services/weather_insights_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_background_helper.dart';
import '../utils/weather_code_helper.dart';
import '../widgets/animated_weather_background.dart';
import '../widgets/glass/glass_button.dart';
import '../widgets/glass/glass_container.dart';

/// Screen 6 – Rule-Based Weather Insights matching Stitch L3
/// (`cdbc40577290449bb95ff7a82891982f`).
///
/// Generates transparent, threshold-driven guidance strictly from live Open-Meteo
/// Forecast & Air Quality data. Does not claim emergency warnings or medical
/// diagnoses.
class InsightsScreen extends StatelessWidget {
  final CityModel city;
  final WeatherModel weather;
  final AirQualityModel? airQuality;
  final AqiScale aqiScale;
  final bool useFahrenheit;
  final bool animationsEnabled;
  final bool reducedMotion;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenAirQuality;

  const InsightsScreen({
    super.key,
    required this.city,
    required this.weather,
    this.airQuality,
    this.aqiScale = AqiScale.usAqi,
    required this.useFahrenheit,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    this.onOpenNotifications,
    this.onOpenAirQuality,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: weather.weatherCode,
      isDay: weather.isDay,
      brightness: brightness,
    );
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    final bundle = const WeatherInsightsService().generate(
      city: city,
      weather: weather,
      airQuality: airQuality,
      aqiScale: aqiScale,
      useFahrenheit: useFahrenheit,
    );

    final tempStr = AppConstants.formatTemperature(
      weather.temperatureCelsius,
      useFahrenheit: useFahrenheit,
      includeUnit: false,
    );
    final icon = WeatherCodeHelper.iconFor(
      weather.weatherCode,
      isDay: weather.isDay,
    );
    final uvPos = bundle.peakUvIndex != null
        ? (bundle.peakUvIndex! / 11.0).clamp(0.0, 1.0)
        : 0.0;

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
                      child: Text(
                        'Insights',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: primaryText),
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
                      // Today's Weather Summary Hero Card
                      GlassCard(
                        borderRadius: 24,
                        surfaceColor: bgTheme.cardSurface,
                        borderColor: bgTheme.cardBorder,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 13,
                                        color: accent,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        city.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(color: accent),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Open-Meteo Data',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: mutedText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "TODAY'S WEATHER SUMMARY",
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: accent,
                                    letterSpacing: 0.7,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  tempStr,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        color: primaryText,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w300,
                                      ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    weather.condition.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(color: primaryText),
                                  ),
                                ),
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.tertiaryAmber
                                        .withValues(alpha: 0.16),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: AppColors.tertiaryAmber,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              bundle.todaySummary,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: mutedText, height: 1.45),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniChip(
                                    label: 'FEELS LIKE',
                                    value: weather.formattedFeelsLike(
                                      useFahrenheit: useFahrenheit,
                                    ),
                                    primaryText: primaryText,
                                    mutedText: mutedText,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniChip(
                                    label: 'WIND',
                                    value:
                                        '${weather.windSpeedKmh.round()} km/h',
                                    primaryText: primaryText,
                                    mutedText: mutedText,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniChip(
                                    label: 'HUMIDITY',
                                    value: '${weather.relativeHumidity}%',
                                    primaryText: primaryText,
                                    mutedText: mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Rain Possibility & Temp Changes 2-Column Row
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: GlassCard(
                                borderRadius: 20,
                                surfaceColor: bgTheme.cardSurface,
                                borderColor: bgTheme.cardBorder,
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'RAIN POSSIBILITY',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(color: mutedText),
                                          ),
                                        ),
                                        Icon(
                                          Icons.water_drop_outlined,
                                          size: 16,
                                          color: accent,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 44,
                                          height: 44,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              CircularProgressIndicator(
                                                value: ((bundle.peakRainProbability ??
                                                            0) /
                                                        100.0)
                                                    .clamp(0.0, 1.0),
                                                strokeWidth: 4,
                                                backgroundColor: mutedText
                                                    .withValues(alpha: 0.2),
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(accent),
                                              ),
                                              Text(
                                                bundle.peakRainProbability !=
                                                        null
                                                    ? '${bundle.peakRainProbability}%'
                                                    : '--',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: primaryText,
                                                      fontSize: 10,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            bundle.rainHeadline,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(color: primaryText),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      bundle.rainDetail,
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
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'TEMP CHANGES',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(color: mutedText),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.trending_up_rounded,
                                          size: 17,
                                          color: AppColors.tertiaryAmber,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      bundle.tempSwingHeadline,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: AppColors.tertiaryAmber,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      bundle.tempSwingDetail,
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

                      // UV Exposure Guidance Card
                      GlassCard(
                        borderRadius: 20,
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
                                      Icons.wb_sunny_outlined,
                                      size: 16,
                                      color: AppColors.tertiaryAmber,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'UV EXPOSURE GUIDANCE',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppColors.tertiaryAmber,
                                            letterSpacing: 0.6,
                                          ),
                                    ),
                                  ],
                                ),
                                if (bundle.peakUvIndex != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.tertiaryAmber
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'UV ${bundle.peakUvIndex!.toStringAsFixed(0)} • ${AppConstants.uvCategoryLabel(bundle.peakUvIndex!)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppColors.tertiaryAmber,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: bundle.peakUvIndex != null ? uvPos : 0.0,
                                minHeight: 7,
                                backgroundColor:
                                    mutedText.withValues(alpha: 0.2),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.tertiaryAmber,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              bundle.uvHeadline,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bundle.uvDetail,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: mutedText),
                            ),
                            if (onOpenNotifications != null) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: GlassButton(
                                  label: 'Configure Weather Reminders',
                                  icon: Icons.notifications_active_outlined,
                                  isPrimary: false,
                                  onPressed: onOpenNotifications,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Outdoor Activity Suggestions
                      GlassCard(
                        borderRadius: 20,
                        surfaceColor: bgTheme.cardSurface,
                        borderColor: bgTheme.cardBorder,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'OUTDOOR ACTIVITY WINDOWS',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: accent,
                                        letterSpacing: 0.6,
                                      ),
                                ),
                                Text(
                                  '${bundle.activityWindows.length} Suggested',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(color: mutedText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (var i = 0;
                                i < bundle.activityWindows.length;
                                i++) ...[
                              _ActivityWindowRow(
                                window: bundle.activityWindows[i],
                                accent: accent,
                                primaryText: primaryText,
                                mutedText: mutedText,
                              ),
                              if (i < bundle.activityWindows.length - 1)
                                const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Air Quality Summary
                      GlassCard(
                        onTap: onOpenAirQuality,
                        borderRadius: 20,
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
                                    Icon(
                                      Icons.air_rounded,
                                      size: 16,
                                      color: accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'AIR QUALITY SUMMARY',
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    bundle.aqiCategory,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: accent),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              bundle.airQualityTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: primaryText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bundle.airQualityDetail,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: mutedText),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Insights are generated from Open-Meteo forecast thresholds for everyday planning and are not official emergency warnings or medical advice.',
                        textAlign: TextAlign.center,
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
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final String value;
  final Color primaryText;
  final Color mutedText;

  const _MiniChip({
    required this.label,
    required this.value,
    required this.primaryText,
    required this.mutedText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceHigh.withValues(alpha: 0.58)
            : Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: mutedText,
                  fontSize: 9.5,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ActivityWindowRow extends StatelessWidget {
  final OutdoorActivityWindow window;
  final Color accent;
  final Color primaryText;
  final Color mutedText;

  const _ActivityWindowRow({
    required this.window,
    required this.accent,
    required this.primaryText,
    required this.mutedText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceHigh.withValues(alpha: 0.54)
            : Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (window.isFavorable ? accent : AppColors.tertiaryAmber)
                  .withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              window.isFavorable
                  ? Icons.directions_walk_rounded
                  : Icons.umbrella_rounded,
              color: window.isFavorable ? accent : AppColors.tertiaryAmber,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        window.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        window.timeRangeLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontSize: 10.5,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  window.subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
