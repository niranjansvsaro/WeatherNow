import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints a bright breezy sky matching the Windy screen: fast-moving clouds,
/// flowing wind-current ribbons, and vibrant floating green leaves.
class WindBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  final Color accentColor;

  const WindBackgroundPainter({
    required this.progress,
    required this.isDark,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    paintSoftCloudLayer(
      canvas: canvas,
      size: size,
      progress: progress,
      cloudCount: 5,
      speedMultiplier: 1.15,
      verticalStart: 0.08,
      verticalStep: 0.11,
      baseScale: 1.18,
      color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.36),
    );

    paintHorizonHills(
      canvas: canvas,
      size: size,
      backColor: (isDark ? const Color(0xFF0A2622) : const Color(0xFF1E5631))
          .withValues(alpha: 0.34),
      frontColor: (isDark ? const Color(0xFF071C19) : const Color(0xFF144225))
          .withValues(alpha: 0.45),
      horizonRatio: 0.57,
    );

    // Sweeping wind-current ribbons
    const ribbonCount = 5;
    for (var i = 0; i < ribbonCount; i++) {
      final t = (progress * 1.8 + i * 0.22) % 1.0;
      final baseY = size.height * (0.16 + i * 0.11);
      final startX = (t * 1.5 - 0.35) * size.width;
      final ribbonWidth = 120.0 + (i % 3) * 35.0;

      final path = Path()..moveTo(startX, baseY);
      path.cubicTo(
        startX + ribbonWidth * 0.35,
        baseY - 12,
        startX + ribbonWidth * 0.65,
        baseY + 12,
        startX + ribbonWidth,
        baseY - 4,
      );

      final fade = math.sin(t * math.pi).clamp(0.0, 1.0);
      final windPaint = Paint()
        ..color = Colors.white.withValues(alpha: (isDark ? 0.18 : 0.34) * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, windPaint);
    }

    // Vibrant green floating leaves drifting across the frame
    const leafCount = 12;
    for (var i = 0; i < leafCount; i++) {
      final t = (progress * 2.1 + i * 0.11) % 1.0;
      final x = (1.12 - t * 1.24) * size.width;
      final wave = math.sin(t * 4 * math.pi + i) * 20.0;
      final y = size.height * (0.10 + (i * 0.048) % 0.44) + wave;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(-t * 4 * math.pi + i * 0.7);
      final leafPaint = Paint()
        ..color = (i.isEven ? const Color(0xFF4ADE80) : const Color(0xFF22C55E))
            .withValues(alpha: isDark ? 0.65 : 0.82);
      final leafPath = Path()
        ..moveTo(-9, 0)
        ..quadraticBezierTo(0, -6, 9, 0)
        ..quadraticBezierTo(0, 6, -9, 0)
        ..close();
      canvas.drawPath(leafPath, leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant WindBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.accentColor != accentColor;
  }
}
