import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

Path starPath(Offset center, double radius, double rotation) {
  final path = Path();
  for (int i = 0; i < 10; i++) {
    final r = i.isEven ? radius : radius * 0.45;
    final angle = rotation - math.pi / 2 + i * math.pi / 5;
    final point = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  return path;
}

class FadeIn extends StatefulWidget {
  const FadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 18,
  });

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.offset),
          child: child,
        ),
      ),
    );
  }
}

class Bobbing extends StatefulWidget {
  const Bobbing({
    super.key,
    required this.child,
    this.distance = 6,
    this.tilt = 0.05,
    this.period = const Duration(milliseconds: 2800),
  });

  final Widget child;
  final double distance;
  final double tilt;
  final Duration period;

  @override
  State<Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<Bobbing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period);
    _controller.repeat(reverse: true);
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = (_curve.value - 0.5) * 2;
        return Transform.translate(
          offset: Offset(0, t * widget.distance),
          child: Transform.rotate(angle: t * widget.tilt, child: child),
        );
      },
    );
  }
}

class Twinkle extends StatefulWidget {
  const Twinkle({
    super.key,
    required this.child,
    this.phase = 0,
    this.minOpacity = 0.35,
    this.minScale = 0.75,
    this.period = const Duration(milliseconds: 2400),
  });

  final Widget child;
  final double phase;
  final double minOpacity;
  final double minScale;
  final Duration period;

  @override
  State<Twinkle> createState() => _TwinkleState();
}

class _TwinkleState extends State<Twinkle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period);
    _controller.value = widget.phase;
    _controller.repeat(reverse: true);
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: widget.minOpacity + (1 - widget.minOpacity) * t,
          child: Transform.scale(
            scale: widget.minScale + (1 - widget.minScale) * t,
            child: child,
          ),
        );
      },
    );
  }
}

class StarBurst extends StatefulWidget {
  const StarBurst({super.key, this.size = 260});

  final double size;

  @override
  State<StarBurst> createState() => _StarBurstState();
}

class _StarBurstState extends State<StarBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(painter: _BurstPainter(_controller)),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const int _count = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = progress < 0.55 ? 1.0 : 1 - (progress - 0.55) / 0.45;
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2;
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < _count; i++) {
      final angle = 2 * math.pi * i / _count + (i.isOdd ? 0.12 : 0.0);
      final spread = 0.5 + 0.5 * ((i * 7) % 5) / 4;
      final distance = reach * spread * eased;
      final drop = 18 * progress * progress;
      final position = Offset(
        center.dx + math.cos(angle) * distance,
        center.dy + math.sin(angle) * distance + drop,
      );
      final color = (i % 3 == 0 ? blue : starOn).withAlpha((255 * fade).round());
      fill.color = color;
      stroke.color = color;

      if (i % 3 == 2) {
        canvas.drawCircle(position, 3.5, fill);
      } else {
        final path = starPath(position, i % 3 == 0 ? 7.0 : 9.0, progress * 3 * (i.isEven ? 1 : -1));
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) => oldDelegate.animation != animation;
}
