import 'package:flutter/material.dart';

import '../animations/weather_animation_type.dart';
import '../models/weather_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_background_helper.dart';
import 'weather_animation_widget.dart';
import 'weather_header.dart';

/// Open atmospheric Hero weather section placed directly above the full-screen
/// animated weather backdrop (no heavy box obscuring the animated sky):
/// - Animated temperature display via [TweenAnimationBuilder]
/// - Condition label + "Feels like" subtitle directly over the sky
/// - Compact translucent high/low & weather illustration accent
class CurrentTemperatureCard extends StatelessWidget {
  final WeatherModel weather;
  final bool useFahrenheit;
  final WeatherAnimationType? animationOverride;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool isActive;
  final bool isRefreshing;
  final VoidCallback? onRefresh;

  const CurrentTemperatureCard({
    super.key,
    required this.weather,
    required this.useFahrenheit,
    this.animationOverride,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    this.isActive = true,
    this.isRefreshing = false,
    this.onRefresh,
  });

  static const _heroShadows = [
    Shadow(
      color: Color(0x66000000),
      blurRadius: 14,
      offset: Offset(0, 2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: weather.weatherCode,
      isDay: weather.isDay,
      brightness: brightness,
      windSpeedKmh: weather.windSpeedKmh,
      overrideType: animationOverride,
    );

    final condition = weather.condition;
    final targetDisplayTemp = useFahrenheit
        ? AppConstants.celsiusToFahrenheit(weather.temperatureCelsius)
        : weather.temperatureCelsius;
    final unitSuffix = useFahrenheit ? '°F' : '°C';
    final feelsLikeText =
        weather.formattedFeelsLike(useFahrenheit: useFahrenheit);
    final maxText = weather.formattedMax(useFahrenheit: useFahrenheit);
    final minText = weather.formattedMin(useFahrenheit: useFahrenheit);
    final updatedTimeStr = WeatherHeader.formatTimeLabel(weather.fetchedAt);
    final reduceTransitions = reducedMotion ||
        !animationsEnabled ||
        MediaQuery.disableAnimationsOf(context);

    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      child: Column(
        children: [
          // Subtle animated condition emblem & sync pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: bgTheme.cardSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: bgTheme.cardBorder, width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WeatherAnimationWidget(
                      weatherCode: weather.weatherCode,
                      isDay: weather.isDay,
                      size: 22,
                      animationsEnabled: animationsEnabled,
                      reducedMotion: reducedMotion,
                      isActive: isActive,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      WeatherHeader.formatDateLabel(weather.locationNow),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: mutedText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: isRefreshing ? null : onRefresh,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: bgTheme.cardSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: bgTheme.cardBorder, width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sync_rounded,
                        size: 13,
                        color: AppColors.darkPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isRefreshing ? 'Updating...' : updatedTimeStr,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Giant centered luminous temperature over the open sky
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetDisplayTemp),
                duration: reduceTransitions
                    ? Duration.zero
                    : const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) {
                  return Text(
                    animatedValue.round().toString(),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: primaryText,
                          fontSize: 78,
                          fontWeight: FontWeight.w200,
                          height: 0.96,
                          shadows: _heroShadows,
                        ),
                  );
                },
              ),
              Text(
                unitSuffix,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: primaryText.withValues(alpha: 0.92),
                      fontSize: 34,
                      fontWeight: FontWeight.w300,
                      shadows: _heroShadows,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            condition.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryText,
                  fontWeight: FontWeight.w500,
                  fontSize: 22,
                  shadows: _heroShadows,
                ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Feels like $feelsLikeText',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: mutedText,
                      fontWeight: FontWeight.w500,
                      shadows: _heroShadows,
                    ),
              ),
              if (maxText != null && minText != null) ...[
                Text(
                  '  •  ',
                  style: TextStyle(color: mutedText, shadows: _heroShadows),
                ),
                Text(
                  'H:$maxText  L:$minText',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: mutedText,
                        fontWeight: FontWeight.w500,
                        shadows: _heroShadows,
                      ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
