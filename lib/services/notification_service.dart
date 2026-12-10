import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/city_model.dart';
import '../models/notification_item.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';
import '../widgets/weather_header.dart';

/// Permission status for local notifications.
enum NotificationPermissionState {
  granted,
  denied,
  unknown,
}

/// Manages forecast-based local weather notifications (daily summary schedule,
/// forecast rain reminders, temperature-shift notifications) using
/// `flutter_local_notifications`.
///
/// Note on platform limitations: Android Doze mode and OEM battery savers may
/// defer scheduled notifications when the app is killed, and forecast checks
/// update when WeatherNow refreshes weather data rather than guaranteeing
/// real-time emergency severe-weather alerts.
class NotificationService {
  static const int dailySummaryId = 1001;
  static const int rainReminderId = 1002;
  static const int tempShiftId = 1003;

  static const String _channelId = 'weathernow_forecasts';
  static const String _channelName = 'Weather Forecasts & Summaries';
  static const String _channelDesc =
      'Daily weather summary and forecast-based rain or temperature alerts.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {
      // Safe fallback if timezone DB fails to initialize in tests.
    }

    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open WeatherNow',
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
      );
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (_) {
      // Gracefully ignore initialization errors in unsupported test targets.
    }
  }

  Future<NotificationPermissionState> checkPermission() async {
    if (kIsWeb) return NotificationPermissionState.unknown;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl == null) return NotificationPermissionState.unknown;
      try {
        final enabled = await androidImpl.areNotificationsEnabled();
        if (enabled == true) return NotificationPermissionState.granted;
        if (enabled == false) return NotificationPermissionState.denied;
      } catch (_) {
        return NotificationPermissionState.unknown;
      }
    }
    return NotificationPermissionState.unknown;
  }

  Future<bool> requestPermission() async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl == null) return false;
      try {
        final granted = await androidImpl.requestNotificationsPermission();
        return granted ?? false;
      } catch (_) {
        return false;
      }
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      try {
        final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      } catch (_) {
        return false;
      }
    }
    return true;
  }

  NotificationDetails _buildDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const darwinDetails = DarwinNotificationDetails();
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  Future<void> scheduleDailySummary({
    required TimeOfDay time,
    CityModel? city,
    WeatherModel? weather,
    required bool useFahrenheit,
  }) async {
    await initialize();
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }

    final cityLabel = city?.name ?? 'your area';
    final body = weather != null
        ? 'Latest forecast for $cityLabel: ${AppConstants.formatTemperature(weather.temperatureCelsius, useFahrenheit: useFahrenheit)}, ${weather.condition.label}. Open WeatherNow to refresh today\'s live data.'
        : 'Open WeatherNow for today\'s updated forecast in $cityLabel.';

    try {
      final tzTarget = tz.TZDateTime.from(target, tz.local);
      await _plugin.zonedSchedule(
        id: dailySummaryId,
        title: 'Daily Weather Summary • $cityLabel',
        body: body,
        scheduledDate: tzTarget,
        notificationDetails: _buildDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Ignore scheduling failures when platform plugin / timezone isn't active.
    }
  }

  Future<void> cancelDailySummary() async {
    try {
      await _plugin.cancel(id: dailySummaryId);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Evaluates live [weather] forecast thresholds and triggers/records relevant
  /// forecast notifications when enabled.
  Future<List<WeatherNotificationItem>> evaluateForecastNotifications({
    required CityModel city,
    required WeatherModel weather,
    required bool useFahrenheit,
    required bool notificationsEnabled,
    required bool rainRemindersEnabled,
    required bool tempShiftAlertsEnabled,
    bool deliverToSystemTray = true,
  }) async {
    if (!notificationsEnabled) return const [];

    final created = <WeatherNotificationItem>[];
    final nextHours = weather.next24Hours;

    // 1. Rain reminder when upcoming 12h rain probability >= 60%
    if (rainRemindersEnabled) {
      HourlyForecastItem? rainySlot;
      for (final h in nextHours.take(12)) {
        if (h.precipitationProbability >= 60) {
          rainySlot = h;
          break;
        }
      }
      if (rainySlot != null) {
        final item = WeatherNotificationItem(
          id: 'rain_${city.name}_${rainySlot.time.hour}',
          category: 'PRECIPITATION',
          title: 'Rain Expected in ${city.name}',
          body:
              '${rainySlot.precipitationProbability}% chance of ${rainySlot.condition.label.toLowerCase()} around ${WeatherHeader.formatHourLabel(rainySlot.time)}. Consider carrying an umbrella.',
          timestamp: DateTime.now(),
        );
        created.add(item);
        if (deliverToSystemTray) {
          await _showNotification(
            id: rainReminderId,
            title: item.title,
            body: item.body,
          );
        }
      }
    }

    // 2. Temperature shift notice (>= 5°C swing today or >= 5°C shift tomorrow)
    if (tempShiftAlertsEnabled) {
      final minC = weather.minTemperatureCelsius ?? weather.temperatureCelsius;
      final maxC = weather.maxTemperatureCelsius ?? weather.temperatureCelsius;
      final swingC = (maxC - minC).abs();
      double? nextDayDeltaC;
      if (weather.dailyForecast.length >= 2) {
        nextDayDeltaC = weather.dailyForecast[1].maxTemperatureCelsius -
            weather.dailyForecast[0].maxTemperatureCelsius;
      }

      if (swingC >= 8.0 ||
          (nextDayDeltaC != null && nextDayDeltaC.abs() >= 5.0)) {
        final item = WeatherNotificationItem(
          id: 'temp_${city.name}_${DateTime.now().day}',
          category: 'TEMPERATURE',
          title: 'Noticeable Temperature Shift in ${city.name}',
          body: nextDayDeltaC != null && nextDayDeltaC.abs() >= 5.0
              ? 'Tomorrow\'s high shifts by ${AppConstants.formatTemperatureDelta(nextDayDeltaC, useFahrenheit: useFahrenheit)} compared to today.'
              : 'Today spans ${AppConstants.formatTemperature(minC, useFahrenheit: useFahrenheit)} to ${AppConstants.formatTemperature(maxC, useFahrenheit: useFahrenheit)}. Dress in layers.',
          timestamp: DateTime.now(),
        );
        created.add(item);
        if (deliverToSystemTray) {
          await _showNotification(
            id: tempShiftId,
            title: item.title,
            body: item.body,
          );
        }
      }
    }

    return created;
  }

  /// Sends an immediate forecast summary notification (useful after enabling
  /// notifications or tapping "Send Forecast Summary Now").
  Future<WeatherNotificationItem> sendForecastSummaryNow({
    required CityModel city,
    required WeatherModel weather,
    required bool useFahrenheit,
  }) async {
    await initialize();
    final tempText = AppConstants.formatTemperature(
      weather.temperatureCelsius,
      useFahrenheit: useFahrenheit,
    );
    final uv = weather.currentUvIndex;
    final uvNote = uv != null
        ? ' UV ${uv.toStringAsFixed(0)} (${AppConstants.uvCategoryLabel(uv)}).'
        : '';
    final item = WeatherNotificationItem(
      id: 'summary_${DateTime.now().millisecondsSinceEpoch}',
      category: 'MORNING BRIEF',
      title: '${city.name}: $tempText & ${weather.condition.label}',
      body:
          'Feels like ${weather.formattedFeelsLike(useFahrenheit: useFahrenheit)}. Humidity ${weather.relativeHumidity}%, wind ${weather.windSpeedKmh.round()} km/h.$uvNote',
      timestamp: DateTime.now(),
    );
    await _showNotification(
      id: dailySummaryId,
      title: item.title,
      body: item.body,
    );
    return item;
  }

  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _buildDetails(),
      );
    } catch (_) {
      // Ignore tray failures in headless/widget-test environments.
    }
  }
}
