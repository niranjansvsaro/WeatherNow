import 'package:flutter/material.dart';

import 'models/city_model.dart';
import 'models/weather_model.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'services/city_service.dart';
import 'services/location_service.dart';
import 'services/preferences_service.dart';
import 'services/weather_service.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'widgets/weather_header.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesService.create();
  runApp(WeatherNowApp(preferencesService: prefs));
}

/// Root widget for the WeatherNow application.
class WeatherNowApp extends StatefulWidget {
  final PreferencesService preferencesService;
  final WeatherService? weatherService;
  final CityService? cityService;
  final LocationService? locationService;

  const WeatherNowApp({
    super.key,
    required this.preferencesService,
    this.weatherService,
    this.cityService,
    this.locationService,
  });

  @override
  State<WeatherNowApp> createState() => _WeatherNowAppState();
}

class _WeatherNowAppState extends State<WeatherNowApp> {
  late final WeatherService _weatherService;
  late final CityService _cityService;
  late final LocationService _locationService;

  late bool _useFahrenheit;
  late bool _isDarkMode;
  late bool _useCurrentLocation;
  late List<CityModel> _recentCities;

  int _currentTabIndex = 0;
  HomeWeatherStatus _weatherStatus = HomeWeatherStatus.loading;
  CityModel? _currentCity;
  WeatherModel? _currentWeather;
  String? _errorMessage;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _weatherService = widget.weatherService ?? WeatherService();
    _cityService = widget.cityService ?? CityService();
    _locationService = widget.locationService ?? LocationService();

    _useFahrenheit = widget.preferencesService.useFahrenheit;
    _isDarkMode = widget.preferencesService.isDarkMode;
    _useCurrentLocation = widget.preferencesService.useCurrentLocation;
    _recentCities = widget.preferencesService.getRecentCities();
    _currentCity = widget.preferencesService.getSelectedCity();

    _initializeWeather();
  }

  @override
  void dispose() {
    if (widget.weatherService == null) {
      _weatherService.dispose();
    }
    if (widget.cityService == null) {
      _cityService.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeWeather() async {
    final savedCity = _currentCity;
    if (savedCity != null && !savedCity.isCurrentLocation) {
      await _loadWeatherForCity(savedCity);
      return;
    }

    if (_useCurrentLocation) {
      await _loadWeatherFromCurrentLocation();
    } else if (savedCity != null) {
      await _loadWeatherForCity(savedCity);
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
      });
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

  Future<void> _handleThemeChanged(bool isDark) async {
    await widget.preferencesService.setIsDarkMode(isDark);
    if (!mounted) return;
    setState(() {
      _isDarkMode = isDark;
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(
        appBar: const WeatherTopBar(),
        body: SafeArea(
          child: IndexedStack(
            index: _currentTabIndex,
            children: [
              HomeScreen(
                status: _weatherStatus,
                city: _currentCity,
                weather: _currentWeather,
                useFahrenheit: _useFahrenheit,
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
                onGoToSearch: () {
                  setState(() {
                    _currentTabIndex = 1;
                  });
                },
              ),
              SearchScreen(
                cityService: _cityService,
                recentCities: _recentCities,
                onCitySelected: _handleCitySelected,
                onUseCurrentLocation: _handleUseCurrentLocation,
                onClearRecent: _handleClearRecent,
              ),
              SettingsScreen(
                useFahrenheit: _useFahrenheit,
                isDarkMode: _isDarkMode,
                useCurrentLocation: _useCurrentLocation,
                locationService: _locationService,
                onUnitChanged: _handleUnitChanged,
                onThemeChanged: _handleThemeChanged,
                onLocationToggleChanged: _handleLocationToggleChanged,
              ),
            ],
          ),
        ),
        bottomNavigationBar: _WeatherBottomNav(
          currentIndex: _currentTabIndex,
          onTap: (index) {
            setState(() {
              _currentTabIndex = index;
            });
          },
        ),
      ),
    );
  }
}

/// Three-tab bottom navigation bar matching Stitch's blue pill selection style.
class _WeatherBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _WeatherBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkSurfaceLow : AppColors.lightBackground;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final activeColor = isDark ? AppColors.darkPrimary : AppColors.primaryDeep;
    final activeBg = isDark
        ? AppColors.darkPrimary.withValues(alpha: 0.18)
        : AppColors.lightPrimaryFixed.withValues(alpha: 0.5);
    final inactiveColor =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.cloud_rounded,
                label: 'Weather',
                selected: currentIndex == 0,
                activeColor: activeColor,
                activeBg: activeBg,
                inactiveColor: inactiveColor,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.search_rounded,
                label: 'Search',
                selected: currentIndex == 1,
                activeColor: activeColor,
                activeBg: activeBg,
                inactiveColor: inactiveColor,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.settings_rounded,
                label: 'Settings',
                selected: currentIndex == 2,
                activeColor: activeColor,
                activeBg: activeBg,
                inactiveColor: inactiveColor,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final Color activeBg;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.activeBg,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 78,
        height: 58,
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
