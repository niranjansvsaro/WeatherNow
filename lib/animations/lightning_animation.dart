import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';
import 'rain_animation.dart';

/// Paints a dramatic thunderstorm atmosphere matching the Thunderstorm panel:
/// dark billowing storm clouds, radiant upper-right forked lightning flashes,
/// brief sky illumination, and dense rainfall.
class ThunderstormBackgroundPainter extends CustomPainter {
  final double progress;
  final Color accentColor;

  const ThunderstormBackgroundPainter({
    required this.progress,
    required this.accentColor,
  });

  double _flashIntensity() {
    if (progress >= 0.18 && progress <= 0.24) {
      final local = (progress - 0.18) / 0.06;
      return math.sin(local * math.pi);
    }
    if (progress >= 0.64 && progress <= 0.72) {
      final local = (progress - 0.64) / 0.08;
      return (math.sin(local * math.pi * 2).abs() * (1.0 - local * 0.25))
          .clamp(0.0, 1.0);
    }
    return 0.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final flash = _flashIntensity();

    // Ambient storm corona in upper-right behind clouds
    final stormCrown = Offset(size.width * 0.78, size.height * 0.16);
    final crownGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFC4B5FD).withValues(alpha: 0.18 + flash * 0.42),
          const Color(0xFF6366F1).withValues(alpha: 0.10 + flash * 0.22),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: stormCrown, radius: size.width * 0.65),
      );
    canvas.drawCircle(stormCrown, size.width * 0.65, crownGlow);

    if (flash > 0.01) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = const Color(0xFFE0E7FF).withValues(alpha: flash * 0.20),
      );
    }

    // Dark billowing storm clouds
    paintSoftCloudLayer(
      canvas: canvas,
      size: size,
      progress: progress,
      cloudCount: 5,
      speedMultiplier: 0.45,
      verticalStart: 0.06,
      verticalStep: 0.09,
      baseScale: 1.38,
      color: Color.lerp(
        const Color(0xFF1E293B),
        const Color(0xFFCBD5E1),
        flash * 0.55,
      )!
          .withValues(alpha: 0.52),
    );

    // Forked lightning bolt (subtle persistent discharge + bright strike surge)
    final boltAlpha = (0.35 + flash * 0.65).clamp(0.0, 1.0);
    final originX = size.width * 0.78;
    final boltPath = Path()
      ..moveTo(originX, size.height * 0.08)
      ..lineTo(originX - 20, size.height * 0.18)
      ..lineTo(originX + 10, size.height * 0.23)
      ..lineTo(originX - 26, size.height * 0.35)
      ..lineTo(originX - 4, size.height * 0.43);

    final branchPath = Path()
      ..moveTo(originX - 20, size.height * 0.18)
      ..lineTo(originX - 52, size.height * 0.27)
      ..moveTo(originX + 10, size.height * 0.23)
      ..lineTo(originX + 42, size.height * 0.31);

    final outerGlow = Paint()
      ..color = const Color(0xFFA5B4FC).withValues(alpha: boltAlpha * 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final coreBolt = Paint()
      ..color = Colors.white.withValues(alpha: boltAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(boltPath, outerGlow);
    canvas.drawPath(branchPath, outerGlow);
    canvas.drawPath(boltPath, coreBolt);
    canvas.drawPath(branchPath, coreBolt);

    RainBackgroundPainter(
      progress: progress,
      isHeavy: true,
      accentColor: accentColor,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant ThunderstormBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}
