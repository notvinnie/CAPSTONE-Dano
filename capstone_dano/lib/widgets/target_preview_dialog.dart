import 'package:flutter/material.dart';

import '../models/target.dart';
import 'app_theme.dart';

/// Preview shown when a card is tapped, before going to the rating screen.
/// Pops with `true` when the student chooses to rate.
class TargetPreviewDialog extends StatelessWidget {
  const TargetPreviewDialog({super.key, required this.target});

  final Target target;

  @override
  Widget build(BuildContext context) {
    final isTeacher = target.type == 'Teacher';
    final description = target.description.isEmpty ? 'No description yet.' : target.description;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: corner,
        side: const BorderSide(color: line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: blueTint,
                  borderRadius: corner,
                  border: Border.all(color: line),
                ),
                child: Icon(
                  isTeacher ? Icons.person : Icons.event,
                  size: 88,
                  color: blue.withAlpha(140),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                target.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink),
              ),
              const SizedBox(height: 2),
              Text(target.type, style: const TextStyle(color: muted, fontSize: 13)),
              const SizedBox(height: 12),
              Text(description, style: const TextStyle(color: ink, fontSize: 15, height: 1.4)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Rate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
