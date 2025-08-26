import 'package:flutter/material.dart';
import '../../analysis_engine/signals.dart';

class SignalTable extends StatelessWidget {
  final List<TradeSignal> signals;
  const SignalTable({super.key, required this.signals});
  @override
  Widget build(BuildContext context) {
    if (signals.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد صفقات مقترحة حالياً')));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('نوع')),
          DataColumn(label: Text('دخول')),
          DataColumn(label: Text('ستوب')),
          DataColumn(label: Text('هدف')),
          DataColumn(label: Text('R:R')),
          DataColumn(label: Text('ثقة')),
          DataColumn(label: Text('سبب')),
        ], rows: [
          for (final s in signals)
            DataRow(cells: [
              DataCell(Text(s.side)),
              DataCell(Text(s.entry.toStringAsFixed(2))),
              DataCell(Text(s.stop.toStringAsFixed(2))),
              DataCell(Text(s.take.toStringAsFixed(2))),
              DataCell(Text(s.rr.toStringAsFixed(2))),
              DataCell(Text((s.confidence*100).toStringAsFixed(0)+'%')),
              DataCell(Text(s.reason)),
            ])
        ]),
      ),
    );
  }
}