import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Minimal page background: a soft blue-to-white fade, two faint color
/// glows in the bottom corners, and a dot grid that fades out toward the top.
///
/// The top edge is exactly the page color, so it blends into the app bar.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: const _BackgroundPainter(),
        child: child,
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  static const double _gap = 26; // space between dots
  static const double _dotRadius = 1.3;
  static const int _dotAlpha = 70; // 0-255, raise for stronger dots

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    final shader = RadialGradient(
      colors: [color, color.withAlpha(0)],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Base fade: page color at the top, a light blue tint at the bottom.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pageBg, Color(0xFFE9EFFD)],
        ).createShader(rect),
    );

    final reach = size.longestSide;

    // Corner glows: blue bottom-right, warm yellow bottom-left.
    _glow(canvas, Offset(size.width, size.height), reach * 0.55, blue.withAlpha(40));
    _glow(canvas, Offset(0, size.height), reach * 0.4, starOn.withAlpha(28));

    // Dot grid, strongest near the bottom-right and invisible at the top.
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
