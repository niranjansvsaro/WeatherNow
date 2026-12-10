import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'glass_container.dart';

/// Pill-shaped Liquid Glass action button.
class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final EdgeInsetsGeometry padding;

  const GlassButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.isPrimary = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryFill =
        isDark ? AppColors.darkPrimaryContainer : AppColors.primary;
    final textColor = isPrimary
        ? (isDark ? const Color(0xFF002438) : Colors.white)
        : (isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText);

    return GlassContainer(
      borderRadius: 999,
      blurSigma: 12,
      surfaceColor: isPrimary
          ? primaryFill.withValues(alpha: isDark ? 0.92 : 0.95)
          : (isDark
              ? AppColors.darkSurfaceHigh.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.85)),
      borderColor: isPrimary
          ? Colors.white.withValues(alpha: 0.32)
          : (isDark
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.lightBorder),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: textColor),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular translucent Liquid Glass icon button with optional notification dot.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showBadge;
  final bool isLoading;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 42,
    this.iconColor,
    this.backgroundColor,
    this.showBadge = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = iconColor ??
        (isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText);
    final bg = backgroundColor ??
        (isDark
            ? AppColors.darkSurfaceHigh.withValues(alpha: 0.65)
            : Colors.white.withValues(alpha: 0.72));

    final button = GlassContainer(
      width: size,
      height: size,
      borderRadius: 999,
      blurSigma: 10,
      enableBlur: false,
      surfaceColor: bg,
      borderColor: isDark
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.white.withValues(alpha: 0.8),
      boxShadow: const [],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          customBorder: const CircleBorder(),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                )
              else
                Icon(icon, color: fg, size: size * 0.48),
              if (showBadge && !isLoading)
                Positioned(
                  top: size * 0.2,
                  right: size * 0.22,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tertiaryAmber,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
