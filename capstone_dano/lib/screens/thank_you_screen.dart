import 'package:flutter/material.dart';

import '../models/rating.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/motion.dart';

class ThankYouScreen extends StatelessWidget {
  const ThankYouScreen({super.key, required this.rating});

  final Rating rating;

  Widget _badge() {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const OverflowBox(
            maxWidth: 320,
            maxHeight: 320,
            child: StarBurst(size: 320),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (context, value, child) => Transform.scale(scale: value, child: child),
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: blue),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 50),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _badge(),
                    const SizedBox(height: 20),
                    const FadeIn(
                      delay: Duration(milliseconds: 250),
                      child: Text(
                        'Thank you!',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: ink),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FadeIn(
                      delay: const Duration(milliseconds: 350),
                      child: Text(
                        'Your rating for ${rating.target} was sent.',
                        style: const TextStyle(color: muted, fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FadeIn(
                      delay: const Duration(milliseconds: 450),
                      child: Row(
                        children: [
                          const Bobbing(
                            distance: 2,
                            child: Icon(Icons.star_rounded, color: starOn, size: 24),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${rating.stars.toStringAsFixed(1)} / 5',
                            style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    FadeIn(
                      delay: const Duration(milliseconds: 550),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Rate another'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                            child: const Text('Back to home'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
