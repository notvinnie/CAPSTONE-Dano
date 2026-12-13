import 'package:flutter/material.dart';

import '../data/rating_service.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/motion.dart';
import 'results_screen.dart';
import 'student_id_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.service});

  final RatingService service;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Widget _hero() {
    return const SizedBox(
      width: 104,
      height: 104,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: blueTint),
            child: SizedBox(width: 92, height: 92),
          ),
          Bobbing(
            distance: 5,
            child: Icon(Icons.star_rounded, size: 58, color: starOn),
          ),
          Positioned(
            top: 2,
            right: 8,
            child: Twinkle(child: Icon(Icons.auto_awesome, size: 22, color: blue)),
          ),
          Positioned(
            bottom: 8,
            left: 0,
            child: Twinkle(phase: 0.4, child: Icon(Icons.auto_awesome, size: 15, color: starOn)),
          ),
          Positioned(
            top: 16,
            left: 4,
            child: Twinkle(phase: 0.75, child: Icon(Icons.circle, size: 7, color: blue)),
          ),
        ],
      ),
    );
  }

  Widget _notice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: blueTint,
        borderRadius: corner,
        border: Border.all(color: const Color(0x261D4ED8)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Twinkle(
            minOpacity: 0.65,
            minScale: 0.94,
            child: Icon(Icons.lock_outline, color: blue),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your ratings are anonymous. Your student ID is only used to make sure you rate each teacher or event once. It is scrambled before anything is saved, and your rating is never stored with it.',
              style: TextStyle(color: ink, fontSize: 15, height: 1.4),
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
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeIn(child: _hero()),
                    const SizedBox(height: 20),
                    const FadeIn(
                      delay: Duration(milliseconds: 120),
                      child: Text(
                        'Student Feedback',
                        style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: ink),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const FadeIn(
                      delay: Duration(milliseconds: 220),
                      child: Text(
                        'Rate your teachers and school events.',
                        style: TextStyle(color: muted, fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeIn(
                      delay: const Duration(milliseconds: 320),
                      child: _notice(),
                    ),
                    const SizedBox(height: 28),
                    FadeIn(
                      delay: const Duration(milliseconds: 440),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _open(context, StudentIdScreen(service: service)),
                            icon: const Icon(Icons.star_rounded, size: 20),
                            label: const Text('Get started'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _open(context, ResultsScreen(service: service)),
                            icon: const Icon(Icons.bar_chart_rounded, size: 20),
                            label: const Text('View results'),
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
