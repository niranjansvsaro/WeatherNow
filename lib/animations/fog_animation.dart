import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cloud_animation.dart';

/// Paints slow-moving layered mist ribbons across distant mountain silhouettes
/// matching the Fog / Mist atmospheric screen.
class FogBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  const FogBackgroundPainter({
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final horizonGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE2E8F0).withValues(alpha: isDark ? 0.16 : 0.30),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.22),
          radius: size.width * 0.85,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.22),
      size.width * 0.85,
      horizonGlow,
    );

    // Misty distant mountain hills
    paintHorizonHills(
      canvas: canvas,
      size: size,
      backColor: (isDark ? const Color(0xFF142A36) : const Color(0xFF334E5E))
          .withValues(alpha: 0.45),
      frontColor: (isDark ? const Color(0xFF0E202A) : const Color(0xFF253C4A))
          .withValues(alpha: 0.55),
      horizonRatio: 0.53,
    );

    // 6 drifting translucent fog layers
    for (var i = 0; i < 6; i++) {
      final dir = i.isEven ? 1.0 : -1.0;
      final speed = 0.28 + (i % 3) * 0.12;
      final offsetRatio = ((progress * speed * dir + i * 0.23) % 1.0);
      final cx = (offsetRatio * 1.4 - 0.2) * size.width;
      final cy = size.height * (0.18 + i * 0.11);
      final bandWidth = size.width * (1.05 + (i % 2) * 0.35);
      final bandHeight = size.height * (0.14 + (i % 3) * 0.04);

      final breath =
          0.75 + 0.25 * math.sin((progress * 2 + i * 0.5) * math.pi);
      final fogColor = (isDark
              ? const Color(0xFFCBD5E1)
              : const Color(0xFFF8FAFC))
          .withValues(alpha: (isDark ? 0.12 : 0.28) * breath);

      final fogPaint = Paint()
        ..color = fogColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: bandWidth,
          height: bandHeight,
        ),
        fogPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant FogBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
