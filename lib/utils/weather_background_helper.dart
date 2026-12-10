import 'package:flutter/material.dart';

import '../animations/weather_animation_type.dart';
import 'weather_code_helper.dart';

/// Describes the atmospheric gradient palette, translucent Liquid Glass surface
/// tint, specular border, and crisp hero typography colors for a given weather
/// atmosphere.
class WeatherBackgroundTheme {
  final List<Color> gradientColors;
  final Color glowPrimary;
  final Color glowSecondary;
  final Color cardSurface;
  final Color cardBorder;
  final Color heroTextColor;
  final Color heroMutedTextColor;

  const WeatherBackgroundTheme({
    required this.gradientColors,
    required this.glowPrimary,
    required this.glowSecondary,
    required this.cardSurface,
    required this.cardBorder,
    required this.heroTextColor,
    required this.heroMutedTextColor,
  });
}

/// Computes Liquid Glass weather-specific atmospheric palettes across all 10
/// [WeatherAnimationType] environments matching the full-screen sky + frosted
/// dark-tinted glass design.
class WeatherBackgroundHelper {
  WeatherBackgroundHelper._();

  static WeatherBackgroundTheme themeForAnimation({
    required WeatherAnimationType animationType,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;

    switch (animationType) {
      case WeatherAnimationType.sunny:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF0A2756), Color(0xFF154E91), Color(0xFF0F2D4A)]
              : const [Color(0xFF1C75DF), Color(0xFF4CA9F5), Color(0xFF69BEEB)],
          glowPrimary: const Color(0xFFFFD147),
          glowSecondary: const Color(0xFF7DD3FC),
          cardSurface: const Color(0x610A1C36),
          cardBorder: const Color(0x42FFFFFF),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE6F2FF),
        );

      case WeatherAnimationType.partlyCloudy:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF0C2245), Color(0xFF1A4378), Color(0xFF0E233E)]
              : const [Color(0xFF1C6FD3), Color(0xFF479CE6), Color(0xFF5FA8D3)],
          glowPrimary: const Color(0xFFFDE047),
          glowSecondary: const Color(0xFF93C5FD),
          cardSurface: const Color(0x630A1B33),
          cardBorder: const Color(0x40FFFFFF),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE2EEFF),
        );

      case WeatherAnimationType.cloudy:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF142136), Color(0xFF223552), Color(0xFF101C2E)]
              : const [Color(0xFF3E5E82), Color(0xFF597A9E), Color(0xFF456384)],
          glowPrimary: const Color(0xFFCBD5E1),
          glowSecondary: const Color(0xFF93C5FD),
          cardSurface: const Color(0x660D1A2E),
          cardBorder: const Color(0x3DFFFFFF),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE2E8F0),
        );

      case WeatherAnimationType.rain:
        return const WeatherBackgroundTheme(
          gradientColors: [
            Color(0xFF08172E),
            Color(0xFF102A4B),
            Color(0xFF0B2239),
          ],
          glowPrimary: Color(0xFF60A5FA),
          glowSecondary: Color(0xFF38BDF8),
          cardSurface: Color(0x6B09172B),
          cardBorder: Color(0x3D8ED5FF),
          heroTextColor: Color(0xFFFFFFFF),
          heroMutedTextColor: Color(0xFFDBEAFE),
        );

      case WeatherAnimationType.heavyRain:
        return const WeatherBackgroundTheme(
          gradientColors: [
            Color(0xFF040D1E),
            Color(0xFF0C203D),
            Color(0xFF071528),
          ],
          glowPrimary: Color(0xFF60A5FA),
          glowSecondary: Color(0xFF2563EB),
          cardSurface: Color(0x70081326),
          cardBorder: Color(0x3D7BD0FF),
          heroTextColor: Color(0xFFFFFFFF),
          heroMutedTextColor: Color(0xFFCBD5E1),
        );

      case WeatherAnimationType.thunderstorm:
        return const WeatherBackgroundTheme(
          gradientColors: [
            Color(0xFF090F24),
            Color(0xFF151F42),
            Color(0xFF080E20),
          ],
          glowPrimary: Color(0xFFA78BFA),
          glowSecondary: Color(0xFF93C5FD),
          cardSurface: Color(0x700C1329),
          cardBorder: Color(0x40A5B4FC),
          heroTextColor: Color(0xFFFFFFFF),
          heroMutedTextColor: Color(0xFFE2E8F0),
        );

      case WeatherAnimationType.snow:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF0D253E), Color(0xFF1B456E), Color(0xFF102A45)]
              : const [Color(0xFF2C669C), Color(0xFF4D89BA), Color(0xFF3E76A8)],
          glowPrimary: const Color(0xFFE0F2FE),
          glowSecondary: const Color(0xFFBAE6FD),
          cardSurface: const Color(0x660B213A),
          cardBorder: const Color(0x47E0F2FE),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE0F2FE),
        );

      case WeatherAnimationType.fog:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF142632), Color(0xFF244050), Color(0xFF12232D)]
              : const [Color(0xFF4B677B), Color(0xFF6E8B9E), Color(0xFF4B6678)],
          glowPrimary: const Color(0xFFCBD5E1),
          glowSecondary: const Color(0xFF94A3B8),
          cardSurface: const Color(0x66122430),
          cardBorder: const Color(0x3DE2E8F0),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE2E8F0),
        );

      case WeatherAnimationType.clearNight:
        return const WeatherBackgroundTheme(
          gradientColors: [
            Color(0xFF050B20),
            Color(0xFF0D1D48),
            Color(0xFF07122B),
          ],
          glowPrimary: Color(0xFFBAE6FD),
          glowSecondary: Color(0xFF60A5FA),
          cardSurface: Color(0x690A142E),
          cardBorder: Color(0x38FFFFFF),
          heroTextColor: Color(0xFFFFFFFF),
          heroMutedTextColor: Color(0xFFDBEAFE),
        );

      case WeatherAnimationType.windy:
        return WeatherBackgroundTheme(
          gradientColors: isDark
              ? const [Color(0xFF0C2A47), Color(0xFF194E78), Color(0xFF0F3554)]
              : const [Color(0xFF2278CB), Color(0xFF53A6E8), Color(0xFF4B8EB8)],
          glowPrimary: const Color(0xFF7DD3FC),
          glowSecondary: const Color(0xFF4ADE80),
          cardSurface: const Color(0x630B2238),
          cardBorder: const Color(0x42FFFFFF),
          heroTextColor: const Color(0xFFFFFFFF),
          heroMutedTextColor: const Color(0xFFE6F4FF),
        );
    }
  }

  static WeatherBackgroundTheme themeFor({
    required WeatherVisualType visualType,
    required Brightness brightness,
  }) {
    final mapped = switch (visualType) {
      WeatherVisualType.sunny => WeatherAnimationType.sunny,
      WeatherVisualType.partlyCloudy => WeatherAnimationType.partlyCloudy,
      WeatherVisualType.cloudy => WeatherAnimationType.cloudy,
      WeatherVisualType.rainy => WeatherAnimationType.rain,
      WeatherVisualType.thunderstorm => WeatherAnimationType.thunderstorm,
      WeatherVisualType.snowy => WeatherAnimationType.snow,
      WeatherVisualType.night => WeatherAnimationType.clearNight,
    };
    return themeForAnimation(
      animationType: mapped,
      brightness: brightness,
    );
  }

  static WeatherBackgroundTheme fromWeather({
    required int weatherCode,
    required bool isDay,
    required Brightness brightness,
    double? windSpeedKmh,
    WeatherAnimationType? overrideType,
  }) {
    final type = overrideType ??
        WeatherAnimationDetector.detect(
          weatherCode: weatherCode,
          isDay: isDay,
          windSpeedKmh: windSpeedKmh,
        );
    return themeForAnimation(animationType: type, brightness: brightness);
  }
}
