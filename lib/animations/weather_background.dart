import 'package:flutter/material.dart';

import '../utils/weather_background_helper.dart';
import 'cloud_animation.dart';
import 'fog_animation.dart';
import 'lightning_animation.dart';
import 'night_animation.dart';
import 'rain_animation.dart';
import 'snow_animation.dart';
import 'sunny_animation.dart';
import 'weather_animation_type.dart';
import 'wind_animation.dart';

export 'weather_animation_type.dart';

/// Full-screen dynamic weather background engine that selects one of 10
/// atmospheric animations from live weather conditions (or an optional debug
/// preview override), smoothly crossfades environments, pauses offscreen/in
/// background, and honors reduced-motion preferences.
class WeatherBackground extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final double? windSpeedKmh;
  final WeatherAnimationType? previewOverride;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool isActive;
  final Widget child;

  const WeatherBackground({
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
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _appInForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant WeatherBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationsEnabled != widget.animationsEnabled ||
        oldWidget.reducedMotion != widget.reducedMotion ||
        oldWidget.isActive != widget.isActive) {
      _syncAnimationState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground != _appInForeground) {
      _appInForeground = foreground;
      _syncAnimationState();
    }
  }

  bool get _shouldAnimate {
    if (!widget.animationsEnabled || widget.reducedMotion || !widget.isActive) {
      return false;
    }
    if (!_appInForeground) return false;
    if (MediaQuery.disableAnimationsOf(context)) return false;
    return true;
  }

  void _syncAnimationState() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final animationType = widget.previewOverride ??
        WeatherAnimationDetector.detect(
          weatherCode: widget.weatherCode,
          isDay: widget.isDay,
          windSpeedKmh: widget.windSpeedKmh,
        );
    final bgTheme = WeatherBackgroundHelper.themeForAnimation(
      animationType: animationType,
      brightness: brightness,
    );

    final reduceTransitions = widget.reducedMotion ||
        !widget.animationsEnabled ||
        MediaQuery.disableAnimationsOf(context);
    final transitionDuration =
        reduceTransitions ? Duration.zero : const Duration(milliseconds: 650);

    return AnimatedContainer(
      duration: transitionDuration,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: bgTheme.gradientColors,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedSwitcher(
                  duration: transitionDuration,
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: KeyedSubtree(
                    key: ValueKey<WeatherAnimationType>(animationType),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final progress =
                            _shouldAnimate ? _controller.value : 0.25;
                        return SizedBox.expand(
                          child: CustomPaint(
                            painter: _painterForType(
                              animationType: animationType,
                              progress: progress,
                              bgTheme: bgTheme,
                              isDark: isDark,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }

  CustomPainter _painterForType({
    required WeatherAnimationType animationType,
    required double progress,
    required WeatherBackgroundTheme bgTheme,
    required bool isDark,
  }) {
    switch (animationType) {
      case WeatherAnimationType.sunny:
        return SunnyBackgroundPainter(
          progress: progress,
          glowPrimary: bgTheme.glowPrimary,
          glowSecondary: bgTheme.glowSecondary,
          isDark: isDark,
        );
      case WeatherAnimationType.partlyCloudy:
        return CloudBackgroundPainter(
          progress: progress,
          partlyCloudy: true,
          isDark: isDark,
          glowPrimary: bgTheme.glowPrimary,
        );
      case WeatherAnimationType.cloudy:
        return CloudBackgroundPainter(
          progress: progress,
          partlyCloudy: false,
          isDark: isDark,
          glowPrimary: bgTheme.glowPrimary,
        );
      case WeatherAnimationType.rain:
        return RainBackgroundPainter(
          progress: progress,
          isHeavy: false,
          accentColor: bgTheme.glowPrimary,
        );
      case WeatherAnimationType.heavyRain:
        return RainBackgroundPainter(
          progress: progress,
          isHeavy: true,
          accentColor: bgTheme.glowPrimary,
        );
      case WeatherAnimationType.thunderstorm:
        return ThunderstormBackgroundPainter(
          progress: progress,
          accentColor: bgTheme.glowSecondary,
        );
      case WeatherAnimationType.snow:
        return SnowBackgroundPainter(
          progress: progress,
          isDark: isDark,
        );
      case WeatherAnimationType.fog:
        return FogBackgroundPainter(
          progress: progress,
          isDark: isDark,
        );
      case WeatherAnimationType.clearNight:
        return NightBackgroundPainter(
          progress: progress,
          glowPrimary: bgTheme.glowPrimary,
          glowSecondary: bgTheme.glowSecondary,
        );
      case WeatherAnimationType.windy:
        return WindBackgroundPainter(
          progress: progress,
          isDark: isDark,
          accentColor: bgTheme.glowPrimary,
        );
    }
  }
}
