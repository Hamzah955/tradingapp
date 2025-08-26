import 'package:flutter/material.dart';

class DepthImbalanceView extends StatelessWidget {
  final List<List<String>> bids; // [price, qty]
  final List<List<String>> asks;
  const DepthImbalanceView({super.key, required this.bids, required this.asks});

  @override
  Widget build(BuildContext context) {
    double sum(List<List<String>> rows) {
      double s = 0;
      for (final r in rows) {
        final q = double.tryParse(r[1]) ?? 0;
        s += q;
      }
      return s;
    }
    final bidSum = sum(bids);
    final askSum = sum(asks);
    final total = bidSum + askSum + 1e-9;
    final bidPct = (bidSum/total*100);
    final askPct = (askSum/total*100);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('عمق السوق (Top Levels)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: LinearProgressIndicator(value: bidSum/total)),
            const SizedBox(width: 8),
            Expanded(child: LinearProgressIndicator(value: askSum/total)),
          ]),
          const SizedBox(height: 6),
          Text('Bid: ${bidPct.toStringAsFixed(1)}%  •  Ask: ${askPct.toStringAsFixed(1)}%'),
        ]),
      ),
    );
  }
}