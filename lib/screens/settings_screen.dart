import 'package:flutter/material.dart';

import '../animations/weather_animation_type.dart';
import '../models/city_model.dart';
import '../services/location_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/glass/glass_container.dart';

/// Screen 8 – Level 3 Settings matching Stitch L3
/// (`8d67c4bae3674965a46a832bf5825d89`).
///
/// Includes:
/// - Temperature Unit (°C / °F)
/// - Theme Mode (Light / Dark / System)
/// - Weather Animations & Reduced Motion toggles
/// - Notifications enable/disable & link to Notification Center
/// - Location Services toggle & permission manager
/// - Default City picker / indicator
/// - About WeatherNow (Version 3.0.0, Open-Meteo)
class SettingsScreen extends StatefulWidget {
  final bool useFahrenheit;
  final AppThemePreference themePreference;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool notificationsEnabled;
  final bool useCurrentLocation;
  final CityModel? defaultCity;
  final CityModel? activeCity;
  final LocationService locationService;
  final WeatherAnimationType? animationPreview;
  final ValueChanged<bool> onUnitChanged;
  final ValueChanged<AppThemePreference> onThemeChanged;
  final ValueChanged<bool> onAnimationsEnabledChanged;
  final ValueChanged<bool> onReducedMotionChanged;
  final ValueChanged<bool> onNotificationsEnabledChanged;
  final ValueChanged<bool> onLocationToggleChanged;
  final ValueChanged<WeatherAnimationType?>? onAnimationPreviewChanged;
  final VoidCallback? onPreviewOnHome;
  final VoidCallback onOpenNotifications;
  final VoidCallback onSelectDefaultCity;

  const SettingsScreen({
    super.key,
    required this.useFahrenheit,
    required this.themePreference,
    required this.animationsEnabled,
    required this.reducedMotion,
    required this.notificationsEnabled,
    required this.useCurrentLocation,
    required this.defaultCity,
    required this.activeCity,
    required this.locationService,
    this.animationPreview,
    required this.onUnitChanged,
    required this.onThemeChanged,
    required this.onAnimationsEnabledChanged,
    required this.onReducedMotionChanged,
    required this.onNotificationsEnabledChanged,
    required this.onLocationToggleChanged,
    this.onAnimationPreviewChanged,
    this.onPreviewOnHome,
    required this.onOpenNotifications,
    required this.onSelectDefaultCity,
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
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;
    final activeTrack =
        isDark ? AppColors.darkPrimaryContainer : AppColors.primary;
    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final mutedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    final defaultCityLabel = widget.defaultCity?.displayName ??
        widget.activeCity?.displayName ??
        'Use GPS / Not set';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Preferences Hero Banner
          GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.tune_rounded, color: accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preferences',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: primaryText),
                      ),
                      Text(
                        'Tailor your WeatherNow experience',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: mutedText),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'v${AppConstants.appVersion}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // UNITS & DISPLAY
          _GroupHeader(title: 'UNITS & DISPLAY', mutedText: mutedText),
          const SizedBox(height: 8),
          GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _SettingIcon(
                      icon: Icons.thermostat_rounded,
                      color: accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Temperature Unit',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Celsius or Fahrenheit',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                    _SegmentedPillToggle(
                      leftLabel: '°C',
                      rightLabel: '°F',
                      isRightSelected: widget.useFahrenheit,
                      onSelectLeft: () => widget.onUnitChanged(false),
                      onSelectRight: () => widget.onUnitChanged(true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const _SettingIcon(
                      icon: Icons.palette_outlined,
                      color: AppColors.tertiaryAmber,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Theme',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Select visual appearance',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ThreeWayThemeSelector(
                  selected: widget.themePreference,
                  onSelected: widget.onThemeChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // MOTION & EFFECTS
          _GroupHeader(title: 'MOTION & EFFECTS', mutedText: mutedText),
          const SizedBox(height: 8),
          GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _SettingIcon(
                      icon: Icons.air_rounded,
                      color: accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weather Animations',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Live rain, clouds & ambient glow',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.animationsEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: activeTrack,
                      onChanged: widget.onAnimationsEnabledChanged,
                    ),
                  ],
                ),
                Divider(
                  height: 22,
                  color: mutedText.withValues(alpha: 0.16),
                ),
                Row(
                  children: [
                    _SettingIcon(
                      icon: Icons.motion_photos_off_outlined,
                      color: mutedText,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reduced Motion',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Minimize background transitions & motion',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.reducedMotion,
                      activeThumbColor: Colors.white,
                      activeTrackColor: activeTrack,
                      onChanged: widget.onReducedMotionChanged,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // TEMPORARY DEV ANIMATION PREVIEW SELECTOR (Separate from live API detection)
          if (widget.onAnimationPreviewChanged != null) ...[
            _GroupHeader(
              title: 'ANIMATION PREVIEW (DEV)',
              mutedText: mutedText,
            ),
            const SizedBox(height: 8),
            GlassCard(
              borderRadius: 22,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _SettingIcon(
                        icon: Icons.auto_awesome_rounded,
                        color: AppColors.tertiaryAmber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preview Weather Atmosphere',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              widget.animationPreview == null
                                  ? 'Using live Open-Meteo detection'
                                  : 'Previewing ${widget.animationPreview!.label}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: mutedText),
                            ),
                          ],
                        ),
                      ),
                      if (widget.animationPreview != null &&
                          widget.onPreviewOnHome != null)
                        TextButton(
                          onPressed: widget.onPreviewOnHome,
                          child: Text(
                            'View Home',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PreviewChoiceChip(
                        label: 'Auto (Live)',
                        icon: Icons.sensors_rounded,
                        selected: widget.animationPreview == null,
                        accent: accent,
                        primaryText: primaryText,
                        onTap: () => widget.onAnimationPreviewChanged!(null),
                      ),
                      for (final type in WeatherAnimationType.values)
                        _PreviewChoiceChip(
                          label: type.label,
                          icon: type.icon,
                          selected: widget.animationPreview == type,
                          accent: accent,
                          primaryText: primaryText,
                          onTap: () => widget.onAnimationPreviewChanged!(type),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

          // ALERTS & LOCATION
          _GroupHeader(title: 'ALERTS & LOCATION', mutedText: mutedText),
          const SizedBox(height: 8),
          GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                InkWell(
                  onTap: widget.onOpenNotifications,
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      const _SettingIcon(
                        icon: Icons.notifications_active_outlined,
                        color: AppColors.tertiaryAmber,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notifications',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: primaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              'Rain reminders & daily forecast briefs',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: mutedText),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: widget.notificationsEnabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: activeTrack,
                        onChanged: widget.onNotificationsEnabledChanged,
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 22,
                  color: mutedText.withValues(alpha: 0.16),
                ),
                Row(
                  children: [
                    _SettingIcon(
                      icon: Icons.my_location_rounded,
                      color: accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location Services',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: primaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          InkWell(
                            onTap: _handleManagePermission,
                            child: Text(
                              'Status: $_permissionLabel • Manage',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.useCurrentLocation,
                      activeThumbColor: Colors.white,
                      activeTrackColor: activeTrack,
                      onChanged: (value) async {
                        widget.onLocationToggleChanged(value);
                        await _refreshPermissionLabel();
                      },
                    ),
                  ],
                ),
                Divider(
                  height: 22,
                  color: mutedText.withValues(alpha: 0.16),
                ),
                InkWell(
                  onTap: widget.onSelectDefaultCity,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        _SettingIcon(
                          icon: Icons.location_on_outlined,
                          color: accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Default City',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              Text(
                                'Primary startup location',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: mutedText),
                              ),
                            ],
                          ),
                        ),
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  defaultCityLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(color: accent),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: mutedText,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // ABOUT WEATHERNOW
          _GroupHeader(title: 'ABOUT WEATHERNOW', mutedText: mutedText),
          const SizedBox(height: 8),
          GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _AboutRow(
                  label: 'App Name',
                  value: AppConstants.appName,
                  primaryText: primaryText,
                  mutedText: mutedText,
                ),
                const SizedBox(height: 12),
                _AboutRow(
                  label: 'Version',
                  value: AppConstants.appVersion,
                  primaryText: primaryText,
                  mutedText: accent,
                ),
                const SizedBox(height: 12),
                _AboutRow(
                  label: 'Data Provider',
                  value: AppConstants.weatherProvider,
                  primaryText: primaryText,
                  mutedText: mutedText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final Color mutedText;

  const _GroupHeader({required this.title, required this.mutedText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: mutedText,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}

class _SettingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _SettingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _ThreeWayThemeSelector extends StatelessWidget {
  final AppThemePreference selected;
  final ValueChanged<AppThemePreference> onSelected;

  const _ThreeWayThemeSelector({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceLow.withValues(alpha: 0.85)
        : AppColors.lightSurfaceHigh;
    final activeBg = isDark
        ? AppColors.darkPrimaryContainer.withValues(alpha: 0.24)
        : AppColors.primary;
    final activeFg = isDark ? AppColors.darkPrimary : Colors.white;
    final unselectedText =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    const options = [
      (AppThemePreference.light, Icons.light_mode_rounded, 'Light'),
      (AppThemePreference.dark, Icons.dark_mode_rounded, 'Dark'),
      (AppThemePreference.system, Icons.brightness_auto_rounded, 'System'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (pref, icon, label) in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(pref),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: selected == pref ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 15,
                        color: selected == pref ? activeFg : unselectedText,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: selected == pref
                                        ? activeFg
                                        : unselectedText,
                                    fontSize: 13,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentedPillToggle extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool isRightSelected;
  final VoidCallback onSelectLeft;
  final VoidCallback onSelectRight;

  const _SegmentedPillToggle({
    required this.leftLabel,
    required this.rightLabel,
    required this.isRightSelected,
    required this.onSelectLeft,
    required this.onSelectRight,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? AppColors.darkSurfaceLow.withValues(alpha: 0.85)
        : AppColors.lightSurfaceHigh;
    final activeBg =
        isDark ? AppColors.darkPrimaryContainer : AppColors.primary;
    final activeFg = isDark ? const Color(0xFF002438) : Colors.white;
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
          GestureDetector(
            onTap: onSelectLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: !isRightSelected ? activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                leftLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: !isRightSelected ? activeFg : unselectedText,
                    ),
              ),
            ),
          ),
          GestureDetector(
            onTap: onSelectRight,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isRightSelected ? activeBg : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                rightLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isRightSelected ? activeFg : unselectedText,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;
  final Color primaryText;
  final Color mutedText;

  const _AboutRow({
    required this.label,
    required this.value,
    required this.primaryText,
    required this.mutedText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style:
              Theme.of(context).textTheme.bodyLarge?.copyWith(color: mutedText),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: primaryText,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _PreviewChoiceChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final Color primaryText;
  final VoidCallback onTap;

  const _PreviewChoiceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.primaryText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? accent.withValues(alpha: 0.24)
        : (isDark
            ? AppColors.darkSurfaceLow.withValues(alpha: 0.72)
            : AppColors.lightSurfaceHigh.withValues(alpha: 0.85));

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.65)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? accent : primaryText.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected ? accent : primaryText,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
