import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'glass_container.dart';

/// Floating 4-tab Liquid Glass bottom navigation bar matching Stitch L3:
/// 1. Home, 2. Forecast, 3. My Cities, 4. Settings.
class GlassNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GlassNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark
        ? AppColors.darkSurfaceHigh.withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.86);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.9);
    final activePillBg = isDark
        ? AppColors.darkPrimaryContainer.withValues(alpha: 0.22)
        : AppColors.primary.withValues(alpha: 0.14);
    final activeFg = isDark ? AppColors.darkPrimary : AppColors.primary;
    final inactiveFg =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    const tabs = [
      (Icons.home_rounded, Icons.home_outlined, 'Home'),
      (Icons.calendar_today_rounded, Icons.calendar_today_outlined, 'Forecast'),
      (Icons.location_city_rounded, Icons.location_city_outlined, 'My Cities'),
      (Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: GlassContainer(
          height: 68,
          borderRadius: 999,
          blurSigma: 20,
          surfaceColor: barBg,
          borderColor: borderColor,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _GlassNavItem(
                    icon: currentIndex == i ? tabs[i].$1 : tabs[i].$2,
                    label: tabs[i].$3,
                    selected: currentIndex == i,
                    activeBg: activePillBg,
                    activeFg: activeFg,
                    inactiveFg: inactiveFg,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeFg;
  final Color inactiveFg;
  final VoidCallback onTap;

  const _GlassNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeFg,
    required this.inactiveFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? activeFg : inactiveFg;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: double.infinity,
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 21),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontSize: 10.5,
                      letterSpacing: 0.1,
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
