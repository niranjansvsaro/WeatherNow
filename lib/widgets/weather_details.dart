import 'package:flutter/material.dart';

import '../animations/weather_animation_type.dart';
import '../models/air_quality_model.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_background_helper.dart';
import '../utils/weather_code_helper.dart';
import 'glass/glass_container.dart';
import 'weather_header.dart';

/// Displays the Liquid Glass Home Dashboard cards below the open atmospheric hero:
/// 1. Sunrise & Sunset combined frosted bar
/// 2. 4-column compact frosted metric tiles (Humidity, Wind, UV Index, Visibility/Rain)
/// 3. Hourly Forecast horizontal frosted card
/// 4. 7 Day Forecast horizontal frosted card
/// 5. Today's Summary & Quick Links (Weather Details, Air Quality, Weather Insights)
class WeatherDetailsGrid extends StatefulWidget {
  final CityModel city;
  final WeatherModel weather;
  final AirQualityModel? airQuality;
  final AqiScale aqiScale;
  final String todaySummary;
  final bool useFahrenheit;
  final WeatherAnimationType? animationOverride;
  final VoidCallback? onOpenDetails;
  final VoidCallback? onOpenAirQuality;
  final VoidCallback? onOpenInsights;
  final VoidCallback? onOpenHourlyForecast;
  final VoidCallback? onOpenWeeklyForecast;

  const WeatherDetailsGrid({
    super.key,
    required this.city,
    required this.weather,
    this.airQuality,
    this.aqiScale = AqiScale.usAqi,
    required this.todaySummary,
    required this.useFahrenheit,
    this.animationOverride,
    this.onOpenDetails,
    this.onOpenAirQuality,
    this.onOpenInsights,
    this.onOpenHourlyForecast,
    this.onOpenWeeklyForecast,
  });

  @override
  State<WeatherDetailsGrid> createState() => _WeatherDetailsGridState();
}

class _WeatherDetailsGridState extends State<WeatherDetailsGrid> {
  int _selectedHourIndex = 0;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: widget.weather.weatherCode,
      isDay: widget.weather.isDay,
      brightness: brightness,
      windSpeedKmh: widget.weather.windSpeedKmh,
      overrideType: widget.animationOverride,
    );

    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    const accent = AppColors.darkPrimary;

    final windKmh = widget.weather.windSpeedKmh.round();
    final uv = widget.weather.currentUvIndex;
    final uvVal = uv != null ? uv.toStringAsFixed(0) : '--';
    final visibilityMeters = widget.weather.currentVisibilityMeters;
    final rainPct = widget.weather.currentPrecipitationProbability;

    final sunrise = widget.weather.todaySunrise;
    final sunset = widget.weather.todaySunset;
    final hours = widget.weather.next24Hours;
    final days = widget.weather.dailyForecast;

    final aqiVal = widget.airQuality?.valueForScale(widget.aqiScale);
    final aqiCat = widget.airQuality?.categoryForScale(widget.aqiScale);
    final aqiSubtitle = aqiVal != null && aqiCat != null
        ? 'AQI $aqiVal • ${aqiCat.label}'
        : 'Tap to view live air quality';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Combined Sunrise & Sunset Liquid Glass Bar
        GlassCard(
          onTap: widget.onOpenDetails,
          borderRadius: 18,
          blurSigma: 14,
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wb_twilight_rounded,
                      color: AppColors.tertiaryAmber,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            sunrise != null
                                ? WeatherHeader.formatTimeLabel(sunrise)
                                : '--:--',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          Text(
                            'Sunrise',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: bgTheme.cardBorder,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wb_sunny_outlined,
                      color: AppColors.tertiaryAmber,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            sunset != null
                                ? WeatherHeader.formatTimeLabel(sunset)
                                : '--:--',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                          Text(
                            'Sunset',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: mutedText),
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
        const SizedBox(height: 10),

        // 2. 4-Column Compact Glass Metric Row (Humidity, Wind, UV Index, Visibility/Rain)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CompactGlassMetricTile(
                  icon: Icons.water_drop_rounded,
                  iconColor: accent,
                  value: '${widget.weather.relativeHumidity}%',
                  label: 'Humidity',
                  surfaceColor: bgTheme.cardSurface,
                  borderColor: bgTheme.cardBorder,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenDetails,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactGlassMetricTile(
                  icon: Icons.air_rounded,
                  iconColor: accent,
                  value: '$windKmh km/h',
                  label: 'Wind',
                  surfaceColor: bgTheme.cardSurface,
                  borderColor: bgTheme.cardBorder,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenDetails,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactGlassMetricTile(
                  icon: Icons.wb_sunny_outlined,
                  iconColor: AppColors.tertiaryAmber,
                  value: uvVal,
                  label: 'UV Index',
                  surfaceColor: bgTheme.cardSurface,
                  borderColor: bgTheme.cardBorder,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenInsights,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CompactGlassMetricTile(
                  icon: visibilityMeters != null
                      ? Icons.visibility_outlined
                      : Icons.umbrella_outlined,
                  iconColor: accent,
                  value: visibilityMeters != null
                      ? AppConstants.formatVisibilityKm(visibilityMeters)
                      : (rainPct != null ? '$rainPct%' : '--'),
                  label: visibilityMeters != null ? 'Visibility' : 'Rain',
                  surfaceColor: bgTheme.cardSurface,
                  borderColor: bgTheme.cardBorder,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: visibilityMeters != null
                      ? widget.onOpenDetails
                      : widget.onOpenHourlyForecast,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 3. Hourly Forecast Horizontal Liquid Glass Card
        if (hours.isNotEmpty) ...[
          GlassCard(
            borderRadius: 20,
            blurSigma: 14,
            surfaceColor: bgTheme.cardSurface,
            borderColor: bgTheme.cardBorder,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hourly Forecast',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (widget.onOpenHourlyForecast != null)
                      GestureDetector(
                        onTap: widget.onOpenHourlyForecast,
                        child: Text(
                          'See All ›',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: mutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: hours.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final h = hours[index];
                      final selected = index == _selectedHourIndex;
                      final icon = WeatherCodeHelper.iconFor(
                        h.weatherCode,
                        isDay: h.isDay,
                      );
                      final iconColor = h.weatherCode <= 1 && h.isDay
                          ? AppColors.tertiaryAmber
                          : accent;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedHourIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 60,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.35)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                index == 0
                                    ? 'Now'
                                    : WeatherHeader.formatHourLabel(h.time),
                                maxLines: 1,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: selected ? primaryText : mutedText,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                              ),
                              Icon(icon, size: 22, color: iconColor),
                              Text(
                                h.formattedTemperature(
                                  useFahrenheit: widget.useFahrenheit,
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // 4. 7 Day Forecast Horizontal Liquid Glass Card
        if (days.isNotEmpty) ...[
          GlassCard(
            borderRadius: 20,
            blurSigma: 14,
            surfaceColor: bgTheme.cardSurface,
            borderColor: bgTheme.cardBorder,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '7-DAY FORECAST',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (widget.onOpenWeeklyForecast != null)
                      GestureDetector(
                        onTap: widget.onOpenWeeklyForecast,
                        child: Text(
                          'See All ›',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: mutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final d = days[index];
                      return _HomeDailyGlassChip(
                        item: d,
                        isToday: index == 0,
                        useFahrenheit: widget.useFahrenheit,
                        primaryText: primaryText,
                        mutedText: mutedText,
                        accent: accent,
                        onTap: widget.onOpenWeeklyForecast,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        // 5. Today's Summary & Quick Links (Weather Details, Air Quality, Weather Insights)
        GlassCard(
          borderRadius: 20,
          blurSigma: 14,
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TODAY'S SUMMARY",
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: mutedText,
                          letterSpacing: 0.7,
                        ),
                  ),
                  Flexible(
                    child: Text(
                      widget.city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.todaySummary,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: mutedText,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 14),
              if (widget.onOpenDetails != null)
                _QuickLinkRow(
                  icon: Icons.analytics_outlined,
                  iconColor: accent,
                  title: 'Weather Details',
                  subtitle: 'Pressure, dew point, wind compass & visibility',
                  subtitleColor: mutedText,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenDetails!,
                ),
              if (widget.onOpenAirQuality != null) ...[
                const SizedBox(height: 8),
                _QuickLinkRow(
                  icon: Icons.eco_outlined,
                  iconColor: aqiCat?.color ?? accent,
                  title: 'Air Quality',
                  subtitle: aqiSubtitle,
                  subtitleColor:
                      aqiVal != null ? (aqiCat?.color ?? accent) : mutedText,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenAirQuality!,
                ),
              ],
              if (widget.onOpenInsights != null) ...[
                const SizedBox(height: 8),
                _QuickLinkRow(
                  icon: Icons.tips_and_updates_outlined,
                  iconColor: AppColors.tertiaryAmber,
                  title: 'Weather Insights',
                  subtitle: 'Rain timing, UV guidance & outdoor windows',
                  subtitleColor: mutedText,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: widget.onOpenInsights!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactGlassMetricTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryText;
  final Color mutedText;
  final VoidCallback? onTap;

  const _CompactGlassMetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryText,
    required this.mutedText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      borderRadius: 16,
      blurSigma: 12,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 19),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: mutedText,
                    fontSize: 10.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeDailyGlassChip extends StatelessWidget {
  final DailyForecastItem item;
  final bool isToday;
  final bool useFahrenheit;
  final Color primaryText;
  final Color mutedText;
  final Color accent;
  final VoidCallback? onTap;

  const _HomeDailyGlassChip({
    required this.item,
    required this.isToday,
    required this.useFahrenheit,
    required this.primaryText,
    required this.mutedText,
    required this.accent,
    this.onTap,
  });

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final dayLabel = isToday ? 'Today' : _weekdays[item.date.weekday - 1];
    final icon = WeatherCodeHelper.iconFor(item.weatherCode, isDay: true);
    final iconColor =
        item.weatherCode <= 1 ? AppColors.tertiaryAmber : accent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 112,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    dayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: primaryText,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.formattedMax(useFahrenheit: useFahrenheit),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.formattedMin(useFahrenheit: useFahrenheit),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: mutedText,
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

class _QuickLinkRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final Color primaryText;
  final Color mutedText;
  final VoidCallback onTap;

  const _QuickLinkRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.primaryText,
    required this.mutedText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final rowBg = Colors.white.withValues(alpha: 0.09);

    return Material(
      color: rowBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: subtitleColor,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: mutedText, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
