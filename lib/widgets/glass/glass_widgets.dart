import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'glass_container.dart';

/// Translucent Liquid Glass search input bar matching Stitch L3 My Cities & Search.
class GlassSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final ValueChanged<String>? onChanged;
  final String hintText;

  const GlassSearchBar({
    super.key,
    required this.controller,
    required this.onSubmitted,
    required this.onClear,
    this.onChanged,
    this.hintText = 'Search cities to add...',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final hintColor =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;

    return GlassContainer(
      borderRadius: 999,
      blurSigma: 14,
      surfaceColor: isDark
          ? AppColors.darkSurfaceHigh.withValues(alpha: 0.72)
          : Colors.white.withValues(alpha: 0.85),
      borderColor: isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.9),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textColor),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle:
              Theme.of(context).textTheme.bodyMedium?.copyWith(color: hintColor),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          prefixIcon: Icon(Icons.search_rounded, color: accent),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return IconButton(
                  onPressed: () => onSubmitted(controller.text),
                  tooltip: 'Search',
                  icon: Icon(Icons.arrow_forward_rounded, color: accent),
                );
              }
              return IconButton(
                onPressed: onClear,
                tooltip: 'Clear search',
                icon: Icon(Icons.close_rounded, color: hintColor),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Reusable frosted Liquid Glass metric card used across Dashboard & Details.
class GlassMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color? iconColor;
  final String? badgeText;
  final Color? badgeColor;
  final Widget? footer;
  final Color? surfaceColor;
  final Color? borderColor;
  final Color? primaryTextColor;
  final Color? mutedTextColor;
  final VoidCallback? onTap;

  const GlassMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.iconColor,
    this.badgeText,
    this.badgeColor,
    this.footer,
    this.surfaceColor,
    this.borderColor,
    this.primaryTextColor,
    this.mutedTextColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = primaryTextColor ??
        (isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText);
    final muted = mutedTextColor ??
        (isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText);
    final accent =
        iconColor ?? (isDark ? AppColors.darkPrimary : AppColors.primary);

    return GlassCard(
      onTap: onTap,
      borderRadius: 20,
      blurSigma: 12,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: muted,
                        letterSpacing: 0.7,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Icon(icon, size: 19, color: accent),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 6),
                Text(
                  badgeText!,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: badgeColor ?? accent,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: muted,
                  ),
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 8),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Reusable Liquid Glass wrapper for charts and visual analytics panels.
class GlassChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final Color? surfaceColor;
  final Color? borderColor;

  const GlassChartCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.surfaceColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final muted =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return GlassCard(
      borderRadius: 22,
      blurSigma: 14,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: fg, fontSize: 17),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Helper to present a translucent Liquid Glass modal bottom sheet.
Future<T?> showGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => GlassBottomSheet(
      child: builder(sheetContext),
    ),
  );
}

class GlassBottomSheet extends StatelessWidget {
  final Widget child;

  const GlassBottomSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: GlassContainer(
          borderRadius: 28,
          blurSigma: 22,
          surfaceColor: isDark
              ? AppColors.darkSurfaceLow.withValues(alpha: 0.9)
              : Colors.white.withValues(alpha: 0.94),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: (isDark
                          ? AppColors.darkSecondaryText
                          : AppColors.lightSecondaryText)
                      .withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
