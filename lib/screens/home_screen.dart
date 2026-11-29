import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../widgets/current_temperature.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/weather_details.dart';
import '../widgets/weather_header.dart';

/// Represents the possible UI states of the Home / Current Weather screen.
enum HomeWeatherStatus {
  loading,
  loaded,
  gpsDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

/// Screen 1 – Home / Current Weather screen reproducing the Stitch design.
class HomeScreen extends StatelessWidget {
  final HomeWeatherStatus status;
  final CityModel? city;
  final WeatherModel? weather;
  final bool useFahrenheit;
  final String? errorMessage;
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final VoidCallback onEnableLocation;
  final VoidCallback onOpenAppSettings;
  final VoidCallback onOpenLocationSettings;
  final VoidCallback onGoToSearch;

  const HomeScreen({
    super.key,
    required this.status,
    required this.city,
    required this.weather,
    required this.useFahrenheit,
    required this.errorMessage,
    required this.isRefreshing,
    required this.onRefresh,
    required this.onEnableLocation,
    required this.onOpenAppSettings,
    required this.onOpenLocationSettings,
    required this.onGoToSearch,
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

        return RefreshIndicator(
          onRefresh: () async => onRefresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeatherHeader(
                  city: city!,
                  lastUpdated: weather!.fetchedAt,
                  onRefresh: onRefresh,
                  isRefreshing: isRefreshing,
                ),
                const SizedBox(height: 20),
                CurrentTemperatureCard(
                  weather: weather!,
                  useFahrenheit: useFahrenheit,
                ),
                const SizedBox(height: 20),
                WeatherDetailsGrid(weather: weather!),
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
