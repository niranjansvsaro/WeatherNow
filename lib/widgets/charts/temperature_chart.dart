import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/weather_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../weather_header.dart';

/// 24-hour interactive temperature curve rendered with `fl_chart`.
class HourlyTemperatureChart extends StatelessWidget {
  final List<HourlyForecastItem> items;
  final bool useFahrenheit;
  final Color textColor;
  final Color mutedColor;
  final bool reducedMotion;

  const HourlyTemperatureChart({
    super.key,
    required this.items,
    required this.useFahrenheit,
    required this.textColor,
    required this.mutedColor,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(
        height: 150,
        child: Center(child: Text('Hourly temperature data unavailable')),
      );
    }

    final slice = items.take(12).toList();
    final temps = slice
        .map((e) => useFahrenheit
            ? AppConstants.celsiusToFahrenheit(e.temperatureCelsius)
            : e.temperatureCelsius)
        .toList();
    final minVal = temps.reduce(math.min) - 2;
    final maxVal = temps.reduce(math.max) + 2;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    final spots = [
      for (var i = 0; i < temps.length; i++) FlSpot(i.toDouble(), temps[i]),
    ];

    return SizedBox(
      height: 165,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: math.max(1, slice.length - 1).toDouble(),
          minY: minVal,
          maxY: maxVal,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: math.max(2, ((maxVal - minVal) / 3).roundToDouble()),
            getDrawingHorizontalLine: (_) => FlLine(
              color: mutedColor.withValues(alpha: 0.14),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: math.max(2, ((maxVal - minVal) / 2).roundToDouble()),
                getTitlesWidget: (val, _) => Text(
                  '${val.round()}°',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (val, _) {
                  final idx = val.round();
                  if (idx < 0 || idx >= slice.length) return const SizedBox();
                  if (idx != 0 && idx % 3 != 0 && idx != slice.length - 1) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      idx == 0 ? 'Now' : WeatherHeader.formatHourLabel(slice[idx].time),
                      style: TextStyle(
                        color: idx == 0 ? lineColor : mutedColor,
                        fontSize: 10,
                        fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) =>
                  isDark ? AppColors.darkSurfaceHighest : AppColors.lightPrimaryText,
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final idx = spot.x.round().clamp(0, slice.length - 1);
                  final item = slice[idx];
                  final label = idx == 0
                      ? 'Now'
                      : WeatherHeader.formatHourLabel(item.time);
                  return LineTooltipItem(
                    '$label\n${spot.y.round()}°${useFahrenheit ? 'F' : 'C'}',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.34,
              color: lineColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, _) =>
                    spot.x == 0 || spot.x.round() % 3 == 0,
                getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                  radius: spot.x == 0 ? 4.5 : 3.0,
                  color: spot.x == 0 ? AppColors.tertiaryAmber : lineColor,
                  strokeWidth: 1.5,
                  strokeColor: Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.32),
                    lineColor.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 280),
      ),
    );
  }
}

/// 7-day high & low temperature overview chart rendered with `fl_chart`.
class WeeklyTemperatureChart extends StatelessWidget {
  final List<DailyForecastItem> days;
  final bool useFahrenheit;
  final Color textColor;
  final Color mutedColor;
  final bool reducedMotion;

  const WeeklyTemperatureChart({
    super.key,
    required this.days,
    required this.useFahrenheit,
    required this.textColor,
    required this.mutedColor,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return const SizedBox(height: 120);
    }

    final maxVals = days
        .map((d) => useFahrenheit
            ? AppConstants.celsiusToFahrenheit(d.maxTemperatureCelsius)
            : d.maxTemperatureCelsius)
        .toList();
    final minVals = days
        .map((d) => useFahrenheit
            ? AppConstants.celsiusToFahrenheit(d.minTemperatureCelsius)
            : d.minTemperatureCelsius)
        .toList();

    final minY = minVals.reduce(math.min) - 2;
    final maxY = maxVals.reduce(math.max) + 2;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lowColor = isDark ? AppColors.darkPrimary : AppColors.primary;

    return SizedBox(
      height: 145,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: math.max(1, days.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: mutedColor.withValues(alpha: 0.14),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: math.max(3, ((maxY - minY) / 2).roundToDouble()),
                getTitlesWidget: (val, _) => Text(
                  '${val.round()}°',
                  style: TextStyle(color: mutedColor, fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 1,
                getTitlesWidget: (val, _) {
                  final idx = val.round();
                  if (idx < 0 || idx >= days.length) return const SizedBox();
                  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  final label = idx == 0
                      ? 'Today'
                      : names[(days[idx].date.weekday - 1).clamp(0, 6)];
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: idx == 0 ? AppColors.tertiaryAmber : mutedColor,
                        fontSize: 10,
                        fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) =>
                  isDark ? AppColors.darkSurfaceHighest : AppColors.lightPrimaryText,
              tooltipBorderRadius: BorderRadius.circular(10),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < maxVals.length; i++)
                  FlSpot(i.toDouble(), maxVals[i]),
              ],
              isCurved: true,
              color: AppColors.tertiaryAmber,
              barWidth: 2.8,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.tertiaryAmber.withValues(alpha: 0.22),
                    AppColors.tertiaryAmber.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            LineChartBarData(
              spots: [
                for (var i = 0; i < minVals.length; i++)
                  FlSpot(i.toDouble(), minVals[i]),
              ],
              isCurved: true,
              color: lowColor,
              barWidth: 2.2,
              dashArray: const [5, 4],
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 280),
      ),
    );
  }
}
