import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_background_helper.dart';
import '../utils/weather_code_helper.dart';
import '../widgets/charts/precipitation_chart.dart';
import '../widgets/charts/temperature_chart.dart';
import '../widgets/error_widget.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/glass/glass_widgets.dart';
import '../widgets/loading_widget.dart';
import '../widgets/weather_header.dart';
import 'home_screen.dart';

/// Forecast sections available in [ForecastScreen].
enum ForecastSection { hourly, weekly }

/// Screen 2 – Level 3 Detailed Forecast matching Stitch L3
/// (`75bb4fc6dec746c792679b3027aa3ec0`).
class ForecastScreen extends StatefulWidget {
  final HomeWeatherStatus status;
  final CityModel? city;
  final WeatherModel? weather;
  final bool useFahrenheit;
  final bool reducedMotion;
  final String? errorMessage;
  final ForecastSection selectedSection;
  final ValueChanged<ForecastSection> onSectionChanged;
  final VoidCallback onRefresh;
  final VoidCallback onGoToSearch;

  const ForecastScreen({
    super.key,
    required this.status,
    required this.city,
    required this.weather,
    required this.useFahrenheit,
    this.reducedMotion = false,
    required this.errorMessage,
    required this.selectedSection,
    required this.onSectionChanged,
    required this.onRefresh,
    required this.onGoToSearch,
  });

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  int _selectedHourIndex = 0;
  int _expandedDayIndex = 0;

  @override
  void didUpdateWidget(covariant ForecastScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weather != widget.weather) {
      _selectedHourIndex = 0;
      _expandedDayIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.status == HomeWeatherStatus.loading) {
      return const LoadingWeatherWidget(message: 'Loading forecast...');
    }

    if (widget.status != HomeWeatherStatus.loaded ||
        widget.weather == null ||
        widget.city == null) {
      return WeatherErrorView(
        title: 'Forecast unavailable',
        message: widget.errorMessage ??
            'Select a city or enable location access to view hourly and 7-day forecasts.',
        onRetry: widget.onRefresh,
        onSearchCity: widget.onGoToSearch,
      );
    }

    final weather = widget.weather!;
    final city = widget.city!;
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

    return RefreshIndicator(
      onRefresh: () async => widget.onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DETAILED FORECAST',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accent,
                              letterSpacing: 0.9,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: primaryText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GlassContainer(
                  borderRadius: 999,
                  blurSigma: 14,
                  surfaceColor: bgTheme.cardSurface,
                  borderColor: bgTheme.cardBorder,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SectionPill(
                        label: 'Hourly',
                        selected:
                            widget.selectedSection == ForecastSection.hourly,
                        primaryText: primaryText,
                        mutedText: mutedText,
                        onTap: () =>
                            widget.onSectionChanged(ForecastSection.hourly),
                      ),
                      _SectionPill(
                        label: '7-Day',
                        selected:
                            widget.selectedSection == ForecastSection.weekly,
                        primaryText: primaryText,
                        mutedText: mutedText,
                        onTap: () =>
                            widget.onSectionChanged(ForecastSection.weekly),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.selectedSection == ForecastSection.hourly)
              _HourlyForecastSection(
                weather: weather,
                useFahrenheit: widget.useFahrenheit,
                reducedMotion: widget.reducedMotion,
                selectedIndex: _selectedHourIndex,
                onSelectHour: (idx) {
                  setState(() {
                    _selectedHourIndex = idx;
                  });
                },
                bgTheme: bgTheme,
              )
            else
              _WeeklyForecastSection(
                weather: weather,
                useFahrenheit: widget.useFahrenheit,
                reducedMotion: widget.reducedMotion,
                expandedIndex: _expandedDayIndex,
                onToggleDay: (idx) {
                  setState(() {
                    _expandedDayIndex = _expandedDayIndex == idx ? -1 : idx;
                  });
                },
                bgTheme: bgTheme,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color primaryText;
  final Color mutedText;
  final VoidCallback onTap;

  const _SectionPill({
    required this.label,
    required this.selected,
    required this.primaryText,
    required this.mutedText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg =
        isDark ? AppColors.darkPrimaryContainer : AppColors.primary;
    final activeFg = isDark ? const Color(0xFF002438) : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? activeFg : mutedText,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _HourlyForecastSection extends StatelessWidget {
  final WeatherModel weather;
  final bool useFahrenheit;
  final bool reducedMotion;
  final int selectedIndex;
  final ValueChanged<int> onSelectHour;
  final WeatherBackgroundTheme bgTheme;

  const _HourlyForecastSection({
    required this.weather,
    required this.useFahrenheit,
    required this.reducedMotion,
    required this.selectedIndex,
    required this.onSelectHour,
    required this.bgTheme,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    const accent = AppColors.darkPrimary;
    final hours = weather.next24Hours;

    if (hours.isEmpty) {
      return GlassCard(
        borderRadius: 20,
        surfaceColor: bgTheme.cardSurface,
        borderColor: bgTheme.cardBorder,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.hourglass_empty_rounded, size: 36, color: accent),
            const SizedBox(height: 10),
            Text(
              'Hourly forecast unavailable',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: primaryText),
            ),
            const SizedBox(height: 6),
            Text(
              'Open-Meteo did not return hourly entries for this location.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: mutedText),
            ),
          ],
        ),
      );
    }

    final safeIdx = selectedIndex.clamp(0, hours.length - 1);
    final selected = hours[safeIdx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Next 24 Hours',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: primaryText, fontSize: 17),
            ),
            Text(
              'Tap hour to inspect',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: mutedText),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 146,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hours.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = hours[index];
              final isSelected = index == safeIdx;
              final icon = WeatherCodeHelper.iconFor(
                item.weatherCode,
                isDay: item.isDay,
              );
              final iconColor = item.weatherCode <= 1 && item.isDay
                  ? AppColors.tertiaryAmber
                  : accent;

              return GestureDetector(
                onTap: () => onSelectHour(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 80,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accent.withValues(alpha: 0.24)
                        : bgTheme.cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? accent.withValues(alpha: 0.65)
                          : bgTheme.cardBorder,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        index == 0
                            ? 'Now'
                            : WeatherHeader.formatHourLabel(item.time),
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isSelected ? accent : mutedText,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                      ),
                      Icon(icon, size: 26, color: iconColor),
                      Text(
                        item.formattedTemperature(useFahrenheit: useFahrenheit),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: primaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            size: 12,
                            color: item.precipitationProbability >= 35
                                ? accent
                                : mutedText,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${item.precipitationProbability}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: item.precipitationProbability >= 35
                                      ? accent
                                      : mutedText,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Selected hour inspector pill
        GlassCard(
          borderRadius: 18,
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  WeatherCodeHelper.iconFor(
                    selected.weatherCode,
                    isDay: selected.isDay,
                  ),
                  color: accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      safeIdx == 0
                          ? 'Now • ${selected.condition.label}'
                          : '${WeatherHeader.formatDateLabel(selected.time)} • ${WeatherHeader.formatHourLabel(selected.time)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      _hourSummary(selected),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  selected.formattedTemperature(
                    useFahrenheit: useFahrenheit,
                    includeUnit: true,
                  ),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Temperature Curve (fl_chart)
        GlassChartCard(
          title: 'Temperature Curve',
          subtitle: 'Next 12-hour forecast progression',
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          trailing: _LegendPill(
            color: accent,
            label: useFahrenheit ? '°F' : '°C',
          ),
          child: HourlyTemperatureChart(
            items: hours,
            useFahrenheit: useFahrenheit,
            textColor: primaryText,
            mutedColor: mutedText,
            reducedMotion: reducedMotion,
          ),
        ),
        const SizedBox(height: 14),

        // Rain Probability Chart (fl_chart)
        GlassChartCard(
          title: 'Rain Probability',
          subtitle: 'Precipitation percentage by hour',
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          trailing: const _LegendPill(
            color: AppColors.secondary,
            label: 'Rain %',
          ),
          child: PrecipitationChart(
            items: hours,
            mutedColor: mutedText,
            reducedMotion: reducedMotion,
          ),
        ),
      ],
    );
  }

  String _hourSummary(HourlyForecastItem item) {
    final parts = <String>[
      item.condition.label,
      'Rain ${item.precipitationProbability}%',
    ];
    if (item.relativeHumidity != null) {
      parts.add('Humidity ${item.relativeHumidity}%');
    }
    if (item.windSpeedKmh != null) {
      parts.add('Wind ${item.windSpeedKmh!.round()} km/h');
    }
    if (item.uvIndex != null) {
      parts.add('UV ${item.uvIndex!.toStringAsFixed(1)}');
    }
    return parts.join(' • ');
  }
}

class _WeeklyForecastSection extends StatelessWidget {
  final WeatherModel weather;
  final bool useFahrenheit;
  final bool reducedMotion;
  final int expandedIndex;
  final ValueChanged<int> onToggleDay;
  final WeatherBackgroundTheme bgTheme;

  const _WeeklyForecastSection({
    required this.weather,
    required this.useFahrenheit,
    required this.reducedMotion,
    required this.expandedIndex,
    required this.onToggleDay,
    required this.bgTheme,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    const accent = AppColors.darkPrimary;
    final days = weather.dailyForecast;

    if (days.isEmpty) {
      return GlassCard(
        borderRadius: 20,
        surfaceColor: bgTheme.cardSurface,
        borderColor: bgTheme.cardBorder,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.calendar_today_rounded, size: 36, color: accent),
            const SizedBox(height: 10),
            Text(
              '7-Day forecast unavailable',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: primaryText),
            ),
          ],
        ),
      );
    }

    var weekMinC = days.first.minTemperatureCelsius;
    var weekMaxC = days.first.maxTemperatureCelsius;
    for (final d in days) {
      if (d.minTemperatureCelsius < weekMinC) weekMinC = d.minTemperatureCelsius;
      if (d.maxTemperatureCelsius > weekMaxC) weekMaxC = d.maxTemperatureCelsius;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          borderRadius: 22,
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '7-Day Forecast',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: primaryText, fontSize: 17),
                    ),
                    Text(
                      'Tap day for details',
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: mutedText),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < days.length; i++) ...[
                _ExpandableDayRow(
                  day: days[i],
                  isToday: i == 0,
                  isExpanded: expandedIndex == i,
                  weekMinC: weekMinC,
                  weekMaxC: weekMaxC,
                  avgHumidity: weather.averageHumidityForDay(days[i].date) ??
                      (i == 0 ? weather.relativeHumidity : null),
                  useFahrenheit: useFahrenheit,
                  primaryText: primaryText,
                  mutedText: mutedText,
                  onTap: () => onToggleDay(i),
                ),
                if (i < days.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassChartCard(
          title: '7-Day Temperature Overview',
          subtitle: 'Daily high & low forecast trend',
          surfaceColor: bgTheme.cardSurface,
          borderColor: bgTheme.cardBorder,
          trailing: const _LegendPill(
            color: AppColors.tertiaryAmber,
            label: 'High / Low',
          ),
          child: WeeklyTemperatureChart(
            days: days,
            useFahrenheit: useFahrenheit,
            textColor: primaryText,
            mutedColor: mutedText,
            reducedMotion: reducedMotion,
          ),
        ),
      ],
    );
  }
}

class _ExpandableDayRow extends StatelessWidget {
  final DailyForecastItem day;
  final bool isToday;
  final bool isExpanded;
  final double weekMinC;
  final double weekMaxC;
  final int? avgHumidity;
  final bool useFahrenheit;
  final Color primaryText;
  final Color mutedText;
  final VoidCallback onTap;

  const _ExpandableDayRow({
    required this.day,
    required this.isToday,
    required this.isExpanded,
    required this.weekMinC,
    required this.weekMaxC,
    this.avgHumidity,
    required this.useFahrenheit,
    required this.primaryText,
    required this.mutedText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.darkPrimary;
    final rowBg = Colors.white.withValues(alpha: isExpanded ? 0.16 : 0.08);
    final span = math.max(1.0, weekMaxC - weekMinC);
    final startFrac =
        ((day.minTemperatureCelsius - weekMinC) / span).clamp(0.0, 1.0);
    final endFrac =
        ((day.maxTemperatureCelsius - weekMinC) / span).clamp(0.0, 1.0);
    final condition = day.condition;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: rowBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded
              ? accent.withValues(alpha: 0.45)
              : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday ? 'Today' : _shortWeekday(day.date.weekday),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: isToday ? accent : primaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          _shortDate(day.date),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: mutedText,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        condition.icon,
                        size: 21,
                        color: day.weatherCode <= 1
                            ? AppColors.tertiaryAmber
                            : accent,
                      ),
                      const SizedBox(width: 4),
                      SizedBox(
                        width: 30,
                        child: Text(
                          day.precipitationProbabilityMax != null
                              ? '${day.precipitationProbabilityMax}%'
                              : '',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: accent,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          day.formattedMin(useFahrenheit: useFahrenheit),
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: mutedText,
                                  ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth;
                              final left = w * startFrac;
                              final barW =
                                  math.max(6.0, w * (endFrac - startFrac));
                              return Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: mutedText.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: left,
                                      width: math.min(barW, w - left),
                                      top: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColors.secondary,
                                              AppColors.tertiaryAmber,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          day.formattedMax(useFahrenheit: useFahrenheit),
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: primaryText,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: mutedText,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _MiniDayStat(
                          icon: Icons.air_rounded,
                          label: 'WIND MAX',
                          value: day.windSpeedMaxKmh != null
                              ? '${day.windSpeedMaxKmh!.round()} km/h'
                              : '--',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniDayStat(
                          icon: Icons.water_drop_outlined,
                          label: 'HUMIDITY',
                          value: avgHumidity != null ? '$avgHumidity%' : '--',
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniDayStat(
                          icon: Icons.wb_sunny_outlined,
                          label: 'UV INDEX MAX',
                          value: day.uvIndexMax != null
                              ? '${day.uvIndexMax!.toStringAsFixed(0)} ${AppConstants.uvCategoryLabel(day.uvIndexMax!)}'
                              : '--',
                          valueColor: AppColors.tertiaryAmber,
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniDayStat(
                          icon: Icons.wb_twilight_rounded,
                          label: 'SUNRISE / SET',
                          value: day.sunrise != null && day.sunset != null
                              ? '${WeatherHeader.formatTimeLabel(day.sunrise!)} · ${WeatherHeader.formatTimeLabel(day.sunset!)}'
                              : condition.label,
                          primaryText: primaryText,
                          mutedText: mutedText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _shortWeekday(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static String _shortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[(dt.month - 1).clamp(0, 11)]} ${dt.day}';
  }
}

class _MiniDayStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color primaryText;
  final Color mutedText;
  final Color? valueColor;

  const _MiniDayStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.primaryText,
    required this.mutedText,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceContainer.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: mutedText),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: mutedText,
                        fontSize: 10,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: valueColor ?? primaryText,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _LegendPill extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendPill({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceHigh.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
