import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/weather_code_helper.dart';
import 'glass/glass_button.dart';

/// Top Liquid Glass application bar matching Stitch L3:
/// WeatherNow logo mark + title + city pill on the left, and Search,
/// Notifications (with indicator dot), and Refresh/Cities quick actions on right.
class WeatherTopBar extends StatelessWidget implements PreferredSizeWidget {
  final CityModel? city;
  final int? weatherCode;
  final bool isDay;
  final bool isRefreshing;
  final bool hasUnreadNotifications;
  final VoidCallback? onCityTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onRefreshTap;
  final VoidCallback? onDetailsTap;

  const WeatherTopBar({
    super.key,
    this.city,
    this.weatherCode,
    this.isDay = true,
    this.isRefreshing = false,
    this.hasUnreadNotifications = false,
    this.onCityTap,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onRefreshTap,
    this.onDetailsTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final pillBg = const Color(0x4709172B);
    final pillBorder = Colors.white.withValues(alpha: 0.24);
    const headerText = Colors.white;
    final headerSubText = Colors.white.withValues(alpha: 0.88);
    const headerAccent = AppColors.darkPrimary;

    final badgeIcon = weatherCode != null
        ? WeatherCodeHelper.iconFor(weatherCode!, isDay: isDay)
        : Icons.wb_sunny_rounded;

    return SafeArea(
      bottom: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.22),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: pillBorder),
              ),
              child: Icon(badgeIcon, color: headerAccent, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: onCityTap ?? onSearchTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: headerText,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              height: 1.1,
                              shadows: const [
                                Shadow(
                                  color: Color(0x55000000),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                      ),
                      if (city != null) ...[
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: pillBorder, width: 0.7),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                city!.isCurrentLocation
                                    ? Icons.my_location_rounded
                                    : Icons.location_on_rounded,
                                size: 12,
                                color: headerAccent,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  city!.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: headerSubText,
                                        fontSize: 11,
                                        letterSpacing: 0.1,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (onSearchTap != null)
              GlassIconButton(
                icon: Icons.search_rounded,
                tooltip: 'Search locations',
                onPressed: onSearchTap,
                size: 36,
                backgroundColor: pillBg,
                iconColor: headerText,
              ),
            if (onNotificationsTap != null) ...[
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Weather notifications',
                showBadge: hasUnreadNotifications,
                onPressed: onNotificationsTap,
                size: 36,
                backgroundColor: pillBg,
                iconColor: headerText,
              ),
            ],
            if (onRefreshTap != null) ...[
              const SizedBox(width: 6),
              GlassIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh forecast',
                isLoading: isRefreshing,
                onPressed: onRefreshTap,
                size: 36,
                backgroundColor: pillBg,
                iconColor: headerAccent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shared date/time formatting helpers and legacy compact city header.
class WeatherHeader extends StatelessWidget {
  final CityModel city;
  final DateTime? lastUpdated;
  final VoidCallback onRefresh;
  final bool isRefreshing;

  const WeatherHeader({
    super.key,
    required this.city,
    required this.lastUpdated,
    required this.onRefresh,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    final now = lastUpdated ?? DateTime.now();
    final formattedDate = formatDateLabel(now);
    final formattedTime = formatTimeLabel(now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    city.isCurrentLocation
                        ? Icons.my_location_rounded
                        : Icons.location_on_rounded,
                    size: 18,
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      city.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                lastUpdated == null
                    ? formattedDate
                    : '$formattedDate • Updated $formattedTime',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GlassIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Refresh weather',
          isLoading: isRefreshing,
          onPressed: onRefresh,
        ),
      ],
    );
  }

  static String formatDateLabel(DateTime dt) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[(dt.weekday - 1).clamp(0, 6)];
    final month = months[(dt.month - 1).clamp(0, 11)];
    return '$weekday, ${dt.day} $month';
  }

  static String formatTimeLabel(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  static String formatHourLabel(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12 $period';
  }
}
