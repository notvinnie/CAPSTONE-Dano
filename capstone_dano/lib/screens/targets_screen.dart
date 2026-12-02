import 'package:flutter/material.dart';

import '../data/rated_store.dart';
import '../data/rating_service.dart';
import '../data/targets_data.dart';
import '../models/target.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/target_card.dart';
import '../widgets/target_preview_dialog.dart';
import 'rate_screen.dart';

class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key, required this.service});

  final RatingService service;

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen> {
  final _search = TextEditingController();
  String _query = '';
  bool _unratedOnly = false;
  int _tab = 0; // 0 = Teachers, 1 = Events

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _rate(Target target) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RateScreen(service: widget.service, target: target)),
    );
  }

  Future<void> _preview(Target target) async {
    final rate = await showDialog<bool>(
      context: context,
      builder: (_) => TargetPreviewDialog(
        target: target,
        rated: RatedStore.rated.value.contains(target.name),
      ),
    );
    if (rate == true && mounted) _rate(target);
  }

  bool _matches(Target target, Set<String> rated) {
    if (_unratedOnly && rated.contains(target.name)) return false;
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return target.name.toLowerCase().contains(q) || target.type.toLowerCase().contains(q);
  }

  Widget _progress(int done) {
    final total = targets.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You rated $done of $total',
          style: const TextStyle(color: blue, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 6,
            color: blue,
            backgroundColor: line,
          ),
        ),
      ],
    );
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

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: blueTint,
      labelStyle: TextStyle(color: selected ? blue : ink, fontWeight: FontWeight.w600),
      side: BorderSide(color: selected ? blue : line),
      shape: boxShape,
    );
  }

  Widget _tabs(int teacherCount, int eventCount) {
    Widget tab(String label, int index) {
      final selected = _tab == index;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _tab = index),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: selected ? blue : Colors.transparent, width: 3),
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? blue : muted,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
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

  Widget _grid(List<Target> items, Set<String> rated) {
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
      itemBuilder: (_, i) => TargetCard(
        target: items[i],
        rated: rated.contains(items[i].name),
        onTap: () => _preview(items[i]),
      ),
    );
  }

  String _emptyText(int otherCount) {
    final plural = _tab == 0 ? 'teachers' : 'events';
    final singular = _tab == 0 ? 'teacher' : 'event';
    final otherTab = _tab == 0 ? 'Events' : 'Teachers';

    if (_unratedOnly && _query.trim().isEmpty) {
      return 'You rated every $singular. Thank you!';
    }
    if (otherCount > 0) {
      return 'No $plural match. Check the $otherTab tab ($otherCount).';
    }
    return 'No matches for "${_query.trim()}".';
  }

  Widget _body(Set<String> rated) {
    final done = targets.where((t) => rated.contains(t.name)).length;
    final notRated = targets.length - done;

    final teachers = targets.where((t) => t.type == 'Teacher' && _matches(t, rated)).toList();
    final events = targets.where((t) => t.type == 'Event' && _matches(t, rated)).toList();
    final items = _tab == 0 ? teachers : events;
    final otherCount = _tab == 0 ? events.length : teachers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _progress(done),
        const SizedBox(height: 20),
        _searchBox(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('All', !_unratedOnly, () => setState(() => _unratedOnly = false)),
            _chip('Not rated yet ($notRated)', _unratedOnly, () => setState(() => _unratedOnly = true)),
          ],
        ),
        const SizedBox(height: 16),
        _tabs(teachers.length, events.length),
        const SizedBox(height: 20),
        if (items.isEmpty)
          Text(_emptyText(otherCount), style: const TextStyle(color: muted, fontSize: 16))
        else
          _grid(items, rated),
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
                    const Text(
                      'Who do you want to rate?',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: ink),
                    ),
                    const SizedBox(height: 4),
                    const Text('Tap a card to leave a rating.', style: TextStyle(color: muted, fontSize: 16)),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: RatedStore.rated,
                      builder: (context, rated, _) => _body(rated),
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
