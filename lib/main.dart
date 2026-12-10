import 'package:flutter/material.dart';

import 'animations/weather_animation_type.dart';
import 'models/air_quality_model.dart';
import 'models/city_model.dart';
import 'models/notification_item.dart';
import 'models/weather_model.dart';
import 'screens/air_quality_screen.dart';
import 'screens/cities_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/weather_details_screen.dart';
import 'services/air_quality_service.dart';
import 'services/city_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/preferences_service.dart';
import 'services/weather_service.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'widgets/animated_weather_background.dart';
import 'widgets/glass/glass_navigation_bar.dart';
import 'widgets/glass/glass_widgets.dart';
import 'widgets/weather_header.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesService.create();
  final notificationService = NotificationService();
  await notificationService.initialize();
  runApp(
    WeatherNowApp(
      preferencesService: prefs,
      notificationService: notificationService,
    ),
  );
}

/// Root widget for the WeatherNow Level 3 Liquid Glass application.
class WeatherNowApp extends StatefulWidget {
  final PreferencesService preferencesService;
  final WeatherService? weatherService;
  final AirQualityService? airQualityService;
  final CityService? cityService;
  final LocationService? locationService;
  final NotificationService? notificationService;

  const WeatherNowApp({
    super.key,
    required this.preferencesService,
    this.weatherService,
    this.airQualityService,
    this.cityService,
    this.locationService,
    this.notificationService,
  });

  @override
  State<WeatherNowApp> createState() => _WeatherNowAppState();
}

class _WeatherNowAppState extends State<WeatherNowApp> {
  late final WeatherService _weatherService;
  late final AirQualityService _airQualityService;
  late final CityService _cityService;
  late final LocationService _locationService;
  late final NotificationService _notificationService;

  late bool _useFahrenheit;
  late AppThemePreference _themePreference;
  late bool _animationsEnabled;
  late bool _reducedMotion;
  late bool _useCurrentLocation;
  late AqiScale _aqiScale;
  late bool _notificationsEnabled;
  late bool _rainRemindersEnabled;
  late bool _dailySummaryEnabled;
  late bool _tempShiftAlertsEnabled;
  late TimeOfDay _dailySummaryTime;
  late List<CityModel> _recentCities;
  late List<CityModel> _favoriteCities;
  late List<WeatherNotificationItem> _notificationHistory;

  int _currentTabIndex = 0;
  ForecastSection _forecastSection = ForecastSection.hourly;
  HomeWeatherStatus _weatherStatus = HomeWeatherStatus.loading;
  CityModel? _currentCity;
  CityModel? _defaultCity;
  WeatherModel? _currentWeather;
  String? _errorMessage;
  bool _isRefreshing = false;

  AirQualityModel? _airQuality;
  bool _isAqiLoading = false;
  String? _aqiErrorMessage;

  NotificationPermissionState _notificationPermission =
      NotificationPermissionState.unknown;
  WeatherAnimationType? _animationPreviewOverride;

  final Map<String, WeatherModel> _cityWeatherCache = {};

  @override
  void initState() {
    super.initState();
    _weatherService = widget.weatherService ?? WeatherService();
    _airQualityService = widget.airQualityService ?? AirQualityService();
    _cityService = widget.cityService ?? CityService();
    _locationService = widget.locationService ?? LocationService();
    _notificationService = widget.notificationService ?? NotificationService();

    final prefs = widget.preferencesService;
    _useFahrenheit = prefs.useFahrenheit;
    _themePreference = prefs.themeMode;
    _animationsEnabled = prefs.animationsEnabled;
    _reducedMotion = prefs.reducedMotion;
    _useCurrentLocation = prefs.useCurrentLocation;
    _aqiScale = prefs.useEuropeanAqi ? AqiScale.europeanAqi : AqiScale.usAqi;
    _notificationsEnabled = prefs.notificationsEnabled;
    _rainRemindersEnabled = prefs.rainRemindersEnabled;
    _dailySummaryEnabled = prefs.dailySummaryEnabled;
    _tempShiftAlertsEnabled = prefs.tempShiftAlertsEnabled;
    _dailySummaryTime = prefs.dailySummaryTime;
    _recentCities = prefs.getRecentCities();
    _favoriteCities = prefs.getFavoriteCities();
    _defaultCity = prefs.getDefaultCity();
    _currentCity = prefs.getSelectedCity();
    _notificationHistory = prefs.getNotificationHistory();

    _checkNotificationPermission();
    _initializeWeather();
    _refreshFavoriteCitiesWeather();
  }

  @override
  void dispose() {
    if (widget.weatherService == null) {
      _weatherService.dispose();
    }
    if (widget.airQualityService == null) {
      _airQualityService.dispose();
    }
    if (widget.cityService == null) {
      _cityService.dispose();
    }
    super.dispose();
  }

  Future<void> _checkNotificationPermission() async {
    final perm = await _notificationService.checkPermission();
    if (!mounted) return;
    setState(() {
      _notificationPermission = perm;
    });
  }

  Future<void> _initializeWeather() async {
    final preferredCity = _defaultCity ?? _currentCity;
    if (preferredCity != null && !preferredCity.isCurrentLocation) {
      await _loadWeatherForCity(preferredCity);
      return;
    }

    if (_useCurrentLocation) {
      await _loadWeatherFromCurrentLocation();
    } else if (preferredCity != null) {
      await _loadWeatherForCity(preferredCity);
    } else {
      if (!mounted) return;
      setState(() {
        _weatherStatus = HomeWeatherStatus.permissionDenied;
      });
    }
  }

  Future<void> _loadWeatherFromCurrentLocation({
    bool showFullLoading = true,
  }) async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
      if (showFullLoading || _currentWeather == null) {
        _weatherStatus = HomeWeatherStatus.loading;
      }
      _errorMessage = null;
    });

    final locationResult = await _locationService.getCurrentLocation(
      requestPermissionIfDenied: true,
    );

    if (!mounted) return;

    if (!locationResult.isSuccess) {
      setState(() {
        _isRefreshing = false;
        _weatherStatus = locationResult.status.toHomeStatus();
        _errorMessage = locationResult.message;
      });
      return;
    }

    final gpsCity = CityModel(
      name: 'Current Location',
      country:
          '${locationResult.latitude!.toStringAsFixed(2)}, ${locationResult.longitude!.toStringAsFixed(2)}',
      latitude: locationResult.latitude!,
      longitude: locationResult.longitude!,
      isCurrentLocation: true,
    );

    await _fetchWeather(gpsCity, saveAsSelected: true);
  }

  Future<void> _loadWeatherForCity(
    CityModel city, {
    bool showFullLoading = true,
  }) async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
      if (showFullLoading || _currentWeather == null) {
        _weatherStatus = HomeWeatherStatus.loading;
      }
      _errorMessage = null;
    });

    await _fetchWeather(city, saveAsSelected: true);
  }

  Future<void> _fetchWeather(
    CityModel city, {
    required bool saveAsSelected,
  }) async {
    try {
      final weather = await _weatherService.fetchCurrentWeather(
        latitude: city.latitude,
        longitude: city.longitude,
      );
      if (saveAsSelected) {
        await widget.preferencesService.setSelectedCity(city);
      }
      if (!mounted) return;
      setState(() {
        _currentCity = city;
        _currentWeather = weather;
        _weatherStatus = HomeWeatherStatus.loaded;
        _errorMessage = null;
        _isRefreshing = false;
        _cityWeatherCache[CitiesScreen.cacheKeyFor(city)] = weather;
      });

      // Fetch live air quality independently & evaluate notifications
      _fetchAirQuality(city);
      _evaluateWeatherNotifications(city, weather);
    } on WeatherServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _currentCity = city;
        _weatherStatus = HomeWeatherStatus.error;
        _errorMessage = e.message;
        _isRefreshing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _currentCity = city;
        _weatherStatus = HomeWeatherStatus.error;
        _errorMessage = 'Unable to load weather. Please try again.';
        _isRefreshing = false;
      });
    }
  }

  Future<void> _fetchAirQuality(CityModel city) async {
    setState(() {
      _isAqiLoading = true;
      _aqiErrorMessage = null;
    });

    try {
      final aq = await _airQualityService.fetchAirQuality(
        latitude: city.latitude,
        longitude: city.longitude,
      );
      if (!mounted) return;
      setState(() {
        _airQuality = aq;
        _isAqiLoading = false;
        _aqiErrorMessage = null;
      });
    } on AirQualityServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _airQuality = null;
        _isAqiLoading = false;
        _aqiErrorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _airQuality = null;
        _isAqiLoading = false;
        _aqiErrorMessage = 'Air quality data unavailable.';
      });
    }
  }

  Future<void> _refreshFavoriteCitiesWeather() async {
    for (final city in _favoriteCities) {
      final key = CitiesScreen.cacheKeyFor(city);
      if (_cityWeatherCache.containsKey(key)) continue;
      try {
        final weather = await _weatherService.fetchCurrentWeather(
          latitude: city.latitude,
          longitude: city.longitude,
        );
        if (!mounted) return;
        setState(() {
          _cityWeatherCache[key] = weather;
        });
      } catch (_) {
        // Ignore single favorite city fetch failure to keep other cities smooth.
      }
    }
  }

  Future<void> _forceRefreshAllCities() async {
    _handleRefresh();
    for (final city in _favoriteCities) {
      try {
        final weather = await _weatherService.fetchCurrentWeather(
          latitude: city.latitude,
          longitude: city.longitude,
        );
        if (!mounted) return;
        setState(() {
          _cityWeatherCache[CitiesScreen.cacheKeyFor(city)] = weather;
        });
      } catch (_) {}
    }
  }

  Future<void> _evaluateWeatherNotifications(
    CityModel city,
    WeatherModel weather,
  ) async {
    if (!_notificationsEnabled) return;

    if (_dailySummaryEnabled) {
      await _notificationService.scheduleDailySummary(
        time: _dailySummaryTime,
        city: city,
        weather: weather,
        useFahrenheit: _useFahrenheit,
      );
    }

    final generated = await _notificationService.evaluateForecastNotifications(
      city: city,
      weather: weather,
      useFahrenheit: _useFahrenheit,
      notificationsEnabled: _notificationsEnabled,
      rainRemindersEnabled: _rainRemindersEnabled,
      tempShiftAlertsEnabled: _tempShiftAlertsEnabled,
    );

    for (final entry in generated) {
      if (_notificationHistory.any((existing) => existing.id == entry.id)) {
        continue;
      }
      final updated =
          await widget.preferencesService.addNotificationHistoryItem(entry);
      if (!mounted) return;
      setState(() {
        _notificationHistory = updated;
      });
    }
  }

  void _handleRefresh() {
    final city = _currentCity;
    if (city == null || city.isCurrentLocation) {
      _loadWeatherFromCurrentLocation(showFullLoading: _currentWeather == null);
    } else {
      _loadWeatherForCity(city, showFullLoading: _currentWeather == null);
    }
  }

  Future<void> _handleCitySelected(CityModel city) async {
    final updatedRecents = await widget.preferencesService.addRecentCity(city);
    if (!mounted) return;
    setState(() {
      _recentCities = updatedRecents;
      _currentTabIndex = 0;
    });
    await _loadWeatherForCity(city);
  }

  Future<void> _handleAddFavorite(CityModel city) async {
    final updated = await widget.preferencesService.addFavoriteCity(city);
    if (!mounted) return;
    setState(() {
      _favoriteCities = updated;
    });
    _refreshFavoriteCitiesWeather();
  }

  Future<void> _handleRemoveFavorite(CityModel city) async {
    final updated = await widget.preferencesService.removeFavoriteCity(city);
    if (_defaultCity == city) {
      await widget.preferencesService.setDefaultCity(null);
      if (mounted) {
        setState(() {
          _defaultCity = null;
        });
      }
    }
    if (!mounted) return;
    setState(() {
      _favoriteCities = updated;
    });
  }

  Future<void> _handleSetDefaultCity(CityModel? city) async {
    await widget.preferencesService.setDefaultCity(city);
    if (!mounted) return;
    setState(() {
      _defaultCity = city;
    });
    if (city != null) {
      await _handleAddFavorite(city);
    }
  }

  Future<void> _handleUseCurrentLocation() async {
    await widget.preferencesService.setUseCurrentLocation(true);
    if (!mounted) return;
    setState(() {
      _useCurrentLocation = true;
      _currentTabIndex = 0;
    });
    await _loadWeatherFromCurrentLocation();
  }

  Future<void> _handleClearRecent() async {
    await widget.preferencesService.clearRecentCities();
    if (!mounted) return;
    setState(() {
      _recentCities = const [];
    });
  }

  Future<void> _handleUnitChanged(bool useFahrenheit) async {
    await widget.preferencesService.setUseFahrenheit(useFahrenheit);
    if (!mounted) return;
    setState(() {
      _useFahrenheit = useFahrenheit;
    });
  }

  Future<void> _handleThemeChanged(AppThemePreference mode) async {
    await widget.preferencesService.setThemeMode(mode);
    if (!mounted) return;
    setState(() {
      _themePreference = mode;
    });
  }

  Future<void> _handleAnimationsEnabledChanged(bool enabled) async {
    await widget.preferencesService.setAnimationsEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _animationsEnabled = enabled;
    });
  }

  Future<void> _handleReducedMotionChanged(bool reduced) async {
    await widget.preferencesService.setReducedMotion(reduced);
    if (!mounted) return;
    setState(() {
      _reducedMotion = reduced;
    });
  }

  Future<void> _handleLocationToggleChanged(bool enabled) async {
    await widget.preferencesService.setUseCurrentLocation(enabled);
    if (!mounted) return;
    setState(() {
      _useCurrentLocation = enabled;
    });
    if (enabled) {
      await _loadWeatherFromCurrentLocation(showFullLoading: false);
    }
  }

  Future<void> _handleAqiScaleChanged(AqiScale scale) async {
    await widget.preferencesService
        .setUseEuropeanAqi(scale == AqiScale.europeanAqi);
    if (!mounted) return;
    setState(() {
      _aqiScale = scale;
    });
  }

  Future<void> _handleRequestNotificationPermission() async {
    final granted = await _notificationService.requestPermission();
    if (!mounted) return;
    setState(() {
      _notificationPermission = granted
          ? NotificationPermissionState.granted
          : NotificationPermissionState.denied;
    });
  }

  Future<void> _handleNotificationsEnabledChanged(bool enabled) async {
    if (enabled) {
      final granted = await _notificationService.requestPermission();
      if (!mounted) return;
      setState(() {
        _notificationPermission = granted
            ? NotificationPermissionState.granted
            : NotificationPermissionState.denied;
      });
    } else {
      await _notificationService.cancelAll();
    }

    await widget.preferencesService.setNotificationsEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
    });
    if (enabled && _currentCity != null && _currentWeather != null) {
      await _evaluateWeatherNotifications(_currentCity!, _currentWeather!);
    }
  }

  Future<void> _handleRainRemindersChanged(bool enabled) async {
    await widget.preferencesService.setRainRemindersEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _rainRemindersEnabled = enabled;
    });
  }

  Future<void> _handleDailySummaryChanged(bool enabled) async {
    await widget.preferencesService.setDailySummaryEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _dailySummaryEnabled = enabled;
    });
    if (enabled && _notificationsEnabled) {
      await _notificationService.scheduleDailySummary(
        time: _dailySummaryTime,
        city: _currentCity,
        weather: _currentWeather,
        useFahrenheit: _useFahrenheit,
      );
    } else {
      await _notificationService.cancelDailySummary();
    }
  }

  Future<void> _handleTempShiftChanged(bool enabled) async {
    await widget.preferencesService.setTempShiftAlertsEnabled(enabled);
    if (!mounted) return;
    setState(() {
      _tempShiftAlertsEnabled = enabled;
    });
  }

  Future<void> _handleDailyTimeChanged(TimeOfDay time) async {
    await widget.preferencesService.setDailySummaryTime(time);
    if (!mounted) return;
    setState(() {
      _dailySummaryTime = time;
    });
    if (_notificationsEnabled && _dailySummaryEnabled) {
      await _notificationService.scheduleDailySummary(
        time: time,
        city: _currentCity,
        weather: _currentWeather,
        useFahrenheit: _useFahrenheit,
      );
    }
  }

  Future<void> _handleSendForecastSummaryNow() async {
    final city = _currentCity;
    final weather = _currentWeather;
    if (city == null || weather == null) return;
    final item = await _notificationService.sendForecastSummaryNow(
      city: city,
      weather: weather,
      useFahrenheit: _useFahrenheit,
    );
    final updated =
        await widget.preferencesService.addNotificationHistoryItem(item);
    if (!mounted) return;
    setState(() {
      _notificationHistory = updated;
    });
  }

  Future<void> _handleClearNotificationHistory() async {
    await widget.preferencesService.clearNotificationHistory();
    if (!mounted) return;
    setState(() {
      _notificationHistory = const [];
    });
  }

  void _openSearchScreen(BuildContext shellContext) {
    Navigator.of(shellContext).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          cityService: _cityService,
          recentCities: _recentCities,
          onCitySelected: _handleCitySelected,
          onUseCurrentLocation: _handleUseCurrentLocation,
          onClearRecent: _handleClearRecent,
        ),
      ),
    );
  }

  void _openDetailsScreen(BuildContext shellContext) {
    final weather = _currentWeather;
    final city = _currentCity;
    if (weather == null || city == null) return;
    Navigator.of(shellContext).push(
      MaterialPageRoute<void>(
        builder: (_) => WeatherDetailsScreen(
          city: city,
          weather: weather,
          useFahrenheit: _useFahrenheit,
          animationsEnabled: _animationsEnabled,
          reducedMotion: _reducedMotion,
        ),
      ),
    );
  }

  void _openAirQualityScreen(BuildContext shellContext) {
    final city = _currentCity;
    if (city == null) return;
    Navigator.of(shellContext).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setRouteState) => AirQualityScreen(
            city: city,
            weather: _currentWeather,
            airQuality: _airQuality,
            isLoading: _isAqiLoading,
            errorMessage: _aqiErrorMessage,
            selectedScale: _aqiScale,
            animationsEnabled: _animationsEnabled,
            reducedMotion: _reducedMotion,
            onScaleChanged: (scale) async {
              await _handleAqiScaleChanged(scale);
              setRouteState(() {});
            },
            onRetry: () async {
              await _fetchAirQuality(city);
              setRouteState(() {});
            },
          ),
        ),
      ),
    );
  }

  void _openInsightsScreen(BuildContext shellContext) {
    final weather = _currentWeather;
    final city = _currentCity;
    if (weather == null || city == null) return;
    Navigator.of(shellContext).push(
      MaterialPageRoute<void>(
        builder: (_) => InsightsScreen(
          city: city,
          weather: weather,
          airQuality: _airQuality,
          aqiScale: _aqiScale,
          useFahrenheit: _useFahrenheit,
          animationsEnabled: _animationsEnabled,
          reducedMotion: _reducedMotion,
          onOpenNotifications: () => _openNotificationsScreen(shellContext),
          onOpenAirQuality: () => _openAirQualityScreen(shellContext),
        ),
      ),
    );
  }

  void _openNotificationsScreen(BuildContext shellContext) {
    Navigator.of(shellContext).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setRouteState) => NotificationsScreen(
            permissionState: _notificationPermission,
            notificationsEnabled: _notificationsEnabled,
            rainRemindersEnabled: _rainRemindersEnabled,
            dailySummaryEnabled: _dailySummaryEnabled,
            tempShiftAlertsEnabled: _tempShiftAlertsEnabled,
            dailySummaryTime: _dailySummaryTime,
            history: _notificationHistory,
            city: _currentCity,
            weather: _currentWeather,
            animationsEnabled: _animationsEnabled,
            reducedMotion: _reducedMotion,
            onRequestPermission: () async {
              await _handleRequestNotificationPermission();
              setRouteState(() {});
            },
            onNotificationsEnabledChanged: (v) async {
              await _handleNotificationsEnabledChanged(v);
              setRouteState(() {});
            },
            onRainRemindersChanged: (v) async {
              await _handleRainRemindersChanged(v);
              setRouteState(() {});
            },
            onDailySummaryChanged: (v) async {
              await _handleDailySummaryChanged(v);
              setRouteState(() {});
            },
            onTempShiftChanged: (v) async {
              await _handleTempShiftChanged(v);
              setRouteState(() {});
            },
            onPickDailyTime: (t) async {
              await _handleDailyTimeChanged(t);
              setRouteState(() {});
            },
            onSendForecastSummaryNow: () async {
              await _handleSendForecastSummaryNow();
              setRouteState(() {});
            },
            onClearHistory: () async {
              await _handleClearNotificationHistory();
              setRouteState(() {});
            },
          ),
        ),
      ),
    );
  }

  void _openDefaultCityPicker(BuildContext shellContext) {
    final candidates = <CityModel>[
      ..._favoriteCities,
      for (final r in _recentCities)
        if (!_favoriteCities.contains(r)) r,
      if (_currentCity != null &&
          !_currentCity!.isCurrentLocation &&
          !_favoriteCities.contains(_currentCity!) &&
          !_recentCities.contains(_currentCity!))
        _currentCity!,
    ];

    showGlassBottomSheet<void>(
      context: shellContext,
      builder: (sheetContext) {
        final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final primaryText =
            isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
        final mutedText = isDark
            ? AppColors.darkSecondaryText
            : AppColors.lightSecondaryText;
        final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Default Startup City',
              style: Theme.of(sheetContext)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: primaryText),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose whether WeatherNow launches with GPS location or a saved city.',
              style: Theme.of(sheetContext)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: mutedText),
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: Icon(Icons.my_location_rounded, color: accent),
              title: Text(
                'Use Current GPS Location',
                style: TextStyle(color: primaryText),
              ),
              trailing: _defaultCity == null
                  ? Icon(Icons.check_circle_rounded, color: accent)
                  : null,
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await _handleSetDefaultCity(null);
              },
            ),
            for (final city in candidates.take(6))
              ListTile(
                leading: Icon(Icons.location_city_rounded, color: accent),
                title: Text(
                  city.displayName,
                  style: TextStyle(color: primaryText),
                ),
                trailing: _defaultCity == city
                    ? Icon(Icons.check_circle_rounded, color: accent)
                    : null,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await _handleSetDefaultCity(city);
                },
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: _themePreference.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Builder(
        builder: (shellContext) {
          final hasWeather =
              _weatherStatus == HomeWeatherStatus.loaded &&
              _currentWeather != null;
          final activeWeatherCode = _currentWeather?.weatherCode ?? 2;
          final activeIsDay = _currentWeather?.isDay ?? true;

          final scaffoldBody = Column(
            children: [
              WeatherTopBar(
                city: _currentCity,
                weatherCode: _currentWeather?.weatherCode,
                isDay: activeIsDay,
                isRefreshing: _isRefreshing,
                hasUnreadNotifications:
                    _notificationsEnabled && _notificationHistory.isNotEmpty,
                onCityTap: () {
                  setState(() {
                    _currentTabIndex = 2;
                  });
                },
                onSearchTap: () => _openSearchScreen(shellContext),
                onNotificationsTap: () => _openNotificationsScreen(shellContext),
                onRefreshTap: _handleRefresh,
                onDetailsTap:
                    hasWeather ? () => _openDetailsScreen(shellContext) : null,
              ),
              Expanded(
                child: IndexedStack(
                  index: _currentTabIndex,
                  children: [
                    HomeScreen(
                      status: _weatherStatus,
                      city: _currentCity,
                      weather: _currentWeather,
                      airQuality: _airQuality,
                      aqiScale: _aqiScale,
                      useFahrenheit: _useFahrenheit,
                      animationOverride: _animationPreviewOverride,
                      animationsEnabled: _animationsEnabled,
                      reducedMotion: _reducedMotion,
                      isActive: _currentTabIndex == 0,
                      errorMessage: _errorMessage,
                      isRefreshing: _isRefreshing,
                      onRefresh: _handleRefresh,
                      onEnableLocation: () => _loadWeatherFromCurrentLocation(),
                      onOpenAppSettings: () async {
                        await _locationService.openAppSettings();
                        await _loadWeatherFromCurrentLocation();
                      },
                      onOpenLocationSettings: () async {
                        await _locationService.openLocationSettings();
                        await _loadWeatherFromCurrentLocation();
                      },
                      onGoToSearch: () => _openSearchScreen(shellContext),
                      onOpenDetails: () => _openDetailsScreen(shellContext),
                      onOpenAirQuality: () =>
                          _openAirQualityScreen(shellContext),
                      onOpenInsights: () => _openInsightsScreen(shellContext),
                      onOpenHourlyForecast: () {
                        setState(() {
                          _forecastSection = ForecastSection.hourly;
                          _currentTabIndex = 1;
                        });
                      },
                      onOpenWeeklyForecast: () {
                        setState(() {
                          _forecastSection = ForecastSection.weekly;
                          _currentTabIndex = 1;
                        });
                      },
                      onResetAnimationPreview: () {
                        setState(() {
                          _animationPreviewOverride = null;
                        });
                      },
                    ),
                    ForecastScreen(
                      status: _weatherStatus,
                      city: _currentCity,
                      weather: _currentWeather,
                      useFahrenheit: _useFahrenheit,
                      reducedMotion: _reducedMotion,
                      errorMessage: _errorMessage,
                      selectedSection: _forecastSection,
                      onSectionChanged: (section) {
                        setState(() {
                          _forecastSection = section;
                        });
                      },
                      onRefresh: _handleRefresh,
                      onGoToSearch: () => _openSearchScreen(shellContext),
                    ),
                    CitiesScreen(
                      cityService: _cityService,
                      activeCity: _currentCity,
                      defaultCity: _defaultCity,
                      favoriteCities: _favoriteCities,
                      cityWeatherCache: _cityWeatherCache,
                      useFahrenheit: _useFahrenheit,
                      onSelectCity: _handleCitySelected,
                      onAddFavorite: _handleAddFavorite,
                      onRemoveFavorite: _handleRemoveFavorite,
                      onSetDefaultCity: _handleSetDefaultCity,
                      onUseCurrentLocation: _handleUseCurrentLocation,
                      onRefreshAll: _forceRefreshAllCities,
                    ),
                    SettingsScreen(
                      useFahrenheit: _useFahrenheit,
                      themePreference: _themePreference,
                      animationsEnabled: _animationsEnabled,
                      reducedMotion: _reducedMotion,
                      notificationsEnabled: _notificationsEnabled,
                      useCurrentLocation: _useCurrentLocation,
                      defaultCity: _defaultCity,
                      activeCity: _currentCity,
                      locationService: _locationService,
                      animationPreview: _animationPreviewOverride,
                      onUnitChanged: _handleUnitChanged,
                      onThemeChanged: _handleThemeChanged,
                      onAnimationsEnabledChanged:
                          _handleAnimationsEnabledChanged,
                      onReducedMotionChanged: _handleReducedMotionChanged,
                      onNotificationsEnabledChanged:
                          _handleNotificationsEnabledChanged,
                      onLocationToggleChanged: _handleLocationToggleChanged,
                      onAnimationPreviewChanged: (type) {
                        setState(() {
                          _animationPreviewOverride = type;
                        });
                      },
                      onPreviewOnHome: () {
                        setState(() {
                          _currentTabIndex = 0;
                        });
                      },
                      onOpenNotifications: () =>
                          _openNotificationsScreen(shellContext),
                      onSelectDefaultCity: () =>
                          _openDefaultCityPicker(shellContext),
                    ),
                  ],
                ),
              ),
            ],
          );

          return Scaffold(
            extendBody: true,
            body: AnimatedWeatherBackground(
              weatherCode: activeWeatherCode,
              isDay: activeIsDay,
              windSpeedKmh: _currentWeather?.windSpeedKmh,
              previewOverride: _animationPreviewOverride,
              animationsEnabled:
                  _animationsEnabled && (hasWeather || _animationPreviewOverride != null),
              reducedMotion: _reducedMotion,
              isActive: _currentTabIndex != 3 || _animationPreviewOverride != null,
              child: SafeArea(
                bottom: false,
                child: scaffoldBody,
              ),
            ),
            bottomNavigationBar: GlassNavigationBar(
              currentIndex: _currentTabIndex,
              onTap: (index) {
                setState(() {
                  _currentTabIndex = index;
                });
              },
            ),
          );
        },
      ),
    );
  }
}
