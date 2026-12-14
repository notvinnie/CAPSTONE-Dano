import 'package:flutter/material.dart';

import '../models/rating.dart';
import 'app_theme.dart';
import 'star_rating.dart';

/// Lets a student change the stars and comment of their own rating.
/// Pops with the updated [Rating], or with null when cancelled.
class EditRatingDialog extends StatefulWidget {
  const EditRatingDialog({super.key, required this.rating});

  final Rating rating;

  @override
  State<EditRatingDialog> createState() => _EditRatingDialogState();
}

class _EditRatingDialogState extends State<EditRatingDialog> {
  late final TextEditingController _comment = TextEditingController(text: widget.rating.comment);
  late double _stars = widget.rating.stars;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: corner,
        side: const BorderSide(color: line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit rating',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink),
              ),
              const SizedBox(height: 2),
              Text(widget.rating.target, style: const TextStyle(color: muted, fontSize: 14)),
              const SizedBox(height: 16),
              StarRating(rating: _stars, onChanged: (v) => setState(() => _stars = v)),
              const SizedBox(height: 16),
              TextField(
                controller: _comment,
                maxLines: 4,
                maxLength: 300,
                decoration: const InputDecoration(hintText: 'Comments (optional)'),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      Rating(widget.rating.target, _stars, _comment.text.trim()),
                    ),
                    child: const Text('Save'),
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
