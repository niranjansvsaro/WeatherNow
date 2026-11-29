import 'package:flutter/material.dart';

import '../services/location_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

/// Screen 3 – Settings screen matching the Stitch Settings design.
class SettingsScreen extends StatefulWidget {
  final bool useFahrenheit;
  final bool isDarkMode;
  final bool useCurrentLocation;
  final LocationService locationService;
  final ValueChanged<bool> onUnitChanged;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<bool> onLocationToggleChanged;

  const SettingsScreen({
    super.key,
    required this.useFahrenheit,
    required this.isDarkMode,
    required this.useCurrentLocation,
    required this.locationService,
    required this.onUnitChanged,
    required this.onThemeChanged,
    required this.onLocationToggleChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  String _permissionLabel = 'Checking...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissionLabel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionLabel();
    }
  }

  Future<void> _refreshPermissionLabel() async {
    final label = await widget.locationService.getPermissionLabel();
    if (!mounted) return;
    setState(() {
      _permissionLabel = label;
    });
  }

  Future<void> _handleManagePermission() async {
    if (_permissionLabel == 'GPS Off') {
      await widget.locationService.openLocationSettings();
    } else {
      await widget.locationService.openAppSettings();
    }
    await _refreshPermissionLabel();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Settings',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: primaryText,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Customize your WeatherNow experience and data sources.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: secondaryText,
                ),
          ),
          const SizedBox(height: 20),

          // Units Card
          _SettingsSectionCard(
            icon: Icons.thermostat_rounded,
            title: 'Units & Measurements',
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Temperature Unit',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: primaryText,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose your preferred scale',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: secondaryText,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _SegmentedPillToggle(
                  leftLabel: '°C',
                  rightLabel: '°F',
                  isRightSelected: widget.useFahrenheit,
                  onSelectLeft: () => widget.onUnitChanged(false),
                  onSelectRight: () => widget.onUnitChanged(true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Appearance Card
          _SettingsSectionCard(
            icon: Icons.palette_rounded,
            title: 'Appearance',
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme Mode',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: primaryText,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Switch between light and dark mode',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: secondaryText,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _SegmentedPillToggle(
                  leftLabel: 'Light',
                  rightLabel: 'Dark',
                  leftIcon: Icons.light_mode_rounded,
                  rightIcon: Icons.dark_mode_rounded,
                  isRightSelected: widget.isDarkMode,
                  onSelectLeft: () => widget.onThemeChanged(false),
                  onSelectRight: () => widget.onThemeChanged(true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Location Card
          _SettingsSectionCard(
            icon: Icons.location_on_rounded,
            title: 'Location Services',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Location',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: primaryText,
                                    ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Allow automatic weather updates based on GPS',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: secondaryText,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: widget.useCurrentLocation,
                      activeThumbColor: Colors.white,
                      activeTrackColor: primary,
                      onChanged: (value) async {
                        widget.onLocationToggleChanged(value);
                        await _refreshPermissionLabel();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _handleManagePermission,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manage Location Permission',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(color: primaryText),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Status: $_permissionLabel',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: secondaryText),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.open_in_new_rounded,
                          size: 18,
                          color: primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About Card
          _SettingsSectionCard(
            icon: Icons.info_rounded,
            title: 'About App',
            child: Column(
              children: [
                const _AboutRow(
                  label: 'App Name',
                  value: AppConstants.appName,
                ),
                const SizedBox(height: 12),
                const _AboutRow(
                  label: 'Version',
                  value: AppConstants.appVersion,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Weather Data Provider',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: primaryText,
                          ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        AppConstants.weatherProvider,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Footer note matching Stitch
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.14),
                ),
                child: Icon(
                  Icons.wb_sunny_rounded,
                  color: primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Crafted with care for bright skies and rainy days.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SettingsSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightSurfaceLow;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primary, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: primaryText,
                      fontSize: 17,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _SegmentedPillToggle extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final IconData? leftIcon;
  final IconData? rightIcon;
  final bool isRightSelected;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  const _SegmentedPillToggle({
    required this.leftLabel,
    required this.rightLabel,
    this.leftIcon,
    this.rightIcon,
    required this.isRightSelected,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor =
        isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final unselectedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildOption(
            context: context,
            label: leftLabel,
            icon: leftIcon,
            selected: !isRightSelected,
            primary: primary,
            unselectedText: unselectedText,
            onTap: onSelectLeft,
          ),
          _buildOption(
            context: context,
            label: rightLabel,
            icon: rightIcon,
            selected: isRightSelected,
            primary: primary,
            unselectedText: unselectedText,
            onTap: onSelectRight,
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required String label,
    required IconData? icon,
    required bool selected,
    required Color primary,
    required Color unselectedText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : unselectedText,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? Colors.white : unselectedText,
                    fontSize: 13,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;

  const _AboutRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: primaryText,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: secondaryText,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
