import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/air_quality_model.dart';
import '../utils/constants.dart';

/// User-friendly exception thrown when air quality retrieval or parsing fails.
class AirQualityServiceException implements Exception {
  final String message;

  const AirQualityServiceException(this.message);

  @override
  String toString() => message;
}

/// Fetches live air-quality measurements from the Open-Meteo Air Quality API.
class AirQualityService {
  final http.Client _client;

  AirQualityService({http.Client? client}) : _client = client ?? http.Client();

  Future<AirQualityModel> fetchAirQuality({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https(
      AppConstants.airQualityBaseUrl,
      AppConstants.airQualityPath,
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'european_aqi,us_aqi,pm2_5,pm10,carbon_monoxide,nitrogen_dioxide,ozone',
        'timezone': 'auto',
      },
    );

    try {
      final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
      if (response.statusCode != 200) {
        throw const AirQualityServiceException(
          'Air quality service is temporarily unavailable.',
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const AirQualityServiceException(
          'Received an unexpected air quality response.',
        );
      }

      return AirQualityModel.fromJson(decoded);
    } on AirQualityServiceException {
      rethrow;
    } on TimeoutException {
      throw const AirQualityServiceException(
        'Air quality request timed out. Tap retry to try again.',
      );
    } on SocketException {
      throw const AirQualityServiceException(
        'No internet connection for air quality telemetry.',
      );
    } on http.ClientException {
      throw const AirQualityServiceException(
        'Unable to reach the air quality service.',
      );
    } on FormatException {
      throw const AirQualityServiceException(
        'Air quality data is unavailable for this location.',
      );
    } catch (_) {
      throw const AirQualityServiceException(
        'Unable to load air quality data.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
