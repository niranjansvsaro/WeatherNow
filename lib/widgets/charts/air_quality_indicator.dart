import 'package:flutter/material.dart';

import '../../models/air_quality_model.dart';
import '../../utils/app_theme.dart';

/// Horizontal spectrum indicator bar for US AQI / European AQI matching Stitch L3.
class AirQualityIndicatorBar extends StatelessWidget {
  final AirQualityModel airQuality;
  final AqiScale scale;
  final Color mutedTextColor;

  const AirQualityIndicatorBar({
    super.key,
    required this.airQuality,
    required this.scale,
    required this.mutedTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final pos = airQuality.normalizedPosition(scale);
    final cat = airQuality.categoryForScale(scale);
    final alignX = (pos * 2.0 - 1.0).clamp(-0.98, 0.98);
    final labels = scale == AqiScale.usAqi
        ? const ['Good', 'Moderate', 'Unhealthy', 'Hazardous']
        : const ['Good', 'Fair', 'Moderate', 'Poor'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 18,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.darkPrimary,
                      AppColors.successMint,
                      AppColors.tertiaryAmber,
                      Color(0xFFFB923C),
                      AppColors.error,
                    ],
                  ),
                ),
              ),
              if (airQuality.valueForScale(scale) != null)
                Align(
                  alignment: Alignment(alignX, 0),
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: cat.color, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: cat.color.withValues(alpha: 0.45),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final label in labels)
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: mutedTextColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}
