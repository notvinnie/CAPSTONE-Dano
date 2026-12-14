import 'package:flutter/material.dart';

import '../data/rating_service.dart';
import '../data/targets_data.dart';
import '../models/target.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/motion.dart';
import '../widgets/target_card.dart';
import '../widgets/target_preview_dialog.dart';
import 'my_ratings_screen.dart';
import 'rate_screen.dart';

class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key, required this.service, required this.studentId});

  final RatingService service;

  /// Kept in memory only. Never saved on the device or sent to the database.
  final String studentId;

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _tab = 0; // 0 = Teachers, 1 = Events
  Set<String> _rated = {};
  bool _checkFailed = false;

  @override
  void initState() {
    super.initState();
    _loadRated();
  }

  /// Asks the server which targets this student already rated.
  Future<void> _loadRated() async {
    try {
      final rated = await widget.service.ratedTargets(widget.studentId);
      if (!mounted) return;
      setState(() {
        _rated = rated;
        _checkFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _checkFailed = true);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _rate(Target target) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RateScreen(
          service: widget.service,
          target: target,
          studentId: widget.studentId,
        ),
      ),
    );
    if (mounted) _loadRated();
  }

  Future<void> _openMyRatings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MyRatingsScreen(
          service: widget.service,
          studentId: widget.studentId,
        ),
      ),
    );
    if (mounted) _loadRated();
  }

  Future<void> _preview(Target target) async {
    if (_rated.contains(target.name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You already rated ${target.name}.')),
      );
      return;
    }
    final rate = await showDialog<bool>(
      context: context,
      builder: (_) => TargetPreviewDialog(target: target),
    );
    if (rate == true && mounted) _rate(target);
  }

  bool _matches(Target target) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return target.name.toLowerCase().contains(q) || target.type.toLowerCase().contains(q);
  }

  Widget _searchBox() {
    return TextField(
      controller: _search,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: 'Search teachers or events',
        prefixIcon: const Icon(Icons.search, color: muted),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close, color: muted),
                tooltip: 'Clear',
                onPressed: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
      ),
    );
  }

  Widget _tabs(int teacherCount, int eventCount) {
    Widget tab(String label, int index) {
      final selected = _tab == index;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _tab = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: selected ? blue : Colors.transparent, width: 3),
              ),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                color: selected ? blue : muted,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              child: Text(label),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: line))),
      child: Row(
        children: [
          tab('Teachers ($teacherCount)', 0),
          tab('Events ($eventCount)', 1),
        ],
      ),
    );
  }

  Widget _grid(List<Target> items) {
    return GridView.builder(
      clipBehavior: Clip.none,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 88,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (_, i) => FadeIn(
        key: ValueKey<String>(items[i].name),
        delay: Duration(milliseconds: 45 * (i < 12 ? i : 12)),
        child: TargetCard(
          target: items[i],
          rated: _rated.contains(items[i].name),
          onTap: () => _preview(items[i]),
        ),
      ),
    );
  }

  String _emptyText(int otherCount) {
    final plural = _tab == 0 ? 'teachers' : 'events';
    final otherTab = _tab == 0 ? 'Events' : 'Teachers';

    if (otherCount > 0) {
      return 'No $plural match. Check the $otherTab tab ($otherCount).';
    }
    return 'No matches for "${_query.trim()}".';
  }

  Widget _checkBanner() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              "Couldn't check what you already rated. You can still rate, and duplicates are blocked when you send.",
              style: TextStyle(color: danger, fontSize: 14),
            ),
          ),
          TextButton(onPressed: _loadRated, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _body() {
    final teachers = targets.where((t) => t.type == 'Teacher' && _matches(t)).toList();
    final events = targets.where((t) => t.type == 'Event' && _matches(t)).toList();
    final items = _tab == 0 ? teachers : events;
    final otherCount = _tab == 0 ? events.length : teachers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_checkFailed) _checkBanner(),
        _searchBox(),
        const SizedBox(height: 16),
        _tabs(teachers.length, events.length),
        const SizedBox(height: 20),
        if (items.isEmpty)
          Text(_emptyText(otherCount), style: const TextStyle(color: muted, fontSize: 16))
        else
          _grid(items),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: pageBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _openMyRatings,
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('My ratings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FadeIn(
                      child: Text(
                        'Who do you want to rate?',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: ink),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const FadeIn(
                      delay: Duration(milliseconds: 100),
                      child: Text('Tap a card to leave a rating.', style: TextStyle(color: muted, fontSize: 16)),
                    ),
                    const SizedBox(height: 20),
                    _body(),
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
