import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/weather_model.dart';
import '../../utils/app_theme.dart';
import '../weather_header.dart';

/// 24-hour precipitation probability bar chart rendered with `fl_chart`.
class PrecipitationChart extends StatelessWidget {
  final List<HourlyForecastItem> items;
  final Color mutedColor;
  final bool reducedMotion;

  const PrecipitationChart({
    super.key,
    required this.items,
    required this.mutedColor,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(
        height: 130,
        child: Center(child: Text('Precipitation forecast unavailable')),
      );
    }

    final slice = items.take(10).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barActiveColor = isDark ? AppColors.darkPrimaryContainer : AppColors.primary;
    final barIdleColor =
        isDark ? AppColors.darkSecondaryPeriwinkle : AppColors.secondary;

    return SizedBox(
      height: 145,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 100,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 50,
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
                interval: 50,
                getTitlesWidget: (val, _) => Text(
                  '${val.round()}%',
                  style: TextStyle(color: mutedColor, fontSize: 10),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (val, _) {
                  final idx = val.round();
                  if (idx < 0 || idx >= slice.length) return const SizedBox();
                  if (idx != 0 && idx % 2 != 0) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      idx == 0 ? 'Now' : WeatherHeader.formatHourLabel(slice[idx].time),
                      style: TextStyle(
                        color: idx == 0 ? barActiveColor : mutedColor,
                        fontSize: 10,
                        fontWeight: idx == 0 ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) =>
                  isDark ? AppColors.darkSurfaceHighest : AppColors.lightPrimaryText,
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipItem: (group, _, rod, _) {
                final idx = group.x.clamp(0, slice.length - 1);
                final label = idx == 0
                    ? 'Now'
                    : WeatherHeader.formatHourLabel(slice[idx].time);
                return BarTooltipItem(
                  '$label: ${rod.toY.round()}%',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
          barGroups: [
            for (var i = 0; i < slice.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: slice[i].precipitationProbability.toDouble(),
                    width: 12,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    color: slice[i].precipitationProbability >= 50
                        ? barActiveColor
                        : barIdleColor.withValues(alpha: 0.7),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: 100,
                      color: mutedColor.withValues(alpha: 0.08),
                    ),
                  ),
                ],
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
