import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import 'glass/glass_button.dart';
import 'glass/glass_container.dart';

/// Displays the Liquid Glass network/API error state with retry action.
class WeatherErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onSearchCity;

  const WeatherErrorView({
    super.key,
    this.title = 'Unable to load weather.',
    required this.message,
    required this.onRetry,
    this.onSearchCity,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        child: GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.16),
                ),
                child: Icon(Icons.cloud_off_rounded, size: 42, color: primary),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: primaryText,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: secondaryText,
                    ),
              ),
              const SizedBox(height: 22),
              GlassButton(
                label: 'Try Again',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
              if (onSearchCity != null) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: onSearchCity,
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Search City Instead'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays the Liquid Glass Location Permission / GPS Disabled prompt.
class LocationPromptView extends StatelessWidget {
  final String title;
  final String description;
  final String primaryButtonLabel;
  final IconData primaryButtonIcon;
  final VoidCallback onPrimaryAction;
  final VoidCallback onSearchCity;

  const LocationPromptView({
    super.key,
    this.title = 'Enable Your Location',
    this.description =
        'Allow location access to see weather conditions around you.',
    this.primaryButtonLabel = 'Enable Location',
    this.primaryButtonIcon = Icons.near_me_rounded,
    required this.onPrimaryAction,
    required this.onSearchCity,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        child: GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.16),
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  size: 42,
                  color: primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: primaryText,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: secondaryText,
                    ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  label: primaryButtonLabel,
                  icon: primaryButtonIcon,
                  onPressed: onPrimaryAction,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: GlassButton(
                  label: 'Search City Instead',
                  icon: Icons.search_rounded,
                  isPrimary: false,
                  onPressed: onSearchCity,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: secondaryText,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Your location is only used for local forecasts',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: secondaryText,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
