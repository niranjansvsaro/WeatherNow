import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city_model.dart';
import '../utils/constants.dart';

/// Persists user settings, selected city, and recent city searches locally.
class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  bool get useFahrenheit =>
      _prefs.getBool(AppConstants.prefUseFahrenheit) ?? false;

  Future<void> setUseFahrenheit(bool value) async {
    await _prefs.setBool(AppConstants.prefUseFahrenheit, value);
  }

  bool get isDarkMode => _prefs.getBool(AppConstants.prefIsDarkMode) ?? false;

  Future<void> setIsDarkMode(bool value) async {
    await _prefs.setBool(AppConstants.prefIsDarkMode, value);
  }

  bool get useCurrentLocation =>
      _prefs.getBool(AppConstants.prefUseCurrentLocation) ?? true;

  Future<void> setUseCurrentLocation(bool value) async {
    await _prefs.setBool(AppConstants.prefUseCurrentLocation, value);
  }

  CityModel? getSelectedCity() {
    final raw = _prefs.getString(AppConstants.prefSelectedCity);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return CityModel.fromJson(decoded);
      }
    } catch (_) {
      // Ignore corrupted local preference value.
    }
    return null;
  }

  Future<void> setSelectedCity(CityModel? city) async {
    if (city == null) {
      await _prefs.remove(AppConstants.prefSelectedCity);
      return;
    }
    await _prefs.setString(
      AppConstants.prefSelectedCity,
      jsonEncode(city.toJson()),
    );
  }

  List<CityModel> getRecentCities() {
    final rawList = _prefs.getStringList(AppConstants.prefRecentCities);
    if (rawList == null) return const [];

    final cities = <CityModel>[];
    for (final item in rawList) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          cities.add(CityModel.fromJson(decoded));
        }
      } catch (_) {
        // Skip invalid cached entry.
      }
    }
    return cities;
  }

  Future<List<CityModel>> addRecentCity(CityModel city) async {
    if (city.isCurrentLocation) {
      return getRecentCities();
    }
    final existing = getRecentCities().where((c) => c != city).toList();
    final updated = [city, ...existing].take(AppConstants.maxRecentCities).toList();
    await _prefs.setStringList(
      AppConstants.prefRecentCities,
      updated.map((c) => jsonEncode(c.toJson())).toList(),
    );
    return updated;
  }

  Future<void> clearRecentCities() async {
    await _prefs.remove(AppConstants.prefRecentCities);
  }
}
