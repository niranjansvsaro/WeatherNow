import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints falling raindrop particles, diagonal rain streaks, dark moody
/// hillside horizon, and soft glass reflections for [rain] and [heavyRain].
class RainBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isHeavy;
  final Color accentColor;

  const RainBackgroundPainter({
    required this.progress,
    required this.isHeavy,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft ambient glass bokeh reflections in the lower backdrop
    final bokehPositions = [
      Offset(size.width * 0.56, size.height * 0.72),
      Offset(size.width * 0.22, size.height * 0.42),
      Offset(size.width * 0.80, size.height * 0.30),
    ];
    for (var i = 0; i < bokehPositions.length; i++) {
      final drift = math.sin((progress + i * 0.3) * 2 * math.pi) * 10.0;
      final center = bokehPositions[i] + Offset(drift, -drift * 0.5);
      final radius = i == 0 ? size.width * 0.24 : size.width * 0.16;
      final bokehPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: isHeavy ? 0.14 : 0.20),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, bokehPaint);
    }

    // Subtle dark raincloud deck at top + misty forest horizon below
    final topHaze = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: isHeavy ? 0.38 : 0.22),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.35));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.35),
      topHaze,
    );

    paintHorizonHills(
      canvas: canvas,
      size: size,
      backColor: const Color(0xFF0A2A2E).withValues(alpha: 0.42),
      frontColor: const Color(0xFF071D22).withValues(alpha: 0.58),
      horizonRatio: 0.56,
    );

    // Rain streak layers (capped for smooth 60 FPS on mid-range Android)
    final dropCount = isHeavy ? 52 : 32;
    final speedFactor = isHeavy ? 9.0 : 5.5;
    final slantDx = isHeavy ? -9.0 : -4.5;

    for (var i = 0; i < dropCount; i++) {
      final depth = i % 3;
      final layerSpeed = speedFactor + depth * 1.6;
      final t = (progress * layerSpeed + (i * 0.137)) % 1.0;
      final xBase = ((i * 73 + depth * 19) % 100) / 100.0 * (size.width + 20);
      final x = xBase + t * slantDx * 1.4;
      final y = t * (size.height + 50) - 40;
      final length = (isHeavy ? 28.0 : 20.0) + depth * 7.0;

      final streakPaint = Paint()
        ..color = Colors.white.withValues(
          alpha: (isHeavy ? 0.22 : 0.16) + depth * 0.06,
        )
        ..strokeWidth = 0.9 + depth * 0.45
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(x, y),
        Offset(x + slantDx * (0.4 + depth * 0.2), y + length),
        streakPaint,
      );
    }

    // Subtle glass water droplets
    final dropletPaint = Paint()
      ..color = Colors.white.withValues(alpha: isHeavy ? 0.20 : 0.16);
    final dropletHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.35);

    const dropletCount = 10;
    for (var i = 0; i < dropletCount; i++) {
      final x = ((i * 89 + 23) % 94 + 3) / 100.0 * size.width;
      final y = ((i * 59 + 17) % 86 + 7) / 100.0 * size.height;
      final r = 1.6 + (i % 3) * 0.8;
      canvas.drawCircle(Offset(x, y), r, dropletPaint);
      canvas.drawCircle(
        Offset(x - r * 0.3, y - r * 0.3),
        r * 0.35,
        dropletHighlight,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RainBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isHeavy != isHeavy ||
        oldDelegate.accentColor != accentColor;
  }
}
