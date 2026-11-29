import 'package:flutter/material.dart';

import '../models/city_model.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

/// Top application bar displaying the WeatherNow logo mark and title.
class WeatherTopBar extends StatelessWidget implements PreferredSizeWidget {
  const WeatherTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;

    return AppBar(
      backgroundColor: surfaceColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 20,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

/// Displays the current city name, date/timestamp, and refresh action button.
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
    final buttonBg = isDark
        ? AppColors.darkSurfaceContainer
        : AppColors.lightSurfaceContainer;

    final now = lastUpdated ?? DateTime.now();
    final formattedDate = _formatDate(now);
    final formattedTime = _formatTime(now);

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
        Material(
          color: buttonBg,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: isRefreshing ? null : onRefresh,
            tooltip: 'Refresh weather',
            icon: isRefreshing
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color:
                          isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  )
                : Icon(
                    Icons.refresh_rounded,
                    color: primaryText,
                    size: 22,
                  ),
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime dt) {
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
    return 'Today, ${dt.day} ${months[dt.month - 1]}';
  }

  static String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }
}
