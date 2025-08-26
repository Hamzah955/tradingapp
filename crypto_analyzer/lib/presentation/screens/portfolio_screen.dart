import 'settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/account_providers.dart';
import '../../domain/entities/account.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(accountSnapshotProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('معلومات الحساب'), actions: [IconButton(onPressed: (){ Navigator.of(context).push(MaterialPageRoute(builder: (_)=> const SettingsScreen())); }, icon: const Icon(Icons.vpn_key)),]),
      body: async.when(
        data: (snap) => _Body(snapshot: snap),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('خطأ: $e')),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final AccountSnapshot snapshot;
  const _Body({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final total = snapshot.balances.fold<double>(0, (p, b) => p + b.valueUsd);
    final dailyPnl = total * 0.012; // demo
    final weeklyPnl = total * -0.007;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _HeaderCard(total: total, dailyPnl: dailyPnl, weeklyPnl: weeklyPnl, exchange: snapshot.exchange, ts: snapshot.ts),
        const SizedBox(height: 12),
        _SectionTitle('الأصول (Balances)'),
        _BalancesTable(balances: snapshot.balances),
        const SizedBox(height: 12),
        _SectionTitle('الأوامر المفتوحة (Spot)') ,
        _OrdersTable(orders: snapshot.openOrders),
        const SizedBox(height: 12),
        _SectionTitle('مراكز الفيوجرز (Futures)'),
        _PositionsTable(positions: snapshot.positions),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final double total, dailyPnl, weeklyPnl; final String exchange; final DateTime ts;
  const _HeaderCard({required this.total, required this.dailyPnl, required this.weeklyPnl, required this.exchange, required this.ts});
  @override
  Widget build(BuildContext context) {
    String fmt(double v) => v.abs() >= 1000 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    Color pnlColor(double v) => v >= 0 ? Colors.green : Colors.red;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('المنصّة: $exchange', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('آخر تحديث: ${ts.toLocal()}'),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _Metric(title: 'القيمة الإجمالية', value: '\$${fmt(total)}')),
            Expanded(child: _Metric(title: 'PnL يومي', value: '\$${fmt(dailyPnl)}', color: pnlColor(dailyPnl))),
            Expanded(child: _Metric(title: 'PnL أسبوعي', value: '\$${fmt(weeklyPnl)}', color: pnlColor(weeklyPnl))),
          ])
        ]),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String title; final String value; final Color? color;
  const _Metric({required this.title, required this.value, this.color});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
    ]);
  }
}

class _SectionTitle extends StatelessWidget {
  final String text; const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  );
}

class _BalancesTable extends StatelessWidget {
  final List<Balance> balances; const _BalancesTable({required this.balances});
  @override
  Widget build(BuildContext context) {
    balances.sort((a,b)=> b.valueUsd.compareTo(a.valueUsd));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('العملة')),
          DataColumn(label: Text('الكمية')),
          DataColumn(label: Text('السعر $')),
          DataColumn(label: Text('القيمة $')),
        ], rows: [
          for (final b in balances)
            DataRow(cells: [
              DataCell(Text(b.asset)),
              DataCell(Text(b.total.toStringAsFixed(6))),
              DataCell(Text(b.priceUsd.toStringAsFixed(2))),
              DataCell(Text(b.valueUsd.toStringAsFixed(2))),
            ])
        ]),
      ),
    );
  }
}

class _OrdersTable extends StatelessWidget {
  final List<OpenOrder> orders; const _OrdersTable({required this.orders});
  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد أوامر مفتوحة')));
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('الرمز')),
          DataColumn(label: Text('الاتجاه')),
          DataColumn(label: Text('النوع')),
          DataColumn(label: Text('السعر')),
          DataColumn(label: Text('الكمية')),
          DataColumn(label: Text('الوقت')),
        ], rows: [
          for (final o in orders)
            DataRow(cells: [
              DataCell(Text(o.id)),
              DataCell(Text(o.symbol)),
              DataCell(Text(o.side)),
              DataCell(Text(o.type)),
              DataCell(Text(o.price.toStringAsFixed(2))),
              DataCell(Text(o.qty.toStringAsFixed(6))),
              DataCell(Text(o.ts.toLocal().toString())),
            ])
        ]),
      ),
    );
  }
}

class _PositionsTable extends StatelessWidget {
  final List<Position> positions; const _PositionsTable({required this.positions});
  @override
  Widget build(BuildContext context) {
    if (positions.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لا توجد مراكز مفتوحة')));
    Color pnlColor(double v) => v >= 0 ? Colors.green : Colors.red;
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(columns: const [
          DataColumn(label: Text('الرمز')),
          DataColumn(label: Text('الاتجاه')),
          DataColumn(label: Text('الحجم')),
          DataColumn(label: Text('سعر الدخول')),
          DataColumn(label: Text('سعر التصفية')),
          DataColumn(label: Text('PnL غير محقّق')),
        ], rows: [
          for (final p in positions)
            DataRow(cells: [
              DataCell(Text(p.symbol)),
              DataCell(Text(p.side)),
              DataCell(Text(p.size.toStringAsFixed(6))),
              DataCell(Text(p.entry.toStringAsFixed(2))),
              DataCell(Text(p.liqPrice?.toStringAsFixed(2) ?? '-')),
              DataCell(Text(p.unrealizedPnl.toStringAsFixed(2), style: TextStyle(color: pnlColor(p.unrealizedPnl)))),
            ])
        ]),
      ),
    );
  }
}