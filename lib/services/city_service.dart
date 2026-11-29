import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/city_model.dart';
import '../utils/constants.dart';

/// User-friendly exception thrown when city geocoding fails.
class CityServiceException implements Exception {
  final String message;

  const CityServiceException(this.message);

  @override
  String toString() => message;
}

/// Searches cities using the Open-Meteo Geocoding API.
class CityService {
  final http.Client _client;

  CityService({http.Client? client}) : _client = client ?? http.Client();

  /// Returns up to 5 matching cities for [query].
  ///
  /// Returns an empty list if [query] is blank or if no cities match.
  Future<List<CityModel>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    final uri = Uri.https(
      AppConstants.geocodingBaseUrl,
      AppConstants.geocodingSearchPath,
      {
        'name': trimmed,
        'count': '5',
        'language': 'en',
        'format': 'json',
      },
    );

    try {
      final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
      if (response.statusCode != 200) {
        throw const CityServiceException(
          'Unable to search cities right now. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const CityServiceException(
          'Received an unexpected search response. Please try again.',
        );
      }

      final results = decoded['results'];
      if (results == null) {
        return const [];
      }
      if (results is! List) {
        throw const CityServiceException(
          'Unable to read city search results. Please try again.',
        );
      }

      final cities = <CityModel>[];
      for (final item in results) {
        if (item is Map<String, dynamic>) {
          try {
            cities.add(CityModel.fromGeocodingJson(item));
          } on FormatException {
            // Skip malformed entry while keeping valid results.
          }
        }
      }
      return cities;
    } on CityServiceException {
      rethrow;
    } on TimeoutException {
      throw const CityServiceException(
        'City search timed out. Please check your connection and try again.',
      );
    } on SocketException {
      throw const CityServiceException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw const CityServiceException(
        'Unable to connect to city search. Please check your network.',
      );
    } on FormatException {
      throw const CityServiceException(
        'Unable to read city search results. Please try again.',
      );
    } catch (_) {
      throw const CityServiceException(
        'Unable to search cities. Please try again.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
