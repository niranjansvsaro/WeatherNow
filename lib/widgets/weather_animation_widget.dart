import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/weather_code_helper.dart';

/// Reusable animated weather illustration supporting SUNNY, PARTLY CLOUDY,
/// CLOUDY, RAINY, THUNDERSTORM, SNOWY, and NIGHT conditions.
///
/// Automatically pauses its [AnimationController] when [isActive] is false,
/// when animations are disabled, when reduced motion is enabled, or when the
/// app moves to the background.
class WeatherAnimationWidget extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final double size;
  final bool animationsEnabled;
  final bool reducedMotion;
  final bool isActive;

  const WeatherAnimationWidget({
    super.key,
    required this.weatherCode,
    required this.isDay,
    this.size = 152,
    this.animationsEnabled = true,
    this.reducedMotion = false,
    this.isActive = true,
  });

  @override
  State<WeatherAnimationWidget> createState() => _WeatherAnimationWidgetState();
}

class _WeatherAnimationWidgetState extends State<WeatherAnimationWidget>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _appInForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant WeatherAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationsEnabled != widget.animationsEnabled ||
        oldWidget.reducedMotion != widget.reducedMotion ||
        oldWidget.isActive != widget.isActive) {
      _syncAnimationState();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground != _appInForeground) {
      _appInForeground = foreground;
      _syncAnimationState();
    }
  }

  bool get _shouldAnimate {
    if (!widget.animationsEnabled || widget.reducedMotion || !widget.isActive) {
      return false;
    }
    if (!_appInForeground) return false;
    if (MediaQuery.disableAnimationsOf(context)) return false;
    return true;
  }

  void _syncAnimationState() {
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visualType = WeatherCodeHelper.visualTypeFor(
      widget.weatherCode,
      isDay: widget.isDay,
    );

    return SizedBox(
      width: widget.size,
      height: widget.size * 0.88,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = _shouldAnimate ? _controller.value : 0.15;
          return CustomPaint(
            painter: _WeatherIllustrationPainter(
              visualType: visualType,
              progress: progress,
              isDay: widget.isDay,
            ),
          );
        },
      ),
    );
  }
}

class _WeatherIllustrationPainter extends CustomPainter {
  final WeatherVisualType visualType;
  final double progress;
  final bool isDay;

  const _WeatherIllustrationPainter({
    required this.visualType,
    required this.progress,
    required this.isDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (visualType) {
      case WeatherVisualType.sunny:
        _paintSunny(canvas, size, Offset(size.width * 0.5, size.height * 0.48),
            size.width * 0.24);
        break;
      case WeatherVisualType.partlyCloudy:
        _paintSunny(canvas, size, Offset(size.width * 0.6, size.height * 0.36),
            size.width * 0.18);
        final drift = math.sin(progress * 2 * math.pi) * (size.width * 0.04);
        _paintCloud(
          canvas,
          Offset(size.width * 0.45 + drift, size.height * 0.62),
          size.width * 0.58,
          topColor: const Color(0xFFE8EEFF),
          bottomColor: const Color(0xFF93C5FD),
        );
        break;
      case WeatherVisualType.cloudy:
        final backDrift =
            math.sin(progress * 2 * math.pi) * (size.width * 0.05);
        final frontDrift =
            math.cos(progress * 2 * math.pi) * (size.width * 0.04);
        _paintCloud(
          canvas,
          Offset(size.width * 0.58 + backDrift, size.height * 0.42),
          size.width * 0.48,
          topColor: const Color(0xB3E2E8F0),
          bottomColor: const Color(0x9994A3B8),
        );
        _paintCloud(
          canvas,
          Offset(size.width * 0.44 + frontDrift, size.height * 0.62),
          size.width * 0.60,
          topColor: const Color(0xFFF1F5F9),
          bottomColor: const Color(0xFF94A3B8),
        );
        break;
      case WeatherVisualType.rainy:
        final drift = math.sin(progress * 2 * math.pi) * (size.width * 0.03);
        _paintRain(canvas, size, isStorm: false);
        _paintCloud(
          canvas,
          Offset(size.width * 0.5 + drift, size.height * 0.44),
          size.width * 0.62,
          topColor: const Color(0xFFCBD5E1),
          bottomColor: const Color(0xFF60A5FA),
        );
        break;
      case WeatherVisualType.thunderstorm:
        final drift = math.sin(progress * 2 * math.pi) * (size.width * 0.03);
        _paintLightningFlash(canvas, size);
        _paintRain(canvas, size, isStorm: true);
        _paintCloud(
          canvas,
          Offset(size.width * 0.5 + drift, size.height * 0.42),
          size.width * 0.64,
          topColor: const Color(0xFF94A3B8),
          bottomColor: const Color(0xFF334155),
        );
        _paintLightningBolt(canvas, size);
        break;
      case WeatherVisualType.snowy:
        final drift = math.sin(progress * 2 * math.pi) * (size.width * 0.03);
        _paintSnow(canvas, size);
        _paintCloud(
          canvas,
          Offset(size.width * 0.5 + drift, size.height * 0.44),
          size.width * 0.60,
          topColor: const Color(0xFFFFFFFF),
          bottomColor: const Color(0xFFBAE6FD),
        );
        break;
      case WeatherVisualType.night:
        _paintNight(canvas, size);
        break;
    }
  }

  void _paintSunny(Canvas canvas, Size size, Offset center, double radius) {
    final pulse = 1.0 + 0.08 * math.sin(progress * 2 * math.pi);

    // Outer radiant corona glow
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x88F9BD22),
          const Color(0x22F9BD22),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: radius * 1.9 * pulse),
      );
    canvas.drawCircle(center, radius * 1.9 * pulse, haloPaint);

    // Slowly rotating rays
    final rayPaint = Paint()
      ..color = const Color(0xFFF9BD22)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final rotation = progress * 2 * math.pi;
    const rayCount = 8;
    for (var i = 0; i < rayCount; i++) {
      final angle = rotation + (i * (2 * math.pi / rayCount));
      final start = Offset(
        center.dx + math.cos(angle) * (radius * 1.24),
        center.dy + math.sin(angle) * (radius * 1.24),
      );
      final end = Offset(
        center.dx + math.cos(angle) * (radius * 1.54),
        center.dy + math.sin(angle) * (radius * 1.54),
      );
      canvas.drawLine(start, end, rayPaint);
    }

    // Core sun orb
    final sunPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        colors: const [
          Color(0xFFFFF3C4),
          Color(0xFFF9BD22),
          Color(0xFFF59E0B),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, sunPaint);
  }

  void _paintCloud(
    Canvas canvas,
    Offset center,
    double width, {
    required Color topColor,
    required Color bottomColor,
  }) {
    final h = width * 0.45;
    final left = center.dx - width / 2;
    final bottom = center.dy + h * 0.35;

    final path = Path()
      ..moveTo(left + width * 0.2, bottom)
      ..lineTo(left + width * 0.82, bottom)
      ..arcToPoint(
        Offset(left + width * 0.84, bottom - h * 0.56),
        radius: Radius.circular(h * 0.28),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.44, bottom - h * 0.86),
        radius: Radius.circular(h * 0.42),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.16, bottom - h * 0.46),
        radius: Radius.circular(h * 0.32),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(left + width * 0.2, bottom),
        radius: Radius.circular(h * 0.23),
        clockwise: false,
      )
      ..close();

    final rect = path.getBounds();
    final cloudPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(rect);

    canvas.drawShadow(path, const Color(0x33000000), 8, true);
    canvas.drawPath(path, cloudPaint);

    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawPath(path, rimPaint);
  }

  void _paintRain(Canvas canvas, Size size, {required bool isStorm}) {
    final dropPaint = Paint()
      ..color = (isStorm ? const Color(0xFF93C5FD) : const Color(0xFF7BD0FF))
          .withValues(alpha: 0.85)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const dropCount = 9;
    for (var i = 0; i < dropCount; i++) {
      final t = (progress * 3.0 + i / dropCount) % 1.0;
      final x = size.width * (0.24 + (i / (dropCount - 1)) * 0.52);
      final yStart = size.height * 0.56 + t * (size.height * 0.34);
      final dropLen = size.height * 0.09;
      canvas.drawLine(
        Offset(x, yStart),
        Offset(x - 3, yStart + dropLen),
        dropPaint,
      );
    }
  }

  void _paintLightningFlash(Canvas canvas, Size size) {
    // Brief subtle atmospheric flash around progress 0.35 and 0.78
    final flashWindow = (progress > 0.33 && progress < 0.37) ||
        (progress > 0.76 && progress < 0.79);
    if (!flashWindow) return;

    final flashPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x88FEF08A),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.55),
          radius: size.width * 0.45,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.55),
      size.width * 0.45,
      flashPaint,
    );
  }

  void _paintLightningBolt(Canvas canvas, Size size) {
    final boltActive = (progress > 0.31 && progress < 0.40) ||
        (progress > 0.74 && progress < 0.82);
    final boltPaint = Paint()
      ..color = boltActive ? const Color(0xFFFDE047) : const Color(0x99F9BD22)
      ..style = PaintingStyle.fill;

    final cx = size.width * 0.52;
    final top = size.height * 0.56;
    final bolt = Path()
      ..moveTo(cx + 4, top)
      ..lineTo(cx - 8, top + size.height * 0.16)
      ..lineTo(cx + 1, top + size.height * 0.16)
      ..lineTo(cx - 7, top + size.height * 0.34)
      ..lineTo(cx + 11, top + size.height * 0.11)
      ..lineTo(cx + 1, top + size.height * 0.11)
      ..close();

    canvas.drawPath(bolt, boltPaint);
  }

  void _paintSnow(Canvas canvas, Size size) {
    final flakePaint = Paint()..color = Colors.white.withValues(alpha: 0.92);
    const flakeCount = 10;
    for (var i = 0; i < flakeCount; i++) {
      final t = (progress * 1.5 + i / flakeCount) % 1.0;
      final sway = math.sin((t * 2 + i) * math.pi) * 6.0;
      final x = size.width * (0.24 + (i / (flakeCount - 1)) * 0.52) + sway;
      final y = size.height * 0.56 + t * (size.height * 0.36);
      canvas.drawCircle(Offset(x, y), 2.6 + (i % 2) * 1.0, flakePaint);
    }
  }

  void _paintNight(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.52, size.height * 0.48);
    final radius = size.width * 0.22;

    // Moon halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0x55A78BFA),
          const Color(0x227BD0FF),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2.1));
    canvas.drawCircle(center, radius * 2.1, haloPaint);

    // Twinkling stars
    const starPositions = [
      Offset(0.20, 0.24),
      Offset(0.80, 0.22),
      Offset(0.26, 0.72),
      Offset(0.78, 0.68),
      Offset(0.42, 0.16),
      Offset(0.86, 0.46),
    ];

    for (var i = 0; i < starPositions.length; i++) {
      final alpha =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin(progress * 2 * math.pi + i * 1.3));
      final starPaint = Paint()
        ..color = const Color(0xFFE0E7FF).withValues(alpha: alpha);
      final pos = Offset(
        size.width * starPositions[i].dx,
        size.height * starPositions[i].dy,
      );
      canvas.drawCircle(pos, i.isEven ? 2.4 : 1.7, starPaint);
    }

    // Crescent moon using difference path
    final fullCircle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + radius * 0.42, center.dy - radius * 0.22),
          radius: radius * 0.86,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, fullCircle, cutout);

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFEF9C3), Color(0xFFDBEAFE)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(crescent, moonPaint);
  }

  @override
  bool shouldRepaint(covariant _WeatherIllustrationPainter oldDelegate) {
    return oldDelegate.visualType != visualType ||
        oldDelegate.progress != progress ||
        oldDelegate.isDay != isDay;
  }
}
