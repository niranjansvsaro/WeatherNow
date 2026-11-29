import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../utils/app_theme.dart';

/// Displays the three core weather metric cards: Humidity, Wind Speed, and
/// Sky Condition.
class WeatherDetailsGrid extends StatelessWidget {
  final WeatherModel weather;

  const WeatherDetailsGrid({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final condition = weather.condition;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _DetailMetricCard(
            icon: Icons.water_drop_rounded,
            iconBgColor: isDark
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.lightPrimaryFixed.withValues(alpha: 0.65),
            iconColor: isDark ? AppColors.secondary : AppColors.primaryDeep,
            label: 'Humidity',
            value: '${weather.relativeHumidity}%',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailMetricCard(
            icon: Icons.air_rounded,
            iconBgColor: isDark
                ? AppColors.secondary.withValues(alpha: 0.2)
                : AppColors.lightSecondaryFixed.withValues(alpha: 0.7),
            iconColor: isDark ? AppColors.secondary : const Color(0xFF00668A),
            label: 'Wind',
            value: '${weather.windSpeedKmh.round()} km/h',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DetailMetricCard(
            icon: condition.icon,
            iconBgColor: isDark
                ? AppColors.primary.withValues(alpha: 0.18)
                : const Color(0xFFE1F2FF),
            iconColor: isDark ? const Color(0xFF7BD0FF) : const Color(0xFF005B7C),
            label: 'Condition',
            value: condition.shortLabel,
          ),
        ),
      ],
    );
  }
}

class _DetailMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String label;
  final String value;

  const _DetailMetricCard({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: secondaryText,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
