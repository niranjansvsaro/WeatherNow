import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../models/notification_item.dart';
import '../models/weather_model.dart';
import '../services/notification_service.dart';
import '../utils/app_theme.dart';
import '../utils/weather_background_helper.dart';
import '../widgets/animated_weather_background.dart';
import '../widgets/glass/glass_button.dart';
import '../widgets/glass/glass_container.dart';
import '../widgets/weather_header.dart';

/// Screen 7 – Weather Notifications Center matching Stitch L3
/// (`38785dfac67245de8a0acc0fdbc3e759`).
///
/// Features:
/// - Notification permission banner & request flow (Android 13+ / iOS)
/// - Rain Reminders, Daily Weather Summary (+ configurable time), and
///   Temperature Shift Alerts toggles
/// - Forecast-based notification history list + Clear All
/// - Honest explanation of forecast-based notifications and background limits
class NotificationsScreen extends StatelessWidget {
  final NotificationPermissionState permissionState;
  final bool notificationsEnabled;
  final bool rainRemindersEnabled;
  final bool dailySummaryEnabled;
  final bool tempShiftAlertsEnabled;
  final TimeOfDay dailySummaryTime;
  final List<WeatherNotificationItem> history;
  final CityModel? city;
  final WeatherModel? weather;
  final bool animationsEnabled;
  final bool reducedMotion;
  final VoidCallback onRequestPermission;
  final ValueChanged<bool> onNotificationsEnabledChanged;
  final ValueChanged<bool> onRainRemindersChanged;
  final ValueChanged<bool> onDailySummaryChanged;
  final ValueChanged<bool> onTempShiftChanged;
  final ValueChanged<TimeOfDay> onPickDailyTime;
  final VoidCallback onSendForecastSummaryNow;
  final VoidCallback onClearHistory;

  const NotificationsScreen({
    super.key,
    required this.permissionState,
    required this.notificationsEnabled,
    required this.rainRemindersEnabled,
    required this.dailySummaryEnabled,
    required this.tempShiftAlertsEnabled,
    required this.dailySummaryTime,
    required this.history,
    this.city,
    this.weather,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    required this.onRequestPermission,
    required this.onNotificationsEnabledChanged,
    required this.onRainRemindersChanged,
    required this.onDailySummaryChanged,
    required this.onTempShiftChanged,
    required this.onPickDailyTime,
    required this.onSendForecastSummaryNow,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final weatherCode = weather?.weatherCode ?? 2;
    final isDay = weather?.isDay ?? true;
    final bgTheme = WeatherBackgroundHelper.fromWeather(
      weatherCode: weatherCode,
      isDay: isDay,
      brightness: brightness,
    );
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    final activeCount = [
      rainRemindersEnabled,
      dailySummaryEnabled,
      tempShiftAlertsEnabled,
    ].where((e) => e).length;

    return Scaffold(
      body: AnimatedWeatherBackground(
        weatherCode: weatherCode,
        isDay: isDay,
        animationsEnabled: animationsEnabled,
        reducedMotion: reducedMotion,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.arrow_back_rounded, color: primaryText),
                      tooltip: 'Back',
                    ),
                    Expanded(
                      child: Text(
                        'Notifications',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(color: primaryText),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (permissionState == NotificationPermissionState.denied)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: GlassCard(
                            borderRadius: 20,
                            surfaceColor: bgTheme.cardSurface,
                            borderColor:
                                AppColors.tertiaryAmber.withValues(alpha: 0.55),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.notifications_off_outlined,
                                      color: AppColors.tertiaryAmber,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Notification Permission Needed',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: primaryText,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Allow WeatherNow to post scheduled daily weather summaries and forecast rain reminders.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: mutedText),
                                ),
                                const SizedBox(height: 12),
                                GlassButton(
                                  label: 'Allow Notifications',
                                  icon: Icons.notifications_active_outlined,
                                  onPressed: onRequestPermission,
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Notification Preferences header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'NOTIFICATION PREFERENCES',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: mutedText,
                                  letterSpacing: 0.7,
                                ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              notificationsEnabled
                                  ? '$activeCount of 3 active'
                                  : 'Paused',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: accent),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      GlassCard(
                        borderRadius: 22,
                        surfaceColor: bgTheme.cardSurface,
                        borderColor: bgTheme.cardBorder,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _PrefSwitchRow(
                              icon: Icons.notifications_outlined,
                              iconColor: accent,
                              title: 'Enable Notifications',
                              subtitle: 'Master forecast alert toggle',
                              value: notificationsEnabled,
                              primaryText: primaryText,
                              mutedText: mutedText,
                              activeColor: accent,
                              onChanged: onNotificationsEnabledChanged,
                            ),
                            Divider(
                              height: 20,
                              color: mutedText.withValues(alpha: 0.18),
                            ),
                            _PrefSwitchRow(
                              icon: Icons.umbrella_outlined,
                              iconColor: accent,
                              title: 'Rain Reminders',
                              subtitle:
                                  'Notify when upcoming forecast >= 60% rain',
                              value: rainRemindersEnabled,
                              enabled: notificationsEnabled,
                              primaryText: primaryText,
                              mutedText: mutedText,
                              activeColor: accent,
                              onChanged: onRainRemindersChanged,
                            ),
                            Divider(
                              height: 20,
                              color: mutedText.withValues(alpha: 0.18),
                            ),
                            _PrefSwitchRow(
                              icon: Icons.wb_sunny_outlined,
                              iconColor: AppColors.tertiaryAmber,
                              title: 'Daily Weather Summary',
                              subtitle:
                                  'Scheduled daily at ${dailySummaryTime.format(context)} (tap clock to edit)',
                              value: dailySummaryEnabled,
                              enabled: notificationsEnabled,
                              primaryText: primaryText,
                              mutedText: mutedText,
                              activeColor: accent,
                              onChanged: onDailySummaryChanged,
                              extraAction: IconButton(
                                onPressed: notificationsEnabled
                                    ? () async {
                                        final picked = await showTimePicker(
                                          context: context,
                                          initialTime: dailySummaryTime,
                                        );
                                        if (picked != null) {
                                          onPickDailyTime(picked);
                                        }
                                      }
                                    : null,
                                tooltip: 'Change summary time',
                                icon: Icon(
                                  Icons.schedule_rounded,
                                  color: accent,
                                  size: 20,
                                ),
                              ),
                            ),
                            Divider(
                              height: 20,
                              color: mutedText.withValues(alpha: 0.18),
                            ),
                            _PrefSwitchRow(
                              icon: Icons.thermostat_rounded,
                              iconColor: accent,
                              title: 'Temperature Shift Alerts',
                              subtitle:
                                  'Notify on swings or day shifts >= 5°C',
                              value: tempShiftAlertsEnabled,
                              enabled: notificationsEnabled,
                              primaryText: primaryText,
                              mutedText: mutedText,
                              activeColor: accent,
                              onChanged: onTempShiftChanged,
                            ),
                          ],
                        ),
                      ),

                      if (weather != null && city != null) ...[
                        const SizedBox(height: 12),
                        GlassButton(
                          label: 'Send Forecast Summary Now',
                          icon: Icons.send_rounded,
                          isPrimary: false,
                          onPressed: onSendForecastSummaryNow,
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Notification History
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'WEATHER NOTIFICATION HISTORY',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: mutedText,
                                  letterSpacing: 0.7,
                                ),
                          ),
                          if (history.isNotEmpty)
                            GestureDetector(
                              onTap: onClearHistory,
                              child: Text(
                                'Clear all',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: accent),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (history.isEmpty)
                        GlassCard(
                          borderRadius: 20,
                          surfaceColor: bgTheme.cardSurface,
                          borderColor: bgTheme.cardBorder,
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 34,
                                color: accent,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No weather notifications yet',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Forecast reminders and daily summaries appear here when triggered from live Open-Meteo data.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: mutedText),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final item in history) ...[
                          _HistoryCard(
                            item: item,
                            bgTheme: bgTheme,
                            accent: accent,
                          ),
                          const SizedBox(height: 10),
                        ],

                      const SizedBox(height: 10),
                      Text(
                        'Notifications are based on refreshed Open-Meteo forecasts rather than guaranteed real-time emergency sirens. Android battery optimization may delay scheduled deliveries.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: mutedText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrefSwitchRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final Color primaryText;
  final Color mutedText;
  final Color activeColor;
  final ValueChanged<bool> onChanged;
  final Widget? extraAction;

  const _PrefSwitchRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    this.enabled = true,
    required this.primaryText,
    required this.mutedText,
    required this.activeColor,
    required this.onChanged,
    this.extraAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: mutedText),
              ),
            ],
          ),
        ),
        ?extraAction,
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: activeColor,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final WeatherNotificationItem item;
  final WeatherBackgroundTheme bgTheme;
  final Color accent;

  const _HistoryCard({
    required this.item,
    required this.bgTheme,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = bgTheme.heroTextColor;
    final mutedText = bgTheme.heroMutedTextColor;
    final iconData = item.category == 'PRECIPITATION'
        ? Icons.umbrella_rounded
        : item.category == 'MORNING BRIEF'
            ? Icons.wb_sunny_rounded
            : Icons.thermostat_rounded;
    final iconColor = item.category == 'MORNING BRIEF'
        ? AppColors.tertiaryAmber
        : accent;

    return GlassCard(
      borderRadius: 18,
      surfaceColor: bgTheme.cardSurface,
      borderColor: bgTheme.cardBorder,
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.category,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: iconColor,
                            letterSpacing: 0.6,
                          ),
                    ),
                    Text(
                      '${WeatherHeader.formatDateLabel(item.timestamp)} · ${WeatherHeader.formatTimeLabel(item.timestamp)}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: mutedText, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.body,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: mutedText, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
