import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

final Stopwatch _clock = Stopwatch()..start();

class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: _BasePainter())),
        RepaintBoundary(child: CustomPaint(painter: _OrbPainter(_ticker))),
        const RepaintBoundary(child: CustomPaint(painter: _DotPainter())),
        widget.child,
      ],
    );
  }
}

class _BasePainter extends CustomPainter {
  const _BasePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pageBg, Color(0xFFE9EFFD)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Orb {
  const _Orb({
    required this.x,
    required this.y,
    required this.driftX,
    required this.driftY,
    required this.radius,
    required this.color,
    required this.alpha,
    this.loopsX = 1,
    this.loopsY = 1,
    this.phase = 0,
  });

  final double x;
  final double y;
  final double driftX;
  final double driftY;
  final double radius;
  final Color color;
  final int alpha;
  final int loopsX;
  final int loopsY;
  final double phase;
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const double _loopSeconds = 60;

  static const List<_Orb> _orbs = [
    _Orb(x: 0.80, y: 0.80, driftX: 0.10, driftY: 0.08, radius: 0.42, color: blue, alpha: 52),
    _Orb(
      x: 0.15,
      y: 0.70,
      driftX: 0.08,
      driftY: 0.10,
      radius: 0.34,
      color: Color(0xFF3B82F6),
      alpha: 40,
      loopsY: 2,
      phase: 0.3,
    ),
    _Orb(
      x: 0.25,
      y: 0.95,
      driftX: 0.10,
      driftY: 0.05,
      radius: 0.26,
      color: starOn,
      alpha: 30,
      loopsX: 2,
      phase: 0.6,
    ),
    _Orb(x: 0.55, y: 0.55, driftX: 0.12, driftY: 0.08, radius: 0.30, color: blue, alpha: 30, phase: 0.55),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = (((_clock.elapsedMilliseconds / 1000) % _loopSeconds)) / _loopSeconds;
    final unit = (size.width + size.height) / 2;

    for (final orb in _orbs) {
      final angleX = 2 * math.pi * (t * orb.loopsX + orb.phase);
      final angleY = 2 * math.pi * (t * orb.loopsY + orb.phase);
      final center = Offset(
        size.width * (orb.x + orb.driftX * math.sin(angleX)),
        size.height * (orb.y + orb.driftY * math.cos(angleY)),
      );
      final radius = unit * orb.radius;
      final shader = RadialGradient(
        colors: [orb.color.withAlpha(orb.alpha), orb.color.withAlpha(0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, Paint()..shader = shader);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => oldDelegate.animation != animation;
}

class _DotPainter extends CustomPainter {
  const _DotPainter();

  static const double _gap = 26;
  static const double _dotRadius = 1.3;
  static const int _dotAlpha = 70;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.longestSide;
    final focus = Offset(size.width, size.height);
    final dot = Paint();
    for (double y = _gap / 2; y < size.height; y += _gap) {
      final vertical = (y / (size.height * 0.4)).clamp(0.0, 1.0);
      for (double x = _gap / 2; x < size.width; x += _gap) {
        final near = 1 - (Offset(x, y) - focus).distance / (reach * 0.9);
        final strength = near.clamp(0.0, 1.0) * vertical;
        if (strength < 0.02) continue;
        dot.color = blue.withAlpha((_dotAlpha * strength).round());
        canvas.drawCircle(Offset(x, y), _dotRadius, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
