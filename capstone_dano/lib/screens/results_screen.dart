import 'package:flutter/material.dart';

import '../data/rating_service.dart';
import '../data/targets_data.dart';
import '../models/rating.dart';
import '../models/target.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/edit_rating_dialog.dart';
import '../widgets/responses_panel.dart';
import '../widgets/results_panel.dart';

enum _Sort {
  listed('Default order'),
  highest('Highest average'),
  lowest('Lowest average'),
  mostResponses('Most responses');

  const _Sort(this.label);
  final String label;
}

enum _StarFilter {
  all('All stars'),
  five('5 stars'),
  fourUp('4 stars & up'),
  threeUp('3 stars & up'),
  below3('Below 3 stars');

  const _StarFilter(this.label);
  final String label;

  bool allows(double stars) {
    if (this == five) return stars >= 5;
    if (this == fourUp) return stars >= 4;
    if (this == threeUp) return stars >= 3;
    if (this == below3) return stars < 3;
    return true;
  }
}

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.service});

  final RatingService service;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Future<List<Rating>> _future;

  String? _type; // null = all, otherwise 'Teacher' or 'Event'
  _Sort _sort = _Sort.listed;
  _StarFilter _stars = _StarFilter.all;
  int _tab = 0; // 0 = Averages, 1 = Responses

  bool get _filtered => _type != null || _sort != _Sort.listed || _stars != _StarFilter.all;

  @override
  void initState() {
    super.initState();
    _future = widget.service.fetchAll();
  }

  void _reload() {
    setState(() {
      _future = widget.service.fetchAll();
    });
  }

  void _resetFilters() {
    setState(() {
      _type = null;
      _sort = _Sort.listed;
      _stars = _StarFilter.all;
    });
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Something went wrong. Check your connection.')),
    );
  }

  Future<void> _edit(Rating rating) async {
    final updated = await showDialog<Rating>(
      context: context,
      builder: (_) => EditRatingDialog(rating: rating),
    );
    if (updated == null) return;
    try {
      await widget.service.update(updated);
      if (mounted) _reload();
    } catch (_) {
      if (mounted) _showError();
    }
  }

  Future<void> _delete(Rating rating) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: boxShape,
        title: const Text('Delete this rating?'),
        content: Text(rating.target),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.service.delete(rating.id!);
      if (mounted) _reload();
    } catch (_) {
      if (mounted) _showError();
    }
  }

  Widget _typeChip(String label, String? value) {
    final selected = _type == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _type = value),
      backgroundColor: Colors.white,
      selectedColor: blueTint,
      labelStyle: TextStyle(color: selected ? blue : ink, fontWeight: FontWeight.w600),
      side: BorderSide(color: selected ? blue : line),
      shape: boxShape,
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> options,
    required String Function(T) text,
    required ValueChanged<T> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: corner,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label:', style: const TextStyle(color: muted, fontSize: 14)),
          const SizedBox(width: 6),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: Colors.white,
              borderRadius: corner,
              style: const TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w600),
              items: [
                for (final o in options) DropdownMenuItem<T>(value: o, child: Text(text(o))),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _typeChip('All', null),
            _typeChip('Teachers', 'Teacher'),
            _typeChip('Events', 'Event'),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_tab == 0)
              _dropdown<_Sort>(
                label: 'Sort by',
                value: _sort,
                options: _Sort.values,
                text: (s) => s.label,
                onChanged: (v) => setState(() => _sort = v),
              )
            else
              _dropdown<_StarFilter>(
                label: 'Show',
                value: _stars,
                options: _StarFilter.values,
                text: (s) => s.label,
                onChanged: (v) => setState(() => _stars = v),
              ),
            if (_filtered) TextButton(onPressed: _resetFilters, child: const Text('Reset')),
          ],
        ),
      ],
    );
  }

  Widget _tabs(int responseCount) {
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
          tab('Averages', 0),
          tab('Responses ($responseCount)', 1),
        ],
      ),
    );
  }

  Widget _content(List<Rating> ratings) {
    final typeOf = {for (final t in targets) t.name: t.type};
    final order = {for (var i = 0; i < targets.length; i++) targets[i].name: i};

    final sums = <String, double>{};
    final counts = <String, int>{};
    for (final r in ratings) {
      sums[r.target] = (sums[r.target] ?? 0) + r.stars;
      counts[r.target] = (counts[r.target] ?? 0) + 1;
    }

    double? average(Target t) {
      final count = counts[t.name];
      return count == null ? null : sums[t.name]! / count;
    }

    // Teachers/events shown in the averages table.
    final shownTargets = targets.where((t) => _type == null || t.type == _type).toList();
    shownTargets.sort((a, b) {
      int result = 0;
      if (_sort == _Sort.mostResponses) {
        result = (counts[b.name] ?? 0).compareTo(counts[a.name] ?? 0);
      } else if (_sort == _Sort.highest || _sort == _Sort.lowest) {
        final x = average(a);
        final y = average(b);
        if (x == null && y == null) {
          result = 0;
        } else if (x == null) {
          result = 1; // unrated always last
        } else if (y == null) {
          result = -1;
        } else {
          result = _sort == _Sort.highest ? y.compareTo(x) : x.compareTo(y);
        }
      }
      // Keep the original order for ties (List.sort is not stable).
      return result != 0 ? result : order[a.name]!.compareTo(order[b.name]!);
    });

    // Individual responses, newest first.
    final shownRatings = ratings.reversed
        .where((r) => (_type == null || typeOf[r.target] == _type) && _stars.allows(r.stars))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _filterBar(),
        const SizedBox(height: 16),
        _tabs(shownRatings.length),
        const SizedBox(height: 20),
        if (_tab == 0)
          ResultsPanel(targets: shownTargets, ratings: ratings)
        else
          ResponsesPanel(
            ratings: shownRatings,
            emptyMessage: ratings.isEmpty ? 'No ratings yet.' : 'No ratings match these filters.',
            onEdit: _edit,
            onDelete: _delete,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        backgroundColor: pageBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<List<Rating>>(
                      future: _future,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Could not load ratings.', style: TextStyle(color: danger)),
                              const SizedBox(height: 12),
                              OutlinedButton(onPressed: _reload, child: const Text('Try again')),
                            ],
                          );
                        }
                        return _content(snapshot.data!);
                      },
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to home'),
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
