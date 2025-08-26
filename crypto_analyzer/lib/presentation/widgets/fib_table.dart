import 'package:flutter/material.dart';
import '../../analysis_engine/fibonacci.dart';

class FibTable extends StatelessWidget {
  final List<FibLevel> levels;
  const FibTable({super.key, required this.levels});
  @override
  Widget build(BuildContext context) {
    if (levels.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد مستويات فيبوناتشي محسوبة')));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('النسبة')),
          DataColumn(label: Text('السعر')),
        ], rows: [
          for (final l in levels)
            DataRow(cells: [
              DataCell(Text(l.ratio.toString())),
              DataCell(Text(l.price.toStringAsFixed(2))),
            ])
        ]),
      ),
    );
  }
}