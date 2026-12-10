import 'dart:ui';

import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';

/// Core Liquid Glass frosted surface container.
///
/// Renders translucent glass layering with subtle top specular sheen, hairline
/// theme-adaptive glass border, soft layered shadow, and optional real-time
/// [BackdropFilter] blur.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final bool enableBlur;
  final Color? surfaceColor;
  final Color? borderColor;
  final Gradient? gradient;
  final double? width;
  final double? height;
  final List<BoxShadow>? boxShadow;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.blurSigma = 16,
    this.enableBlur = true,
    this.surfaceColor,
    this.borderColor,
    this.gradient,
    this.width,
    this.height,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveSurface = surfaceColor ??
        (isDark
            ? AppColors.darkSurfaceContainer.withValues(alpha: 0.68)
            : Colors.white.withValues(alpha: 0.78));
    final effectiveBorder = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.75));
    final effectiveGradient = gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            effectiveSurface,
            effectiveSurface.withValues(
              alpha: (effectiveSurface.a * 0.84).clamp(0.35, 1.0),
            ),
          ],
        );

    final effectiveShadows = boxShadow ??
        [
          BoxShadow(
            color: isDark
                ? const Color(0x73040914)
                : AppColors.primary.withValues(alpha: 0.08),
            blurRadius: isDark ? 28 : 20,
            offset: const Offset(0, 10),
          ),
        ];

    final radius = BorderRadius.circular(borderRadius);

    Widget body = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        borderRadius: radius,
        border: Border.all(color: effectiveBorder, width: 1.0),
      ),
      child: child,
    );

    if (enableBlur && !reducedMotion && blurSigma > 0) {
      body = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: body,
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: effectiveShadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: body,
      ),
    );
  }
}

/// Interactive or static Liquid Glass card wrapper built on [GlassContainer].
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final bool enableBlur;
  final Color? surfaceColor;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.blurSigma = 14,
    this.enableBlur = true,
    this.surfaceColor,
    this.borderColor,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final inner = onTap != null
        ? Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          )
        : Padding(
            padding: padding,
            child: child,
          );

    return GlassContainer(
      margin: margin,
      padding: EdgeInsets.zero,
      borderRadius: borderRadius,
      blurSigma: blurSigma,
      enableBlur: enableBlur,
      surfaceColor: surfaceColor,
      borderColor: borderColor,
      gradient: gradient,
      child: inner,
    );
  }
}
