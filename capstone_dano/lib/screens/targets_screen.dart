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

  Widget _section(String title, String type, Set<String> rated) {
    final items = targets.where((t) => t.type == type && _matches(t, rated)).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink)),
          const SizedBox(height: 12),
          GridView.builder(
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
          ),
        ],
      ),
    );
  }

  Widget _body(Set<String> rated) {
    final done = targets.where((t) => rated.contains(t.name)).length;
    final notRated = targets.length - done;
    final anyMatch = targets.any((t) => _matches(t, rated));

    String emptyText;
    if (_unratedOnly && _query.trim().isEmpty) {
      emptyText = 'You rated everyone. Thank you!';
    } else {
      emptyText = 'No matches for "${_query.trim()}".';
    }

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
        const SizedBox(height: 28),
        _section('Teachers', 'Teacher', rated),
        _section('Events', 'Event', rated),
        if (!anyMatch) Text(emptyText, style: const TextStyle(color: muted, fontSize: 16)),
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
