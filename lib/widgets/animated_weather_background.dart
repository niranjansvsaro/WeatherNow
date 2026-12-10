import 'package:flutter/material.dart';

import '../animations/weather_background.dart';

/// Backwards-compatible wrapper around [WeatherBackground] preserving existing
/// screen constructors while powering all 10 Level 3 atmospheric animations.
class AnimatedWeatherBackground extends StatelessWidget {
  final int weatherCode;
  final bool isDay;
  final double? windSpeedKmh;
  final WeatherAnimationType? previewOverride;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool isActive;
  final Widget child;

  const AnimatedWeatherBackground({
    super.key,
    required this.weatherCode,
    required this.isDay,
    required this.child,
    this.windSpeedKmh,
    this.previewOverride,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return WeatherBackground(
      weatherCode: weatherCode,
      isDay: isDay,
      windSpeedKmh: windSpeedKmh,
      previewOverride: previewOverride,
      animationsEnabled: animationsEnabled,
      reducedMotion: reducedMotion,
      isActive: isActive,
      child: child,
    );
  }
}
