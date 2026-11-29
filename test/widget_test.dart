import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:weathernow/main.dart';
import 'package:weathernow/models/city_model.dart';
import 'package:weathernow/models/weather_model.dart';
import 'package:weathernow/services/city_service.dart';
import 'package:weathernow/services/location_service.dart';
import 'package:weathernow/services/preferences_service.dart';
import 'package:weathernow/services/weather_service.dart';
import 'package:weathernow/utils/constants.dart';
import 'package:weathernow/utils/weather_code_helper.dart';

class _FakeLocationService extends LocationService {
  final LocationResult result;
  final String permissionLabel;

  _FakeLocationService(
    this.result, {
    this.permissionLabel = 'Allowed',
  });

  @override
  Future<LocationResult> getCurrentLocation({
    bool requestPermissionIfDenied = true,
  }) async {
    return result;
  }

  @override
  Future<String> getPermissionLabel() async => permissionLabel;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

void main() {
  group('AppConstants temperature conversion', () {
    test('converts Celsius to Fahrenheit accurately', () {
      expect(AppConstants.celsiusToFahrenheit(0), 32);
      expect(AppConstants.celsiusToFahrenheit(25), 77);
      expect(AppConstants.celsiusToFahrenheit(100), 212);
    });

    test('formats temperatures in C and F', () {
      expect(
        AppConstants.formatTemperature(29.4, useFahrenheit: false),
        '29°C',
      );
      expect(
        AppConstants.formatTemperature(29.0, useFahrenheit: true),
        '84°F',
      );
      expect(
        AppConstants.formatTemperature(
          29.0,
          useFahrenheit: false,
          includeUnit: false,
        ),
        '29°',
      );
    });
  });

  group('WeatherCodeHelper', () {
    test('maps documented WMO weather codes and fallback', () {
      expect(WeatherCodeHelper.fromCode(0).label, 'Clear sky');
      expect(WeatherCodeHelper.fromCode(1).label, 'Mainly clear');
      expect(WeatherCodeHelper.fromCode(2).label, 'Partly cloudy');
      expect(WeatherCodeHelper.fromCode(3).label, 'Overcast');
      expect(WeatherCodeHelper.fromCode(45).label, 'Fog');
      expect(WeatherCodeHelper.fromCode(51).label, 'Drizzle');
      expect(WeatherCodeHelper.fromCode(56).label, 'Freezing drizzle');
      expect(WeatherCodeHelper.fromCode(61).label, 'Rain');
      expect(WeatherCodeHelper.fromCode(67).label, 'Freezing rain');
      expect(WeatherCodeHelper.fromCode(71).label, 'Snow');
      expect(WeatherCodeHelper.fromCode(77).label, 'Snow grains');
      expect(WeatherCodeHelper.fromCode(80).label, 'Rain showers');
      expect(WeatherCodeHelper.fromCode(85).label, 'Snow showers');
      expect(WeatherCodeHelper.fromCode(95).label, 'Thunderstorm');
      expect(WeatherCodeHelper.fromCode(99).label, 'Thunderstorm with hail');
      expect(WeatherCodeHelper.fromCode(999).label, 'Weather unavailable');
    });
  });

  group('WeatherModel & WeatherService', () {
    test('parses valid Open-Meteo JSON including daily min/max', () {
      final model = WeatherModel.fromJson({
        'current': {
          'temperature_2m': 29.2,
          'relative_humidity_2m': 72,
          'apparent_temperature': 32.1,
          'weather_code': 2,
          'wind_speed_10m': 14.3,
        },
        'daily': {
          'temperature_2m_max': [31.4],
          'temperature_2m_min': [25.1],
        },
      });

      expect(model.temperatureCelsius, 29.2);
      expect(model.relativeHumidity, 72);
      expect(model.apparentTemperatureCelsius, 32.1);
      expect(model.weatherCode, 2);
      expect(model.windSpeedKmh, 14.3);
      expect(model.maxTemperatureCelsius, 31.4);
      expect(model.minTemperatureCelsius, 25.1);
      expect(model.condition.label, 'Partly cloudy');
    });

    test('throws FormatException when required fields are missing', () {
      expect(
        () => WeatherModel.fromJson({'current': {'temperature_2m': 25}}),
        throwsFormatException,
      );
    });

    test('WeatherService calls Open-Meteo endpoint with required params',
        () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 30.0,
              'relative_humidity_2m': 65,
              'apparent_temperature': 33.0,
              'weather_code': 0,
              'wind_speed_10m': 12.0,
            },
          }),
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
      expect(requestedUri.queryParameters['latitude'], '11.94');
      expect(requestedUri.queryParameters['longitude'], '79.81');
      expect(
        requestedUri.queryParameters['current'],
        'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
      );
      expect(requestedUri.queryParameters['timezone'], 'auto');
      expect(weather.temperatureCelsius, 30.0);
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

  group('CityModel & CityService', () {
    test('CityService parses Puducherry search results', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['name'], 'Puducherry');
        expect(request.url.queryParameters['count'], '5');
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
      });

      final service = CityService(client: client);
      final results = await service.searchCities('Puducherry');
      expect(results, hasLength(1));
      expect(results.first.name, 'Puducherry');
      expect(results.first.country, 'India');
      expect(results.first.subtitle, 'India');
    });

    test('CityService returns empty list when API returns no results',
        () async {
      final client = MockClient((_) async => http.Response('{}', 200));
      final service = CityService(client: client);
      final results = await service.searchCities('AtlantisNotRealCity');
      expect(results, isEmpty);
    });
  });

  group('PreferencesService', () {
    test('persists unit, theme, location toggle, and selected city', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      expect(prefs.useFahrenheit, isFalse);
      expect(prefs.isDarkMode, isFalse);
      expect(prefs.useCurrentLocation, isTrue);

      await prefs.setUseFahrenheit(true);
      await prefs.setIsDarkMode(true);
      await prefs.setUseCurrentLocation(false);

      const city = CityModel(
        name: 'Chennai',
        admin1: 'Tamil Nadu',
        country: 'India',
        latitude: 13.08,
        longitude: 80.27,
      );
      await prefs.setSelectedCity(city);
      await prefs.addRecentCity(city);

      final reloaded = await PreferencesService.create();
      expect(reloaded.useFahrenheit, isTrue);
      expect(reloaded.isDarkMode, isTrue);
      expect(reloaded.useCurrentLocation, isFalse);
      expect(reloaded.getSelectedCity()?.name, 'Chennai');
      expect(reloaded.getRecentCities().first.name, 'Chennai');
    });
  });

  group('WeatherNowApp widget tests', () {
    testWidgets('shows live weather on GPS success and toggles unit/theme',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();

      final weatherClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 29.0,
              'relative_humidity_2m': 72,
              'apparent_temperature': 32.0,
              'weather_code': 2,
              'wind_speed_10m': 14.0,
            },
            'daily': {
              'temperature_2m_max': [31.0],
              'temperature_2m_min': [25.0],
            },
          }),
          200,
        );
      });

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
          cityService: CityService(client: cityClient),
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

      expect(find.text('WeatherNow'), findsOneWidget);
      expect(find.text('29°'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('14 km/h'), findsOneWidget);
      expect(find.text('Partly cloudy'), findsOneWidget);

      // Switch to Settings tab and toggle °F and Dark theme.
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('°F'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(prefs.useFahrenheit, isTrue);
      expect(prefs.isDarkMode, isTrue);

      await tester.tap(find.text('Weather'));
      await tester.pumpAndSettle();
      expect(find.text('84°'), findsOneWidget);

      // Switch to Search tab and test empty search & valid search.
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'NoSuchCityXYZ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('No cities found'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Chennai');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Chennai'), findsOneWidget);
      expect(find.text('Tamil Nadu, India'), findsOneWidget);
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
          cityService: CityService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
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
          cityService: CityService(
            client: MockClient((_) async => http.Response('{}', 200)),
          ),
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
