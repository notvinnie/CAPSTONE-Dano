import 'package:flutter/material.dart';

import '../data/rating_service.dart';
import '../models/rating.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/edit_rating_dialog.dart';
import '../widgets/panel.dart';

/// Shows only the ratings of the student who typed their ID, and lets them
/// edit or delete those ratings.
class MyRatingsScreen extends StatefulWidget {
  const MyRatingsScreen({super.key, required this.service, required this.studentId});

  final RatingService service;
  final String studentId;

  @override
  State<MyRatingsScreen> createState() => _MyRatingsScreenState();
}

class _MyRatingsScreenState extends State<MyRatingsScreen> {
  List<Rating>? _ratings;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final ratings = await widget.service.myRatings(widget.studentId);
      if (!mounted) return;
      setState(() => _ratings = ratings);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(Rating rating) async {
    final updated = await showDialog<Rating>(
      context: context,
      builder: (_) => EditRatingDialog(rating: rating),
    );
    if (updated == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.service.update(
        widget.studentId,
        rating.target,
        updated.stars,
        updated.comment,
      );
      if (mounted) _snack('Rating updated.');
    } on RatingNotFoundException {
      if (mounted) _snack('This rating no longer exists.');
    } catch (_) {
      if (mounted) _snack('Could not save your changes. Try again.');
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  Future<void> _delete(Rating rating) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: corner,
          side: const BorderSide(color: line),
        ),
        title: const Text('Delete rating?'),
        content: Text(
          'Your rating for ${rating.target} will be removed. You can rate it again afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.service.delete(widget.studentId, rating.target);
      if (mounted) _snack('Rating deleted.');
    } catch (_) {
      if (mounted) _snack('Could not delete your rating. Try again.');
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  Widget _row(Rating rating) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rating.target,
                  style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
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
                if (rating.comment.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(rating.comment, style: const TextStyle(color: ink, fontSize: 14)),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined, color: blue),
            onPressed: _busy ? null : () => _edit(rating),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline, color: danger),
            onPressed: _busy ? null : () => _delete(rating),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    if (_failed) {
      return Row(
        children: [
          const Expanded(
            child: Text(
              'Could not load your ratings. Check your connection.',
              style: TextStyle(color: danger),
            ),
          ),
          TextButton(onPressed: _load, child: const Text('Retry')),
        ],
      );
    }

    final ratings = _ratings;
    if (ratings == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (ratings.isEmpty) {
      return const Text(
        "You haven't rated anything yet.",
        style: TextStyle(color: muted),
      );
    }
    return Column(children: ratings.map(_row).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: pageBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Panel(
                  title: 'My ratings',
                  child: _content(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
