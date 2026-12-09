import 'package:flutter/material.dart';

import '../models/rating.dart';
import '../models/target.dart';
import 'app_theme.dart';
import 'panel.dart';

class ResultsPanel extends StatelessWidget {
  const ResultsPanel({super.key, required this.targets, required this.ratings});

  final List<Target> targets;
  final List<Rating> ratings;

  Widget _bar(double fraction) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: fraction),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => ClipRRect(
        borderRadius: corner,
        child: Container(
          height: 6,
          width: double.infinity,
          color: blueTint,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value,
            child: Container(color: starOn),
          ),
        ),
      ),
    );
  }

  TableRow _row(
    Widget first,
    String count,
    String average, {
    bool header = false,
    bool empty = false,
    double? fraction,
  }) {
    final base = TextStyle(
      fontWeight: header ? FontWeight.w600 : FontWeight.w400,
      color: header ? muted : ink,
      fontSize: header ? 14 : 15,
    );
    final averageStyle = header
        ? base
        : empty
            ? base.copyWith(color: muted)
            : base.copyWith(fontWeight: FontWeight.w700);

    Widget pad(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          child: child,
        );

    Widget text(String value, TextStyle style) => pad(Text(value, textAlign: TextAlign.right, style: style));

    final averageCell = fraction == null
        ? text(average, averageStyle)
        : pad(
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(average, textAlign: TextAlign.right, style: averageStyle),
                const SizedBox(height: 6),
                _bar(fraction),
              ],
            ),
          );

    return TableRow(children: [
      pad(first),
      text(count, base),
      averageCell,
    ]);
  }

  Widget _nameCell(Target target) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(target.name, style: const TextStyle(color: ink, fontSize: 15)),
        Text(target.type, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <TableRow>[
      _row(
        const Text('Teacher or event', style: TextStyle(color: muted, fontSize: 14, fontWeight: FontWeight.w600)),
        'Responses',
        'Average',
        header: true,
      ),
    ];

    for (final target in targets) {
      final mine = ratings.where((r) => r.target == target.name).toList();
      final total = mine.fold<double>(0, (sum, r) => sum + r.stars);
      final average = mine.isEmpty ? 'No ratings' : '${(total / mine.length).toStringAsFixed(1)} / 5';
      rows.add(_row(
        _nameCell(target),
        '${mine.length}',
        average,
        empty: mine.isEmpty,
        fraction: mine.isEmpty ? null : total / mine.length / 5,
      ));
    }

    return Panel(
      title: 'Average ratings',
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(1.4),
        },
        border: const TableBorder(
          horizontalInside: BorderSide(color: line),
          bottom: BorderSide(color: line),
        ),
        children: rows,
      ),
    );
  }
}
