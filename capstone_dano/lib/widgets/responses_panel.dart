import 'package:flutter/material.dart';

import '../models/rating.dart';
import 'app_theme.dart';
import 'panel.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// Date only: ratings are saved without a time of day to protect anonymity.
String _formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

class ResponsesPanel extends StatelessWidget {
  const ResponsesPanel({
    super.key,
    required this.ratings,
    this.emptyMessage = 'No ratings yet.',
  });

  final List<Rating> ratings;
  final String emptyMessage;

  Widget _row(Rating rating) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rating.target, style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.star, size: 16, color: starOn),
              const SizedBox(width: 4),
              Text(
                '${rating.stars.toStringAsFixed(1)} / 5',
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
          ),
          if (rating.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _formatDate(rating.createdAt!),
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ),
          if (rating.comment.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(rating.comment, style: const TextStyle(color: ink, fontSize: 14)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Panel(
      title: 'All responses',
      child: ratings.isEmpty
          ? Text(emptyMessage, style: const TextStyle(color: muted))
          : Column(children: ratings.map(_row).toList()),
    );
  }
}
