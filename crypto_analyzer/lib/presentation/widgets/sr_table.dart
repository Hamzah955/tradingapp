import 'package:flutter/material.dart';
import '../../analysis_engine/sr_detector.dart';

class SRTable extends StatelessWidget {
  final List<SRLevel> levels;
  const SRTable({super.key, required this.levels});
  @override
  Widget build(BuildContext context) {
    if (levels.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد مستويات قوية حالياً')));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('السعر')),
          DataColumn(label: Text('اللمسات')),
          DataColumn(label: Text('البعد %')),
          DataColumn(label: Text('القوّة')),
        ], rows: [
          for (final l in levels)
            DataRow(cells: [
              DataCell(Text(l.price.toStringAsFixed(2))),
              DataCell(Text(l.touches.toString())),
              DataCell(Text(l.distancePct.toStringAsFixed(2))),
              DataCell(Text(l.strength.toStringAsFixed(2))),
            ])
        ]),
      ),
    );
  }
}