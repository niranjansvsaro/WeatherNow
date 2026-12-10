import 'package:flutter/material.dart';

import '../animations/weather_animation_type.dart';
import '../models/air_quality_model.dart';
import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_insights_service.dart';
import '../utils/app_theme.dart';
import '../widgets/current_temperature.dart';
import '../widgets/error_widget.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/loading_widget.dart';
import '../widgets/weather_details.dart';

/// Represents the possible UI states of the Home / Current Weather screen.
enum HomeWeatherStatus {
  loading,
  loaded,
  gpsDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

/// Screen 1 – Level 3 Liquid Glass Home Dashboard reproducing Stitch L3
/// (`1aeb664a70184065b4dd4e782903ca4a`).
class HomeScreen extends StatelessWidget {
  final HomeWeatherStatus status;
  final CityModel? city;
  final WeatherModel? weather;
  final AirQualityModel? airQuality;
  final AqiScale aqiScale;
  final bool useFahrenheit;
  final WeatherAnimationType? animationOverride;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool isActive;
  final String? errorMessage;
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final VoidCallback onEnableLocation;
  final VoidCallback onOpenAppSettings;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onGoToSearch;
  final VoidCallback? onOpenDetails;
  final VoidCallback? onOpenAirQuality;
  final VoidCallback? onOpenInsights;
  final VoidCallback? onOpenHourlyForecast;
  final VoidCallback? onOpenWeeklyForecast;
  final VoidCallback? onResetAnimationPreview;

  const HomeScreen({
    super.key,
    required this.status,
    required this.city,
    required this.weather,
    this.airQuality,
    this.aqiScale = AqiScale.usAqi,
    required this.useFahrenheit,
    this.animationOverride,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    this.isActive = true,
    required this.errorMessage,
    required this.isRefreshing,
    required this.onRefresh,
    required this.onEnableLocation,
    required this.onOpenAppSettings,
    required this.onOpenLocationSettings,
    required this.onGoToSearch,
    this.onOpenDetails,
    this.onOpenAirQuality,
    this.onOpenInsights,
    this.onOpenHourlyForecast,
    this.onOpenWeeklyForecast,
    this.onResetAnimationPreview,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case HomeWeatherStatus.loading:
        return const LoadingWeatherWidget(
          message: 'Getting your weather...',
        );

      case HomeWeatherStatus.gpsDisabled:
        return LocationPromptView(
          title: 'Enable Location Services',
          description:
              'GPS is turned off on your device. Enable location services to view local weather, or search for a city instead.',
          primaryButtonLabel: 'Enable Location',
          primaryButtonIcon: Icons.location_searching_rounded,
          onPrimaryAction: onOpenLocationSettings,
          onSearchCity: onGoToSearch,
        );

      case HomeWeatherStatus.permissionDenied:
        return LocationPromptView(
          title: 'Enable Your Location',
          description:
              'Allow location access to see weather conditions around you.',
          primaryButtonLabel: 'Enable Location',
          primaryButtonIcon: Icons.near_me_rounded,
          onPrimaryAction: onEnableLocation,
          onSearchCity: onGoToSearch,
        );

      case HomeWeatherStatus.permissionDeniedForever:
        return LocationPromptView(
          title: 'Location Access Needed',
          description:
              'Location permission is disabled in settings. Allow access in app settings or search for a city manually.',
          primaryButtonLabel: 'Open App Settings',
          primaryButtonIcon: Icons.settings_rounded,
          onPrimaryAction: onOpenAppSettings,
          onSearchCity: onGoToSearch,
        );

      case HomeWeatherStatus.error:
        return WeatherErrorView(
          title: 'Unable to load weather.',
          message: errorMessage ??
              'Unable to load weather right now. Please check your connection and try again.',
          onRetry: onRefresh,
          onSearchCity: onGoToSearch,
        );

      case HomeWeatherStatus.loaded:
        if (weather == null || city == null) {
          return WeatherErrorView(
            title: 'Unable to load weather.',
            message: 'Weather information is currently unavailable.',
            onRetry: onRefresh,
            onSearchCity: onGoToSearch,
          );
        }

        final insights = const WeatherInsightsService().generate(
          city: city!,
          weather: weather!,
          airQuality: airQuality,
          aqiScale: aqiScale,
          useFahrenheit: useFahrenheit,
        );

        return RefreshIndicator(
          onRefresh: () async => onRefresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 108),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (animationOverride != null) ...[
                  GlassCard(
                    onTap: onResetAnimationPreview,
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          animationOverride!.icon,
                          size: 18,
                          color: AppColors.tertiaryAmber,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Previewing "${animationOverride!.label}" background',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Text(
                          'Reset',
                          style: TextStyle(
                            color: AppColors.darkPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                CurrentTemperatureCard(
                  weather: weather!,
                  useFahrenheit: useFahrenheit,
                  animationOverride: animationOverride,
                  animationsEnabled: animationsEnabled,
                  reducedMotion: reducedMotion,
                  isActive: isActive,
                  isRefreshing: isRefreshing,
                  onRefresh: onRefresh,
                ),
                const SizedBox(height: 14),
                WeatherDetailsGrid(
                  city: city!,
                  weather: weather!,
                  airQuality: airQuality,
                  aqiScale: aqiScale,
                  todaySummary: insights.todaySummary,
                  useFahrenheit: useFahrenheit,
                  animationOverride: animationOverride,
                  onOpenDetails: onOpenDetails,
                  onOpenAirQuality: onOpenAirQuality,
                  onOpenInsights: onOpenInsights,
                  onOpenHourlyForecast: onOpenHourlyForecast,
                  onOpenWeeklyForecast: onOpenWeeklyForecast,
                ),
              ],
            ),
          ),
        );
    }
  }
}

/// Convenience extension mapping [LocationStatus] to [HomeWeatherStatus].
extension LocationStatusMapper on LocationStatus {
  HomeWeatherStatus toHomeStatus() {
    switch (this) {
      case LocationStatus.serviceDisabled:
        return HomeWeatherStatus.gpsDisabled;
      case LocationStatus.permissionDenied:
        return HomeWeatherStatus.permissionDenied;
      case LocationStatus.permissionDeniedForever:
        return HomeWeatherStatus.permissionDeniedForever;
      case LocationStatus.error:
        return HomeWeatherStatus.permissionDenied;
      case LocationStatus.success:
        return HomeWeatherStatus.loading;
    }
  }
}
