import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';
import '../../data/exchange/binance_provider.dart';
import '../../data/exchange/kucoin_provider.dart';
import '../../data/exchange/alpha_v_provider.dart';
import '../../data/exchange/failover_provider.dart';
import '../../data/exchange/exchange_provider.dart';
import '../../data/cache/hive_cache.dart';
import '../../analysis_engine/indicators.dart' as indi;
import '../../analysis_engine/signals.dart';
import '../../analysis_engine/sr_detector.dart';
import '../../analysis_engine/fibonacci.dart';
import '../widgets/candlestick_chart.dart';
import '../widgets/depth_view.dart';
import '../widgets/signal_table.dart';
import '../widgets/sr_table.dart';
import '../widgets/fib_table.dart';
import '../widgets/patterns_table.dart';
import '../../analysis_engine/patterns.dart';
import '../../core/notifications/notify.dart';

final exchangeProvider = Provider<IExchangeProvider>((ref) {
  return FailoverProvider([BinanceProvider(), KuCoinProvider(), AlphaVProvider()]);
});

final symbolProvider = StateProvider<String>((_) => 'BTCUSDT');
final tfProvider = StateProvider<Timeframe>((_) => Timeframe.h1);

final candlesProvider = FutureProvider<List<Candle>>((ref) async {
  final ex = ref.watch(exchangeProvider);
  final symbol = ref.watch(symbolProvider);
  final tf = ref.watch(tfProvider);
  // try cache first
  var cached = HiveCache.loadCandles(symbol, tf);
  if (cached.isNotEmpty) {
    // refresh in background
    unawaited(() async {
      final fresh = await ex.getHistoricalCandles(symbol: symbol, tf: tf, limit: 1000);
      if (fresh.isNotEmpty) await HiveCache.saveCandles(symbol, tf, fresh);
    }());
    return cached;
  }
  final data = await ex.getHistoricalCandles(symbol: symbol, tf: tf, limit: 1000);
  await HiveCache.saveCandles(symbol, tf, data);
  return data;
});

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});
  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  bool _showEMA = false;
  bool _showVol = true;
  bool _showSR = true;
  bool _showFib = true;
  List<String> _lastNotified = [];
  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  List<Candle> _data = [];
  Timer? _throttle;
  Map<String, dynamic> _orderBook = {'bids': [], 'asks': []};

  @override
  void initState() {
    super.initState();
    Notify.init();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _channel?.sink.close();
    _throttle?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(candlesProvider);
    ref.listen(symbolProvider, (prev, next) { _resetStream(); });
    ref.listen(tfProvider, (prev, next) { _resetStream(); });
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحليل'),
        actions: const [
          SizedBox(width: 8),
        ],
      ),
      body: async.when(
        data: (list) {
          _data = list;
          _ensureStream();
          return _Body(
            data: list,
            orderBook: _orderBook,
            onRefreshDepth: _refreshDepth,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('خطأ: $e')),
      ),
      bottomNavigationBar: _Toolbar(),
    );
  }

  void _ensureStream() {
    if (_channel != null) return;
    final symbol = ref.read(symbolProvider);
    final tf = ref.read(tfProvider);
    final interval = tfToBinance(tf);
    final streamName = '${symbol.toLowerCase()}@kline_${interval}';
    final url = 'wss://stream.binance.com:9443/ws/$streamName';
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _sub = _channel!.stream.listen((event) {
      final m = json.decode(event as String) as Map<String, dynamic>;
      if (m['k'] != null) {
        final k = m['k'] as Map<String, dynamic>;
        final t = DateTime.fromMillisecondsSinceEpoch(k['t'] as int, isUtc: true);
        final open = double.parse(k['o']);
        final high = double.parse(k['h']);
        final low = double.parse(k['l']);
        final close = double.parse(k['c']);
        final vol = double.parse(k['v']);
        // update last candle or append
        if (_data.isNotEmpty && _data.last.time.millisecondsSinceEpoch == t.millisecondsSinceEpoch) {
          _data[_data.length - 1] = Candle(time: t, open: open, high: high, low: low, close: close, volume: vol);
        } else {
          if (_data.isNotEmpty && t.isBefore(_data.last.time)) return;
          _data.add(Candle(time: t, open: open, high: high, low: low, close: close, volume: vol));
        }
        // throttle UI rebuild via provider invalidation
        _throttle?.cancel();
        _throttle = Timer(const Duration(milliseconds: 500), () {
          setState(() {});
        });
      }
    });
    _refreshDepth();
  }

  void _resetStream() {
    _sub?.cancel();
    _channel?.sink.close();
    _channel = null;
    setState(() {});
  }

  Future<void> _refreshDepth() async {
    final ex = ref.read(exchangeProvider);
    final symbol = ref.read(symbolProvider);
    try {
      final d = await ex.getOrderBook(symbol: symbol, limit: 20);
      setState(() { _orderBook = d; });
    } catch (e) {
      // ignore
    }
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = context.findAncestorStateOfType<_AnalysisScreenState>();
    final symbol = ref.watch(symbolProvider);
    final tf = ref.watch(tfProvider);
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          _SymbolPicker(symbol: symbol),
          const SizedBox(width: 8),
          _TfPicker(tf: tf),
          const SizedBox(width: 12),
          FilterChip(label: const Text('EMA'), selected: state?._showEMA ?? true, onSelected: (v){ if(state!=null) state.setState(()=> state._showEMA=v);} ),
          const SizedBox(width: 6),
          FilterChip(label: const Text('Volume'), selected: state?._showVol ?? true, onSelected: (v){ if(state!=null) state.setState(()=> state._showVol=v);} ),
          const SizedBox(width: 6),
          FilterChip(label: const Text('S/R'), selected: state?._showSR ?? true, onSelected: (v){ if(state!=null) state.setState(()=> state._showSR=v);} ),
          const SizedBox(width: 6),
          FilterChip(label: const Text('Fibo'), selected: state?._showFib ?? true, onSelected: (v){ if(state!=null) state.setState(()=> state._showFib=v);} ),
          const SizedBox(width: 12),
          IconButton(onPressed: () { ref.invalidate(candlesProvider); }, icon: const Icon(Icons.refresh)),
        ]),
      ),
    );
  }
}

class _SymbolPicker extends ConsumerWidget {
  final String symbol;
  const _SymbolPicker({required this.symbol});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = context.findAncestorStateOfType<_AnalysisScreenState>();
    final list = ['BTCUSDT','ETHUSDT','BNBUSDT','SOLUSDT','XRPUSDT','ADAUSDT'];
    return DropdownButton<String>(
      value: symbol,
      items: [ for (final s in list) DropdownMenuItem(value: s, child: Text(s)) ],
      onChanged: (v) { if (v!=null) ref.read(symbolProvider.notifier).state = v; },
    );
  }
}

class _TfPicker extends ConsumerWidget {
  final Timeframe tf;
  const _TfPicker({required this.tf});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = context.findAncestorStateOfType<_AnalysisScreenState>();
    final list = Timeframe.values;
    return DropdownButton<Timeframe>(
      value: tf,
      items: [ for (final t in list) DropdownMenuItem(value: t, child: Text(tfLabel(t))) ],
      onChanged: (v) { if (v!=null) ref.read(tfProvider.notifier).state = v; },
    );
  }
}

class _Body extends StatelessWidget {
  final List<Candle> data;
  final Map<String, dynamic> orderBook;
  final Future<void> Function() onRefreshDepth;
  const _Body({required this.data, required this.orderBook, required this.onRefreshDepth});

  @override
  Widget build(BuildContext context) {
    final closes = data.map((e) => e.close).toList();
    final ema50 = indi.ema(closes, 50);
    final signals = generateSignals(data);
    final sr = detectSR(data);
    final fibs = fibRetracement(data);
    final patterns = detectSimplePatterns(data);

    final bids = (orderBook['bids'] as List?)?.cast<List<dynamic>>().map((e) => [e[0].toString(), e[1].toString()]).toList() ?? [];
    final asks = (orderBook['asks'] as List?)?.cast<List<dynamic>>().map((e) => [e[0].toString(), e[1].toString()]).toList() ?? [];

    // Notifications on new signals/patterns
    final parent = context.findAncestorStateOfType<_AnalysisScreenState>();
    if (parent != null) {
      final ids = [for (final s in signals) '${s.side}-${s.at.millisecondsSinceEpoch}-${s.entry.toStringAsFixed(2)}'] +
                  [for (final p in patterns) 'PAT-${p.name}-${p.at.millisecondsSinceEpoch}'];
      final newOnes = ids.where((id) => !parent._lastNotified.contains(id)).toList();
      if (newOnes.isNotEmpty) {
        for (final s in signals) {
          final id = '${s.side}-${s.at.millisecondsSinceEpoch}-${s.entry.toStringAsFixed(2)}';
          if (!parent._lastNotified.contains(id)) {
            Notify.show(title: 'إشارة ${s.side}', body: 'دخول: ${s.entry.toStringAsFixed(2)} • هدف: ${s.take.toStringAsFixed(2)} • ستوب: ${s.stop.toStringAsFixed(2)}');
          }
        }
        for (final p in patterns) {
          final id = 'PAT-${p.name}-${p.at.millisecondsSinceEpoch}';
          if (!parent._lastNotified.contains(id)) {
            Notify.show(title: 'نموذج فني', body: p.name);
          }
        }
        parent._lastNotified.addAll(newOnes);
      }
    }
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: CandleChart(data: data, emaLine: _showEMA ? zipEma(data, ema50) : null, srLevels: _showSR ? sr.map((e)=>e.price).toList() : null, fibLevels: _showFib ? fibs.map((e)=>e.price).toList() : null, showVolume: _showVol),
          ),
        ),
        Expanded(
          flex: 3,
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              SignalTable(signals: signals),
              PatternsTable(patterns: patterns),
              SRTable(levels: sr),
              FibTable(levels: fibs),
              Row(children: [
                const Text('عمق السوق:'),
                const SizedBox(width: 8),
                ElevatedButton.icon(onPressed: onRefreshDepth, icon: const Icon(Icons.refresh), label: const Text('تحديث')),
              ]),
              DepthImbalanceView(bids: bids, asks: asks),
              const SizedBox(height: 16),
            ],
          ),
        )
      ],
    );
  }
}