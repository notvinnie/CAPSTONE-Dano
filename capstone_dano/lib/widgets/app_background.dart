import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'motion.dart';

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
        RepaintBoundary(child: CustomPaint(painter: _SymbolPainter(_ticker))),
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

enum _Kind { star, ring, plus, dot }

class _Symbol {
  const _Symbol({
    required this.kind,
    required this.x,
    required this.phase,
    required this.speed,
    required this.size,
    required this.color,
    required this.alpha,
  });

  final _Kind kind;
  final double x;
  final double phase;
  final double speed;
  final double size;
  final Color color;
  final int alpha;
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const List<_Symbol> _symbols = [
    _Symbol(kind: _Kind.star, x: 0.06, phase: 0.10, speed: 0.016, size: 10, color: starOn, alpha: 120),
    _Symbol(kind: _Kind.ring, x: 0.14, phase: 0.62, speed: 0.021, size: 7, color: blue, alpha: 85),
    _Symbol(kind: _Kind.plus, x: 0.22, phase: 0.35, speed: 0.018, size: 6, color: blue, alpha: 95),
    _Symbol(kind: _Kind.dot, x: 0.31, phase: 0.85, speed: 0.024, size: 3, color: starOn, alpha: 110),
    _Symbol(kind: _Kind.star, x: 0.42, phase: 0.48, speed: 0.014, size: 7, color: blue, alpha: 85),
    _Symbol(kind: _Kind.ring, x: 0.52, phase: 0.05, speed: 0.020, size: 5, color: starOn, alpha: 110),
    _Symbol(kind: _Kind.plus, x: 0.60, phase: 0.72, speed: 0.017, size: 7, color: starOn, alpha: 105),
    _Symbol(kind: _Kind.dot, x: 0.68, phase: 0.25, speed: 0.022, size: 3, color: blue, alpha: 100),
    _Symbol(kind: _Kind.star, x: 0.77, phase: 0.92, speed: 0.015, size: 9, color: starOn, alpha: 120),
    _Symbol(kind: _Kind.ring, x: 0.85, phase: 0.40, speed: 0.019, size: 8, color: blue, alpha: 80),
    _Symbol(kind: _Kind.plus, x: 0.92, phase: 0.15, speed: 0.016, size: 6, color: blue, alpha: 95),
    _Symbol(kind: _Kind.star, x: 0.96, phase: 0.58, speed: 0.013, size: 6, color: blue, alpha: 85),
    _Symbol(kind: _Kind.dot, x: 0.03, phase: 0.55, speed: 0.020, size: 2.5, color: blue, alpha: 100),
    _Symbol(kind: _Kind.ring, x: 0.47, phase: 0.78, speed: 0.012, size: 6, color: blue, alpha: 70),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = _clock.elapsedMilliseconds / 1000;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final s in _symbols) {
      final progress = (seconds * s.speed + s.phase) % 1.0;
      final center = Offset(
        size.width * s.x + math.sin(2 * math.pi * (seconds / 11 + s.phase)) * 14,
        size.height * (1 - progress),
      );
      final edge = math.min(math.min(progress, 1 - progress) / 0.12, 1.0);
      final twinkle = 0.6 + 0.4 * math.sin(2 * math.pi * (seconds / 3.5 + s.phase * 4));
      final alpha = math.max(0, math.min(255, (s.alpha * edge * twinkle).round()));
      final color = s.color.withAlpha(alpha);

      if (s.kind == _Kind.star) {
        fill.color = color;
        stroke.color = color;
        final path = starPath(center, s.size, seconds * 0.25 * (s.phase < 0.5 ? 1 : -1));
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
      } else if (s.kind == _Kind.ring) {
        stroke.color = color;
        canvas.drawCircle(center, s.size, stroke);
      } else if (s.kind == _Kind.plus) {
        stroke.color = color;
        canvas.drawLine(center.translate(-s.size, 0), center.translate(s.size, 0), stroke);
        canvas.drawLine(center.translate(0, -s.size), center.translate(0, s.size), stroke);
      } else {
        fill.color = color;
        canvas.drawCircle(center, s.size, fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SymbolPainter oldDelegate) => oldDelegate.animation != animation;
}
