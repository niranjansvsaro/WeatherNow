import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints a vivid sunlit atmosphere matching the Sunny screen: glowing sun in
/// the upper-right sky, soft volumetric rays, fluffy drifting clouds, and a
/// gentle sunlit horizon ridge along the lower third.
class SunnyBackgroundPainter extends CustomPainter {
  final double progress;
  final Color glowPrimary;
  final Color glowSecondary;
  final bool isDark;

  const SunnyBackgroundPainter({
    required this.progress,
    required this.glowPrimary,
    required this.glowSecondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = 1.0 + 0.06 * math.sin(progress * 2 * math.pi);
    final sunCenter = Offset(size.width * 0.80, size.height * 0.16);

    // Wide radiant solar bloom
    final skyWash = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFBE0).withValues(alpha: isDark ? 0.50 : 0.88),
          glowPrimary.withValues(alpha: isDark ? 0.34 : 0.56),
          glowSecondary.withValues(alpha: 0.14),
          Colors.transparent,
        ],
        stops: const [0.0, 0.24, 0.58, 1.0],
      ).createShader(
        Rect.fromCircle(center: sunCenter, radius: size.width * 0.85 * pulse),
      );
    canvas.drawCircle(sunCenter, size.width * 0.85 * pulse, skyWash);

    // Subtle sweeping sun beams fanning diagonally down-left
    const rayCount = 6;
    final raySweep = math.sin(progress * 2 * math.pi) * 0.05;
    for (var i = 0; i < rayCount; i++) {
      final baseAngle = 2.05 + i * 0.21 + raySweep;
      const spread = 0.05;
      final rayLen = size.height * 0.72;
      final p1 = Offset(
        sunCenter.dx + math.cos(baseAngle - spread) * rayLen,
        sunCenter.dy + math.sin(baseAngle - spread) * rayLen,
      );
      final p2 = Offset(
        sunCenter.dx + math.cos(baseAngle + spread) * rayLen,
        sunCenter.dy + math.sin(baseAngle + spread) * rayLen,
      );
      final path = Path()
        ..moveTo(sunCenter.dx, sunCenter.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();

      final rayAlpha = (isDark ? 0.06 : 0.14) *
          (0.65 + 0.35 * math.sin((progress * 2 + i * 0.35) * math.pi));
      canvas.drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            center: Alignment.topRight,
            colors: [
              const Color(0xFFFFF8D6).withValues(alpha: rayAlpha),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: sunCenter, radius: rayLen)),
      );
    }

    // Crisp sun core
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          const Color(0xFFFFDE59).withValues(alpha: 0.92),
          const Color(0xFFF59E0B).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 52 * pulse));
    canvas.drawCircle(sunCenter, 52 * pulse, corePaint);

    // Puffy drifting cumulus clouds along mid sky
    paintSoftCloudLayer(
      canvas: canvas,
      size: size,
      progress: progress,
      cloudCount: 4,
      speedMultiplier: 0.22,
      verticalStart: 0.32,
      verticalStep: 0.08,
      baseScale: 1.05,
      color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.42),
    );

    // Distant coastal hillside silhouette at lower horizon
    paintHorizonHills(
      canvas: canvas,
      size: size,
      backColor: (isDark ? const Color(0xFF0A241E) : const Color(0xFF1E5631))
          .withValues(alpha: 0.38),
      frontColor: (isDark ? const Color(0xFF071A17) : const Color(0xFF144225))
          .withValues(alpha: 0.52),
      horizonRatio: 0.56,
    );
  }

  @override
  bool shouldRepaint(covariant SunnyBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.glowPrimary != glowPrimary ||
        oldDelegate.glowSecondary != glowSecondary ||
        oldDelegate.isDark != isDark;
  }
}
