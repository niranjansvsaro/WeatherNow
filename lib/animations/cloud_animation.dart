import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared helper painting soft multi-puff atmospheric cloud silhouettes across
/// weather environments.
void paintSoftCloudLayer({
  required Canvas canvas,
  required Size size,
  required double progress,
  required int cloudCount,
  required double speedMultiplier,
  required double verticalStart,
  required double verticalStep,
  required double baseScale,
  required Color color,
}) {
  final paint = Paint()
    ..color = color
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

  for (var i = 0; i < cloudCount; i++) {
    final seed = (i * 0.37) % 1.0;
    final horizontalSpan = size.width + 280;
    final x = ((progress * speedMultiplier + seed) % 1.0) * horizontalSpan - 140;
    final y = size.height * (verticalStart + (i * verticalStep) % 0.52);
    final w = (165.0 + (i % 3) * 48.0) * baseScale;
    final h = w * 0.34;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      paint,
    );
    canvas.drawCircle(
      Offset(x - w * 0.18, y - h * 0.28),
      h * 0.52,
      paint,
    );
    canvas.drawCircle(
      Offset(x + w * 0.14, y - h * 0.34),
      h * 0.62,
      paint,
    );
  }
}

/// Shared subtle layered rolling horizon hills for outdoor daytime skies.
void paintHorizonHills({
  required Canvas canvas,
  required Size size,
  required Color backColor,
  required Color frontColor,
  double horizonRatio = 0.58,
}) {
  final y0 = size.height * horizonRatio;
  final backPath = Path()
    ..moveTo(0, size.height)
    ..lineTo(0, y0)
    ..quadraticBezierTo(size.width * 0.25, y0 - 38, size.width * 0.55, y0 - 8)
    ..quadraticBezierTo(size.width * 0.82, y0 + 18, size.width, y0 - 28)
    ..lineTo(size.width, size.height)
    ..close();
  canvas.drawPath(backPath, Paint()..color = backColor);

  final frontPath = Path()
    ..moveTo(0, size.height)
    ..lineTo(0, y0 + 26)
    ..quadraticBezierTo(size.width * 0.34, y0 - 12, size.width * 0.68, y0 + 20)
    ..quadraticBezierTo(size.width * 0.88, y0 + 36, size.width, y0 + 4)
    ..lineTo(size.width, size.height)
    ..close();
  canvas.drawPath(frontPath, Paint()..color = frontColor);
}

/// Shared pine/mountain horizon silhouette used for Clear Night & Snow skies.
void paintAlpineRidge({
  required Canvas canvas,
  required Size size,
  required Color ridgeColor,
  double horizonRatio = 0.55,
  bool withSnowCaps = false,
}) {
  final y = size.height * horizonRatio;
  final ridge = Path()
    ..moveTo(0, size.height)
    ..lineTo(0, y + 18)
    ..lineTo(size.width * 0.18, y - 24)
    ..lineTo(size.width * 0.36, y + 8)
    ..lineTo(size.width * 0.58, y - 34)
    ..lineTo(size.width * 0.78, y + 4)
    ..lineTo(size.width, y - 18)
    ..lineTo(size.width, size.height)
    ..close();
  canvas.drawPath(ridge, Paint()..color = ridgeColor);

  if (withSnowCaps) {
    final capPaint = Paint()..color = Colors.white.withValues(alpha: 0.24);
    final cap1 = Path()
      ..moveTo(size.width * 0.18, y - 24)
      ..lineTo(size.width * 0.11, y - 4)
      ..lineTo(size.width * 0.25, y - 6)
      ..close();
    final cap2 = Path()
      ..moveTo(size.width * 0.58, y - 34)
      ..lineTo(size.width * 0.49, y - 10)
      ..lineTo(size.width * 0.66, y - 12)
      ..close();
    canvas.drawPath(cap1, capPaint);
    canvas.drawPath(cap2, capPaint);
  }
}

/// Paints either a Partly Cloudy sky (bright sun peeking through moving clouds)
/// or a Cloudy overcast sky (layered drifting volumetric cloud banks).
class CloudBackgroundPainter extends CustomPainter {
  final double progress;
  final bool partlyCloudy;
  final bool isDark;
  final Color glowPrimary;

  const CloudBackgroundPainter({
    required this.progress,
    required this.partlyCloudy,
    required this.isDark,
    required this.glowPrimary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (partlyCloudy) {
      final pulse = 1.0 + 0.05 * math.sin(progress * 2 * math.pi);
      final sunCenter = Offset(size.width * 0.66, size.height * 0.17);
      final sunGlow = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.50 : 0.90),
            const Color(0xFFFDE047).withValues(alpha: isDark ? 0.30 : 0.60),
            glowPrimary.withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const [0.0, 0.24, 0.55, 1.0],
        ).createShader(
          Rect.fromCircle(center: sunCenter, radius: size.width * 0.48 * pulse),
        );
      canvas.drawCircle(sunCenter, size.width * 0.48 * pulse, sunGlow);
    } else {
      final lightDrift = math.sin(progress * 2 * math.pi) * size.width * 0.12;
      final diffuseCenter =
          Offset(size.width * 0.5 + lightDrift, size.height * 0.20);
      final diffusePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.14 : 0.32),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: diffuseCenter, radius: size.width * 0.72),
        );
      canvas.drawCircle(diffuseCenter, size.width * 0.72, diffusePaint);
    }

    paintSoftCloudLayer(
      canvas: canvas,
      size: size,
      progress: progress,
      cloudCount: partlyCloudy ? 4 : 6,
      speedMultiplier: 0.24,
      verticalStart: 0.10,
      verticalStep: 0.11,
      baseScale: 1.15,
      color: Colors.white.withValues(
        alpha: partlyCloudy
            ? (isDark ? 0.18 : 0.44)
            : (isDark ? 0.16 : 0.34),
      ),
    );

    paintSoftCloudLayer(
      canvas: canvas,
      size: size,
      progress: (progress + 0.45) % 1.0,
      cloudCount: partlyCloudy ? 3 : 5,
      speedMultiplier: 0.42,
      verticalStart: 0.20,
      verticalStep: 0.12,
      baseScale: 1.32,
      color: (isDark ? const Color(0xFF94A3B8) : Colors.white).withValues(
        alpha: partlyCloudy
            ? (isDark ? 0.20 : 0.50)
            : (isDark ? 0.22 : 0.38),
      ),
    );

    if (partlyCloudy) {
      paintHorizonHills(
        canvas: canvas,
        size: size,
        backColor: const Color(0xFF0E3A5E).withValues(alpha: 0.36),
        frontColor: const Color(0xFF0A2742).withValues(alpha: 0.48),
        horizonRatio: 0.56,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CloudBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.partlyCloudy != partlyCloudy ||
        oldDelegate.isDark != isDark ||
        oldDelegate.glowPrimary != glowPrimary;
  }
}
