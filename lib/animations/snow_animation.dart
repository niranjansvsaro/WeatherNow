import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints falling multi-depth snowflakes and a snow-dusted alpine horizon
/// ridge matching the Snow atmospheric screen.
class SnowBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  const SnowBackgroundPainter({
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final topGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE0F2FE).withValues(alpha: isDark ? 0.16 : 0.28),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.15),
          radius: size.width * 0.72,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.15),
      size.width * 0.72,
      topGlow,
    );

    paintAlpineRidge(
      canvas: canvas,
      size: size,
      ridgeColor: (isDark ? const Color(0xFF0A1D33) : const Color(0xFF1A436B))
          .withValues(alpha: 0.55),
      horizonRatio: 0.55,
      withSnowCaps: true,
    );

    const totalFlakes = 44;
    for (var i = 0; i < totalFlakes; i++) {
      final depth = i % 3;
      final speed = 1.0 + depth * 0.65;
      final t = (progress * speed + (i * 0.097)) % 1.0;

      final swayAmplitude = 10.0 + depth * 9.0;
      final sway = math.sin((t * 2 + i * 0.4) * math.pi) * swayAmplitude;
      final baseX = ((i * 61 + depth * 29) % 100) / 100.0 * size.width;
      final x = (baseX + sway + progress * (18 + depth * 12)) % size.width;
      final y = t * (size.height + 24) - 12;

      final radius = 1.4 + depth * 1.4 + (i % 2) * 0.4;
      final alpha = isDark ? (0.42 + depth * 0.20) : (0.62 + depth * 0.15);

      final flakePaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 0.96));
      if (depth == 2) {
        flakePaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
      }
      canvas.drawCircle(Offset(x, y), radius, flakePaint);
    }
  }

  @override
  bool shouldRepaint(covariant SnowBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
