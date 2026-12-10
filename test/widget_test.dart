import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:weathernow/animations/weather_background.dart';
import 'package:weathernow/main.dart';
import 'package:weathernow/models/air_quality_model.dart';
import 'package:weathernow/models/city_model.dart';
import 'package:weathernow/models/notification_item.dart';
import 'package:weathernow/models/weather_model.dart';
import 'package:weathernow/screens/air_quality_screen.dart';
import 'package:weathernow/screens/insights_screen.dart';
import 'package:weathernow/screens/notifications_screen.dart';
import 'package:weathernow/screens/weather_details_screen.dart';
import 'package:weathernow/services/air_quality_service.dart';
import 'package:weathernow/services/city_service.dart';
import 'package:weathernow/services/location_service.dart';
import 'package:weathernow/services/notification_service.dart';
import 'package:weathernow/services/preferences_service.dart';
import 'package:weathernow/services/weather_insights_service.dart';
import 'package:weathernow/services/weather_service.dart';
import 'package:weathernow/utils/constants.dart';
import 'package:weathernow/utils/weather_background_helper.dart';
import 'package:weathernow/utils/weather_code_helper.dart';
import 'package:weathernow/widgets/animated_weather_background.dart';
import 'package:weathernow/widgets/weather_animation_widget.dart';

class _FakeLocationService extends LocationService {
  final LocationResult result;

  _FakeLocationService(this.result);

  @override
  Future<LocationResult> getCurrentLocation({
    bool requestPermissionIfDenied = true,
  }) async {
    return result;
  }

  @override
  Future<String> getPermissionLabel() async => 'Allowed';

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _FakeNotificationService extends NotificationService {
  NotificationPermissionState permissionState;
  bool requestGrantResult;
  bool scheduledDaily = false;
  bool cancelledAll = false;

  _FakeNotificationService({
    this.permissionState = NotificationPermissionState.denied,
    this.requestGrantResult = true,
  });

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionState> checkPermission() async =>
      permissionState;

  @override
  Future<bool> requestPermission() async {
    permissionState = requestGrantResult
        ? NotificationPermissionState.granted
        : NotificationPermissionState.denied;
    return requestGrantResult;
  }

  @override
  Future<void> scheduleDailySummary({
    required TimeOfDay time,
    CityModel? city,
    WeatherModel? weather,
    required bool useFahrenheit,
  }) async {
    scheduledDaily = true;
  }

  @override
  Future<void> cancelDailySummary() async {}

  @override
  Future<void> cancelAll() async {
    cancelledAll = true;
  }
}

Map<String, dynamic> _buildFullOpenMeteoPayload({
  int weatherCode = 2,
  int isDay = 1,
  double currentTemp = 29.0,
  bool includeVisibility = true,
  bool includePressure = true,
  int rainPct = 15,
}) {
  final hourlyTimes = List<String>.generate(30, (i) {
    final dt = DateTime(2026, 12, 3, 10).add(Duration(hours: i));
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    return '$y-$m-${d}T$h:00';
  });

  final dailyTimes = List<String>.generate(7, (i) {
    final dt = DateTime(2026, 12, 3).add(Duration(days: i));
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  });

  return {
    'current': {
      'time': '2026-12-03T12:00',
      'temperature_2m': currentTemp,
      'relative_humidity_2m': 72,
      'apparent_temperature': 32.0,
      'weather_code': weatherCode,
      'wind_speed_10m': 14.0,
      'wind_direction_10m': 112.0,
      if (includePressure) 'surface_pressure': 1012.4,
      'is_day': isDay,
    },
    'hourly': {
      'time': hourlyTimes,
      'temperature_2m':
          List<double>.generate(30, (i) => 26.0 + (i % 7).toDouble()),
      'relative_humidity_2m': List<int>.generate(30, (i) => 65 + (i % 15)),
      'dew_point_2m': List<double>.generate(30, (_) => 23.0),
      'precipitation_probability':
          List<int>.generate(30, (i) => i == 2 ? rainPct : (i * 5) % 80),
      'precipitation': List<double>.generate(30, (_) => 0.2),
      'weather_code': List<int>.generate(30, (i) => i % 2 == 0 ? 0 : 2),
      'uv_index': List<double>.generate(30, (i) => 6.0 - (i % 4) * 0.5),
      'wind_speed_10m': List<double>.generate(30, (_) => 14.0),
      'wind_direction_10m': List<double>.generate(30, (_) => 112.0),
      if (includeVisibility)
        'visibility': List<double>.generate(30, (_) => 14300.0),
    },
    'daily': {
      'time': dailyTimes,
      'weather_code': [2, 0, 61, 95, 3, 1, 0],
      'temperature_2m_max': [32.0, 33.0, 29.0, 28.0, 30.0, 31.0, 32.0],
      'temperature_2m_min': [25.0, 26.0, 24.0, 23.0, 24.0, 25.0, 25.0],
      'sunrise': dailyTimes.map((d) => '${d}T05:58').toList(),
      'sunset': dailyTimes.map((d) => '${d}T17:46').toList(),
      'uv_index_max': [6.5, 7.2, 4.1, 3.0, 5.5, 6.8, 7.0],
      'precipitation_probability_max': [15, 5, 65, 80, 30, 10, 0],
      'wind_speed_10m_max': [18.0, 22.0, 26.0, 34.0, 19.0, 14.0, 12.0],
    },
  };
}

Map<String, dynamic> _buildAirQualityPayload({
  int usAqi = 42,
  int euAqi = 28,
}) {
  return {
    'current_units': {
      'us_aqi': 'USAQI',
      'european_aqi': 'EAQI',
      'pm2_5': 'μg/m³',
      'pm10': 'μg/m³',
      'carbon_monoxide': 'μg/m³',
      'nitrogen_dioxide': 'μg/m³',
      'ozone': 'μg/m³',
    },
    'current': {
      'time': '2026-12-03T12:00',
      'us_aqi': usAqi,
      'european_aqi': euAqi,
      'pm2_5': 10.4,
      'pm10': 18.2,
      'carbon_monoxide': 175.0,
      'nitrogen_dioxide': 12.0,
      'ozone': 38.0,
    },
  };
}

void main() {
  group('AppConstants temperature conversion & Level 3 helpers', () {
    test('converts Celsius to Fahrenheit and formats metrics accurately', () {
      expect(AppConstants.celsiusToFahrenheit(0), 32);
      expect(AppConstants.celsiusToFahrenheit(25), 77);
      expect(AppConstants.celsiusToFahrenheit(100), 212);

      expect(
        AppConstants.formatTemperature(29.4, useFahrenheit: false),
        '29°C',
      );
      expect(
        AppConstants.formatTemperature(29.0, useFahrenheit: true),
        '84°F',
      );
      expect(
        AppConstants.formatTemperatureDelta(3.0, useFahrenheit: false),
        '+3°C',
      );
      expect(AppConstants.windCompassDirection(112), 'ESE');
      expect(AppConstants.windCompassDirection(0), 'N');
      expect(AppConstants.formatVisibilityKm(14300), '14 km');
      expect(AppConstants.formatVisibilityKm(4500), '4.5 km');
      expect(AppConstants.pressureCategoryLabel(1012), 'Steady');
      expect(AppConstants.uvCategoryLabel(6.2), 'High');
    });
  });

  group('WeatherCodeHelper & WeatherBackgroundHelper', () {
    test('maps documented WMO weather codes and visual categories', () {
      expect(WeatherCodeHelper.fromCode(0).label, 'Clear sky');
      expect(WeatherCodeHelper.fromCode(2).label, 'Partly cloudy');
      expect(WeatherCodeHelper.fromCode(3).label, 'Overcast');
      expect(WeatherCodeHelper.fromCode(61).label, 'Rain');
      expect(WeatherCodeHelper.fromCode(71).label, 'Snow');
      expect(WeatherCodeHelper.fromCode(95).label, 'Thunderstorm');
      expect(WeatherCodeHelper.fromCode(999).label, 'Weather unavailable');

      expect(
        WeatherCodeHelper.visualTypeFor(0, isDay: true),
        WeatherVisualType.sunny,
      );
      expect(
        WeatherCodeHelper.visualTypeFor(0, isDay: false),
        WeatherVisualType.night,
      );
      expect(
        WeatherCodeHelper.visualTypeFor(61, isDay: true),
        WeatherVisualType.rainy,
      );
      expect(
        WeatherCodeHelper.visualTypeFor(95, isDay: false),
        WeatherVisualType.thunderstorm,
      );
      expect(
        WeatherCodeHelper.visualTypeFor(71, isDay: true),
        WeatherVisualType.snowy,
      );

      final sunnyBg = WeatherBackgroundHelper.fromWeather(
        weatherCode: 0,
        isDay: true,
        brightness: Brightness.light,
      );
      final nightBg = WeatherBackgroundHelper.fromWeather(
        weatherCode: 0,
        isDay: false,
        brightness: Brightness.dark,
      );
      expect(sunnyBg.gradientColors.length, greaterThanOrEqualTo(2));
      expect(nightBg.gradientColors, isNot(equals(sunnyBg.gradientColors)));
    });
  });

  group('WeatherModel & WeatherService (Level 3)', () {
    test('parses current, wind direction, pressure, dew point, 24h & 7-day', () {
      final model = WeatherModel.fromJson(_buildFullOpenMeteoPayload());

      expect(model.temperatureCelsius, 29.0);
      expect(model.relativeHumidity, 72);
      expect(model.apparentTemperatureCelsius, 32.0);
      expect(model.weatherCode, 2);
      expect(model.isDay, isTrue);
      expect(model.windSpeedKmh, 14.0);
      expect(model.windDirectionDegrees, 112.0);
      expect(model.windDirectionCompass, 'ESE');
      expect(model.surfacePressureHpa, 1012.4);
      expect(model.currentDewPointCelsius, 23.0);
      expect(model.maxTemperatureCelsius, 32.0);
      expect(model.minTemperatureCelsius, 25.0);
      expect(model.dailyForecast, hasLength(7));
      expect(model.next24Hours, hasLength(24));
      expect(model.next24Hours.first.time.hour, 12);
      expect(model.currentUvIndex, 5.0);
      expect(model.currentVisibilityMeters, 14300.0);
      expect(model.todaySunrise?.hour, 5);
      expect(model.todaySunset?.hour, 17);
    });

    test('handles missing optional visibility & pressure and invalid JSON', () {
      final model = WeatherModel.fromJson(
        _buildFullOpenMeteoPayload(
          includeVisibility: false,
          includePressure: false,
        ),
      );
      expect(model.currentVisibilityMeters, isNull);
      expect(model.surfacePressureHpa, isNull);

      expect(
        () => WeatherModel.fromJson({'current': {'temperature_2m': 25}}),
        throwsFormatException,
      );
    });

    test('WeatherService sends Level 3 Forecast API parameters', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode(_buildFullOpenMeteoPayload()),
          200,
        );
      });

      final service = WeatherService(client: client);
      final weather = await service.fetchCurrentWeather(
        latitude: 11.94,
        longitude: 79.81,
      );

      expect(requestedUri.host, AppConstants.weatherBaseUrl);
      expect(requestedUri.path, AppConstants.weatherForecastPath);
      expect(
        requestedUri.queryParameters['current'],
        contains('wind_direction_10m'),
      );
      expect(
        requestedUri.queryParameters['current'],
        contains('surface_pressure'),
      );
      expect(
        requestedUri.queryParameters['hourly'],
        contains('dew_point_2m'),
      );
      expect(requestedUri.queryParameters['forecast_days'], '7');
      expect(weather.dailyForecast, hasLength(7));
    });

    test('WeatherService throws friendly exception on HTTP error', () async {
      final client = MockClient(
        (_) async => http.Response('Server Error', 500),
      );
      final service = WeatherService(client: client);
      expect(
        () => service.fetchCurrentWeather(latitude: 11.94, longitude: 79.81),
        throwsA(isA<WeatherServiceException>()),
      );
    });
  });

  group('AirQualityModel & AirQualityService', () {
    test('parses US AQI, European AQI, pollutants & keeps scales separate', () {
      final aq = AirQualityModel.fromJson(_buildAirQualityPayload(
        usAqi: 42,
        euAqi: 28,
      ));

      expect(aq.usAqi, 42);
      expect(aq.europeanAqi, 28);
      expect(aq.valueForScale(AqiScale.usAqi), 42);
      expect(aq.valueForScale(AqiScale.europeanAqi), 28);
      expect(aq.categoryForScale(AqiScale.usAqi).label, 'Good');
      expect(aq.categoryForScale(AqiScale.europeanAqi).label, 'Fair');
      expect(aq.pm25, 10.4);
      expect(aq.pm10, 18.2);
      expect(aq.carbonMonoxide, 175.0);
      expect(aq.nitrogenDioxide, 12.0);
      expect(aq.ozone, 38.0);
      expect(aq.coUnit, 'μg/m³');
    });

    test('AirQualityService fetches /v1/air-quality & handles errors cleanly',
        () async {
      late Uri requestedUri;
      final okClient = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode(_buildAirQualityPayload()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final service = AirQualityService(client: okClient);
      final aq = await service.fetchAirQuality(
        latitude: 11.94,
        longitude: 79.81,
      );
      expect(requestedUri.host, AppConstants.airQualityBaseUrl);
      expect(requestedUri.path, AppConstants.airQualityPath);
      expect(aq.usAqi, 42);

      final failService = AirQualityService(
        client: MockClient((_) async => http.Response('unavailable', 503)),
      );
      expect(
        () => failService.fetchAirQuality(latitude: 11.94, longitude: 79.81),
        throwsA(isA<AirQualityServiceException>()),
      );

      expect(
        () => AirQualityModel.fromJson({'current': {}}),
        throwsFormatException,
      );
    });
  });

  group('CityService, PreferencesService, Insights & Notifications', () {
    test('CityService parses search results and handles empty matches',
        () async {
      final client = MockClient((request) async {
        if (request.url.queryParameters['name'] == 'Puducherry') {
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'name': 'Puducherry',
                  'admin1': 'Puducherry',
                  'country': 'India',
                  'latitude': 11.9338,
                  'longitude': 79.8298,
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      });

      final service = CityService(client: client);
      final found = await service.searchCities('Puducherry');
      expect(found, hasLength(1));
      expect(found.first.name, 'Puducherry');

      final empty = await service.searchCities('NoRealCityHere');
      expect(empty, isEmpty);
    });

    test('PreferencesService persists favorites, default city & notifications',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      const city = CityModel(
        name: 'Chennai',
        admin1: 'Tamil Nadu',
        country: 'India',
        latitude: 13.08,
        longitude: 80.27,
      );

      await prefs.addFavoriteCity(city);
      await prefs.setDefaultCity(city);
      await prefs.setNotificationsEnabled(true);
      await prefs.setDailySummaryTime(const TimeOfDay(hour: 8, minute: 30));
      await prefs.addNotificationHistoryItem(
        WeatherNotificationItem(
          id: 'n1',
          category: 'PRECIPITATION',
          title: 'Rain expected',
          body: 'Carry an umbrella',
          timestamp: DateTime(2026, 12, 3, 8, 0),
        ),
      );

      final reloaded = await PreferencesService.create();
      expect(reloaded.getFavoriteCities().first.name, 'Chennai');
      expect(reloaded.getDefaultCity()?.name, 'Chennai');
      expect(reloaded.notificationsEnabled, isTrue);
      expect(reloaded.dailySummaryTime.hour, 8);
      expect(reloaded.dailySummaryTime.minute, 30);
      expect(reloaded.getNotificationHistory(), hasLength(1));

      await reloaded.removeFavoriteCity(city);
      expect(reloaded.getFavoriteCities(), isEmpty);
    });

    test('WeatherInsightsService applies transparent rules to real API data',
        () {
      const city = CityModel(
        name: 'Puducherry',
        country: 'India',
        latitude: 11.93,
        longitude: 79.83,
      );
      final weather = WeatherModel.fromJson(
        _buildFullOpenMeteoPayload(rainPct: 75),
      );
      final aq = AirQualityModel.fromJson(
        _buildAirQualityPayload(usAqi: 175, euAqi: 85),
      );

      final insights = const WeatherInsightsService().generate(
        city: city,
        weather: weather,
        airQuality: aq,
        aqiScale: AqiScale.usAqi,
        useFahrenheit: false,
      );

      expect(insights.rainHeadline, contains('High rain chance'));
      expect(insights.rainDetail.toLowerCase(), contains('umbrella'));
      expect(insights.uvDetail.toLowerCase(), contains('sun protection'));
      expect(insights.aqiCategory, 'Unhealthy');
      expect(insights.activityWindows, isNotEmpty);

      final noAqInsights = const WeatherInsightsService().generate(
        city: city,
        weather: weather,
        airQuality: null,
        useFahrenheit: false,
      );
      expect(noAqInsights.aqiCategory, 'Unavailable');
    });

    test('NotificationService requests permission & creates forecast alerts',
        () async {
      final notif = _FakeNotificationService(
        permissionState: NotificationPermissionState.denied,
        requestGrantResult: true,
      );
      expect(await notif.checkPermission(), NotificationPermissionState.denied);
      expect(await notif.requestPermission(), isTrue);
      expect(
        await notif.checkPermission(),
        NotificationPermissionState.granted,
      );

      const city = CityModel(
        name: 'Puducherry',
        country: 'India',
        latitude: 11.93,
        longitude: 79.83,
      );
      final rainyWeather = WeatherModel.fromJson(
        _buildFullOpenMeteoPayload(rainPct: 80),
      );

      final entries = await notif.evaluateForecastNotifications(
        city: city,
        weather: rainyWeather,
        useFahrenheit: false,
        notificationsEnabled: true,
        rainRemindersEnabled: true,
        tempShiftAlertsEnabled: true,
        deliverToSystemTray: false,
      );
      expect(entries.any((e) => e.category == 'PRECIPITATION'), isTrue);
    });
  });

  group('WeatherAnimationWidget & WeatherBackground (10 environments)', () {
    test('detects all 10 WeatherAnimationType categories deterministically', () {
      expect(
        WeatherAnimationDetector.detect(weatherCode: 0, isDay: true),
        WeatherAnimationType.sunny,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 2, isDay: true),
        WeatherAnimationType.partlyCloudy,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 3, isDay: true),
        WeatherAnimationType.cloudy,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 61, isDay: true),
        WeatherAnimationType.rain,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 65, isDay: true),
        WeatherAnimationType.heavyRain,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 95, isDay: true),
        WeatherAnimationType.thunderstorm,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 73, isDay: true),
        WeatherAnimationType.snow,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 45, isDay: true),
        WeatherAnimationType.fog,
      );
      expect(
        WeatherAnimationDetector.detect(weatherCode: 0, isDay: false),
        WeatherAnimationType.clearNight,
      );
      expect(
        WeatherAnimationDetector.detect(
          weatherCode: 2,
          isDay: true,
          windSpeedKmh: 36.0,
        ),
        WeatherAnimationType.windy,
      );
    });

    testWidgets('renders all 10 WeatherBackground types and honors reduced motion',
        (tester) async {
      for (final type in WeatherAnimationType.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: WeatherBackground(
              weatherCode: 0,
              isDay: true,
              previewOverride: type,
              animationsEnabled: true,
              reducedMotion: false,
              child: const SizedBox.expand(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.byType(WeatherBackground), findsOneWidget);
      }

      for (final (code, isDay) in [
        (0, true),
        (61, true),
        (95, true),
        (71, true),
        (0, false),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: AnimatedWeatherBackground(
              weatherCode: code,
              isDay: isDay,
              animationsEnabled: true,
              reducedMotion: false,
              child: Center(
                child: WeatherAnimationWidget(
                  weatherCode: code,
                  isDay: isDay,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 160));
        expect(find.byType(WeatherAnimationWidget), findsOneWidget);
      }

      await tester.pumpWidget(
        const MaterialApp(
          home: AnimatedWeatherBackground(
            weatherCode: 0,
            isDay: true,
            animationsEnabled: true,
            reducedMotion: true,
            child: Center(
              child: WeatherAnimationWidget(
                weatherCode: 0,
                isDay: true,
                reducedMotion: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(WeatherAnimationWidget), findsOneWidget);
    });
  });

  group('WeatherNowApp Level 3 Liquid Glass integration tests', () {
    testWidgets(
        'navigates Home, Details, AQI, Insights, Forecast, My Cities, Notifications & Settings',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.prefAnimationsEnabled: false,
        AppConstants.prefThemeMode: 'dark',
      });
      final prefs = await PreferencesService.create();

      final weatherClient = MockClient(
        (_) async => http.Response(
          jsonEncode(_buildFullOpenMeteoPayload()),
          200,
        ),
      );
      final aqClient = MockClient(
        (_) async => http.Response(
          jsonEncode(_buildAirQualityPayload()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      final cityClient = MockClient((request) async {
        if (request.url.queryParameters['name'] == 'Chennai') {
          return http.Response(
            jsonEncode({
              'results': [
                {
                  'name': 'Chennai',
                  'admin1': 'Tamil Nadu',
                  'country': 'India',
                  'latitude': 13.0827,
                  'longitude': 80.2707,
                },
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'results': []}), 200);
      });

      await tester.pumpWidget(
        WeatherNowApp(
          preferencesService: prefs,
          weatherService: WeatherService(client: weatherClient),
          airQualityService: AirQualityService(client: aqClient),
          cityService: CityService(client: cityClient),
          notificationService: _FakeNotificationService(),
          locationService: _FakeLocationService(
            const LocationResult(
              status: LocationStatus.success,
              latitude: 11.94,
              longitude: 79.81,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Home Dashboard (includes Visibility, 24h & 7-day forecast, Air Quality)
      expect(find.text('WeatherNow'), findsOneWidget);
      expect(find.text('29'), findsOneWidget);
      expect(find.text('Partly cloudy'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('14 km/h'), findsOneWidget);
      expect(find.text('14 km'), findsOneWidget);
      expect(find.text('7-DAY FORECAST'), findsOneWidget);
      expect(find.text('AQI 42 • Good'), findsOneWidget);

      // 2. Open Weather Details
      await tester.ensureVisible(find.text('Weather Details'));
      await tester.tap(find.text('Weather Details'));
      await tester.pumpAndSettle();
      expect(find.byType(WeatherDetailsScreen), findsOneWidget);
      expect(find.text('WIND SPEED & DIRECTION'), findsOneWidget);
      expect(find.text('VISIBILITY'), findsOneWidget);
      expect(find.text('BAROMETRIC PRESSURE'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 3. Open Air Quality Dashboard
      await tester.ensureVisible(find.text('Air Quality'));
      await tester.tap(find.text('Air Quality'));
      await tester.pumpAndSettle();
      expect(find.byType(AirQualityScreen), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      await tester.tap(find.text('European AQI'));
      await tester.pumpAndSettle();
      expect(find.text('28'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 4. Open Weather Insights
      await tester.ensureVisible(find.text('Weather Insights'));
      await tester.tap(find.text('Weather Insights'));
      await tester.pumpAndSettle();
      expect(find.byType(InsightsScreen), findsOneWidget);
      expect(find.text("TODAY'S WEATHER SUMMARY"), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 5. Open Notifications Center from top bell
      await tester.tap(find.byTooltip('Weather notifications'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text('Allow Notifications'), findsOneWidget);
      await tester.tap(find.text('Allow Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Allow Notifications'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 6. Switch to Forecast tab (Hourly fl_chart -> 7-Day expandable)
      await tester.tap(find.text('Forecast'));
      await tester.pumpAndSettle();
      expect(find.text('Temperature Curve'), findsOneWidget);
      expect(find.text('Rain Probability'), findsOneWidget);

      await tester.tap(find.text('7-Day'));
      await tester.pumpAndSettle();
      expect(find.text('7-Day Forecast'), findsOneWidget);
      expect(find.text('7-Day Temperature Overview'), findsOneWidget);

      // 7. Switch to My Cities tab, search Chennai & add to favorites
      await tester.tap(find.text('My Cities'));
      await tester.pumpAndSettle();
      expect(find.text('No saved cities yet'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Chennai');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Tamil Nadu, India'), findsOneWidget);
      await tester.tap(find.byTooltip('Add to My Cities'));
      await tester.pumpAndSettle();
      expect(prefs.getFavoriteCities().first.name, 'Chennai');

      // 8. Switch to Settings tab, toggle °F & test Animation Preview selector
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('°F'));
      await tester.pumpAndSettle();
      expect(prefs.useFahrenheit, isTrue);

      await tester.ensureVisible(find.text('Thunderstorm'));
      await tester.tap(find.text('Thunderstorm'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Previewing Thunderstorm'), findsOneWidget);

      await tester.ensureVisible(find.text('View Home'));
      await tester.tap(find.text('View Home'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.text('Previewing "Thunderstorm" background'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Reset'));
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(
        find.text('Previewing "Thunderstorm" background'),
        findsNothing,
      );
      expect(find.text('84'), findsOneWidget);
    });

    testWidgets('shows location permission prompt when GPS denied',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      await tester.pumpWidget(
        WeatherNowApp(
          preferencesService: prefs,
          weatherService: WeatherService(
            client: MockClient((_) async => http.Response('{}', 500)),
          ),
          airQualityService: AirQualityService(
            client: MockClient((_) async => http.Response('{}', 500)),
          ),
          cityService: CityService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          notificationService: _FakeNotificationService(),
          locationService: _FakeLocationService(
            const LocationResult(status: LocationStatus.permissionDenied),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Enable Your Location'), findsOneWidget);
      expect(find.text('Search City Instead'), findsOneWidget);
    });

    testWidgets('shows network error state when weather API fails',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      await tester.pumpWidget(
        WeatherNowApp(
          preferencesService: prefs,
          weatherService: WeatherService(
            client: MockClient((_) async => http.Response('Error', 503)),
          ),
          airQualityService: AirQualityService(
            client: MockClient((_) async => http.Response('{}', 503)),
          ),
          cityService: CityService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
          notificationService: _FakeNotificationService(),
          locationService: _FakeLocationService(
            const LocationResult(
              status: LocationStatus.success,
              latitude: 11.94,
              longitude: 79.81,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Unable to load weather.'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });
  });
}
