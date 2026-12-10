import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';
import '../utils/constants.dart';

/// User-friendly exception thrown when weather retrieval or parsing fails.
class WeatherServiceException implements Exception {
  final String message;

  const WeatherServiceException(this.message);

  @override
  String toString() => message;
}

/// Fetches real-time current, hourly, and 7-day forecast weather data
/// from the Open-Meteo Forecast API.
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches complete current, 24h+ hourly, and 7-day daily weather forecast
  /// for [latitude] and [longitude].
  Future<WeatherModel> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https(
      AppConstants.weatherBaseUrl,
      AppConstants.weatherForecastPath,
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,surface_pressure,is_day',
        'hourly':
            'temperature_2m,relative_humidity_2m,dew_point_2m,precipitation_probability,precipitation,weather_code,uv_index,visibility,wind_speed_10m,wind_direction_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_probability_max,wind_speed_10m_max',
        'forecast_days': '7',
        'timezone': 'auto',
      },
    );

    try {
      final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
      if (response.statusCode != 200) {
        throw const WeatherServiceException(
          'Unable to load weather right now. Please try again shortly.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          'Received an unexpected weather response. Please try again.',
        );
      }

      return WeatherModel.fromJson(decoded);
    } on WeatherServiceException {
      rethrow;
    } on TimeoutException {
      throw const WeatherServiceException(
        'The weather request timed out. Please check your connection and try again.',
      );
    } on SocketException {
      throw const WeatherServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw const WeatherServiceException(
        'Unable to reach the weather service. Please check your connection.',
      );
    } on FormatException {
      throw const WeatherServiceException(
        'Unable to read weather data from the server. Please try again.',
      );
    } catch (_) {
      throw const WeatherServiceException(
        'Unable to load weather. Please try again.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
