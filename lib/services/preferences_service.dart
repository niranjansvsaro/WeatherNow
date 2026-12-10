import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city_model.dart';
import '../models/notification_item.dart';
import '../utils/constants.dart';

/// Persists user settings, theme/animation preferences, favorite/default cities,
/// and notification settings & history locally via [SharedPreferences].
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

  AppThemePreference get themeMode {
    final stored = _prefs.getString(AppConstants.prefThemeMode);
    if (stored != null) {
      return AppThemePreference.fromStorage(stored);
    }
    if (_prefs.containsKey(AppConstants.prefIsDarkMode)) {
      final legacyDark = _prefs.getBool(AppConstants.prefIsDarkMode) ?? false;
      return legacyDark ? AppThemePreference.dark : AppThemePreference.light;
    }
    return AppThemePreference.system;
  }

  Future<void> setThemeMode(AppThemePreference mode) async {
    await _prefs.setString(AppConstants.prefThemeMode, mode.storageValue);
    if (mode != AppThemePreference.system) {
      await _prefs.setBool(
        AppConstants.prefIsDarkMode,
        mode == AppThemePreference.dark,
      );
    }
  }

  bool get isDarkMode => themeMode == AppThemePreference.dark;

  Future<void> setIsDarkMode(bool value) async {
    await setThemeMode(
      value ? AppThemePreference.dark : AppThemePreference.light,
    );
  }

  bool get animationsEnabled =>
      _prefs.getBool(AppConstants.prefAnimationsEnabled) ?? true;

  Future<void> setAnimationsEnabled(bool value) async {
    await _prefs.setBool(AppConstants.prefAnimationsEnabled, value);
  }

  bool get reducedMotion =>
      _prefs.getBool(AppConstants.prefReducedMotion) ?? false;

  Future<void> setReducedMotion(bool value) async {
    await _prefs.setBool(AppConstants.prefReducedMotion, value);
  }

  bool get useCurrentLocation =>
      _prefs.getBool(AppConstants.prefUseCurrentLocation) ?? true;

  Future<void> setUseCurrentLocation(bool value) async {
    await _prefs.setBool(AppConstants.prefUseCurrentLocation, value);
  }

  bool get useEuropeanAqi =>
      _prefs.getBool(AppConstants.prefUseEuropeanAqi) ?? false;

  Future<void> setUseEuropeanAqi(bool value) async {
    await _prefs.setBool(AppConstants.prefUseEuropeanAqi, value);
  }

  // Notification preferences
  bool get notificationsEnabled =>
      _prefs.getBool(AppConstants.prefNotificationsEnabled) ?? false;

  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(AppConstants.prefNotificationsEnabled, value);
  }

  bool get rainRemindersEnabled =>
      _prefs.getBool(AppConstants.prefRainRemindersEnabled) ?? true;

  Future<void> setRainRemindersEnabled(bool value) async {
    await _prefs.setBool(AppConstants.prefRainRemindersEnabled, value);
  }

  bool get dailySummaryEnabled =>
      _prefs.getBool(AppConstants.prefDailySummaryEnabled) ?? true;

  Future<void> setDailySummaryEnabled(bool value) async {
    await _prefs.setBool(AppConstants.prefDailySummaryEnabled, value);
  }

  bool get tempShiftAlertsEnabled =>
      _prefs.getBool(AppConstants.prefTempShiftAlertsEnabled) ?? true;

  Future<void> setTempShiftAlertsEnabled(bool value) async {
    await _prefs.setBool(AppConstants.prefTempShiftAlertsEnabled, value);
  }

  TimeOfDay get dailySummaryTime {
    final hour = _prefs.getInt(AppConstants.prefDailySummaryHour) ?? 7;
    final minute = _prefs.getInt(AppConstants.prefDailySummaryMinute) ?? 0;
    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  Future<void> setDailySummaryTime(TimeOfDay time) async {
    await _prefs.setInt(AppConstants.prefDailySummaryHour, time.hour);
    await _prefs.setInt(AppConstants.prefDailySummaryMinute, time.minute);
  }

  CityModel? getSelectedCity() => _readCityKey(AppConstants.prefSelectedCity);

  Future<void> setSelectedCity(CityModel? city) =>
      _writeCityKey(AppConstants.prefSelectedCity, city);

  CityModel? getDefaultCity() => _readCityKey(AppConstants.prefDefaultCity);

  Future<void> setDefaultCity(CityModel? city) =>
      _writeCityKey(AppConstants.prefDefaultCity, city);

  CityModel? _readCityKey(String key) {
    final raw = _prefs.getString(key);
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

  Future<void> _writeCityKey(String key, CityModel? city) async {
    if (city == null) {
      await _prefs.remove(key);
      return;
    }
    await _prefs.setString(key, jsonEncode(city.toJson()));
  }

  List<CityModel> getRecentCities() =>
      _readCityList(AppConstants.prefRecentCities);

  Future<List<CityModel>> addRecentCity(CityModel city) async {
    if (city.isCurrentLocation) {
      return getRecentCities();
    }
    final existing = getRecentCities().where((c) => c != city).toList();
    final updated = [
      city,
      ...existing,
    ].take(AppConstants.maxRecentCities).toList();
    await _writeCityList(AppConstants.prefRecentCities, updated);
    return updated;
  }

  Future<void> clearRecentCities() async {
    await _prefs.remove(AppConstants.prefRecentCities);
  }

  List<CityModel> getFavoriteCities() =>
      _readCityList(AppConstants.prefFavoriteCities);

  Future<List<CityModel>> addFavoriteCity(CityModel city) async {
    final existing = getFavoriteCities().where((c) => c != city).toList();
    final updated = [
      city,
      ...existing,
    ].take(AppConstants.maxFavoriteCities).toList();
    await _writeCityList(AppConstants.prefFavoriteCities, updated);
    return updated;
  }

  Future<List<CityModel>> removeFavoriteCity(CityModel city) async {
    final updated = getFavoriteCities().where((c) => c != city).toList();
    await _writeCityList(AppConstants.prefFavoriteCities, updated);
    return updated;
  }

  List<CityModel> _readCityList(String key) {
    final rawList = _prefs.getStringList(key);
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

  Future<void> _writeCityList(String key, List<CityModel> cities) async {
    await _prefs.setStringList(
      key,
      cities.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }

  List<WeatherNotificationItem> getNotificationHistory() {
    final rawList = _prefs.getStringList(AppConstants.prefNotificationHistory);
    if (rawList == null) return const [];

    final items = <WeatherNotificationItem>[];
    for (final item in rawList) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          items.add(WeatherNotificationItem.fromJson(decoded));
        }
      } catch (_) {
        // Skip invalid history entry.
      }
    }
    return items;
  }

  Future<List<WeatherNotificationItem>> addNotificationHistoryItem(
    WeatherNotificationItem entry,
  ) async {
    final existing = getNotificationHistory();
    final updated = [
      entry,
      ...existing,
    ].take(AppConstants.maxNotificationHistory).toList();
    await _prefs.setStringList(
      AppConstants.prefNotificationHistory,
      updated.map((e) => jsonEncode(e.toJson())).toList(),
    );
    return updated;
  }

  Future<void> clearNotificationHistory() async {
    await _prefs.remove(AppConstants.prefNotificationHistory);
  }
}
