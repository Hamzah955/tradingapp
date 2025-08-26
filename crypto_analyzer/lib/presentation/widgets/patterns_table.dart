import 'package:flutter/material.dart';
import '../../analysis_engine/patterns.dart';

class PatternsTable extends StatelessWidget {
  final List<DetectedPattern> patterns;
  const PatternsTable({super.key, required this.patterns});
  @override
  Widget build(BuildContext context) {
    if (patterns.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد نماذج حالياً')));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('النموذج')),
          DataColumn(label: Text('الوقت')),
          DataColumn(label: Text('الثقة')),
        ], rows: [
          for (final p in patterns)
            DataRow(cells: [
              DataCell(Text(p.name)),
              DataCell(Text(p.at.toLocal().toString())),
              DataCell(Text((p.confidence*100).toStringAsFixed(0)+'%')),
            ])
        ]),
      ),
    );
  }
}