import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints a starry night sky with twinkling stars, a luminous full/glowing
/// moon in the upper-right sky, twilight ridge silhouette, and shooting star.
class NightBackgroundPainter extends CustomPainter {
  final double progress;
  final Color glowPrimary;
  final Color glowSecondary;

  const NightBackgroundPainter({
    required this.progress,
    required this.glowPrimary,
    required this.glowSecondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft twilight horizon wash
    final nebulaCenter = Offset(size.width * 0.5, size.height * 0.54);
    final nebulaPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glowSecondary.withValues(alpha: 0.22),
          glowPrimary.withValues(alpha: 0.10),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(
        Rect.fromCircle(center: nebulaCenter, radius: size.width * 0.85),
      );
    canvas.drawCircle(nebulaCenter, size.width * 0.85, nebulaPaint);

    // 44 twinkling stars
    for (var i = 0; i < 44; i++) {
      final twinkle = 0.25 +
          0.70 *
              (0.5 + 0.5 * math.sin(progress * 2 * math.pi * 2 + i * 0.85));
      final x = ((i * 53 + 11) % 98 + 1) / 100.0 * size.width;
      final y = ((i * 31 + 5) % 62 + 4) / 100.0 * size.height;
      final radius = (i % 5 == 0) ? 2.1 : (i.isEven ? 1.4 : 1.0);

      final starPaint = Paint()
        ..color = (i % 7 == 0 ? const Color(0xFFBAE6FD) : Colors.white)
            .withValues(alpha: twinkle.clamp(0.18, 0.96));
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }

    // Occasional subtle shooting star
    if (progress >= 0.40 && progress <= 0.48) {
      final t = (progress - 0.40) / 0.08;
      final alpha = math.sin(t * math.pi) * 0.68;
      final start = Offset(
        size.width * (0.18 + t * 0.42),
        size.height * (0.12 + t * 0.14),
      );
      final tail = Offset(start.dx - 46, start.dy - 18);
      final streak = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: alpha),
            Colors.transparent,
          ],
        ).createShader(Rect.fromPoints(start, tail))
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, tail, streak);
    }

    // Luminous moon orb in upper-right matching Clear Night reference screen
    final moonCenter = Offset(size.width * 0.78, size.height * 0.17);
    final moonPulse = 1.0 + 0.04 * math.sin(progress * 2 * math.pi);

    final moonHalo = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE0F2FE).withValues(alpha: 0.42),
          glowPrimary.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: 98 * moonPulse));
    canvas.drawCircle(moonCenter, 98 * moonPulse, moonHalo);

    const moonRadius = 30.0;
    final moonSurface = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.25),
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFE2E8F0),
          Color(0xFF94A3B8),
        ],
        stops: [0.0, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonRadius));
    canvas.drawCircle(moonCenter, moonRadius, moonSurface);

    // Dark twilight pine-ridge silhouette at bottom horizon
    paintAlpineRidge(
      canvas: canvas,
      size: size,
      ridgeColor: const Color(0xFF030816).withValues(alpha: 0.78),
      horizonRatio: 0.56,
    );
  }

  @override
  bool shouldRepaint(covariant NightBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.glowPrimary != glowPrimary ||
        oldDelegate.glowSecondary != glowSecondary;
  }
}
