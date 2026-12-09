import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'motion.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeIn(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: line),
          borderRadius: corner,
          boxShadow: const [
            BoxShadow(color: Color(0x1414213D), blurRadius: 28, offset: Offset(0, 12)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink),
            ),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}
