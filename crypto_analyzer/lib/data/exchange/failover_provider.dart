import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';
import 'exchange_provider.dart';

class FailoverProvider implements IExchangeProvider {
  final List<IExchangeProvider> _providers;
  FailoverProvider(this._providers);

  @override
  String get name => _providers.map((e) => e.name).join('>');

  @override
  Future<List<Candle>> getHistoricalCandles({required String symbol, required Timeframe tf, int limit = 500}) async {
    for (final p in _providers) {
      try {
        final d = await p.getHistoricalCandles(symbol: symbol, tf: tf, limit: limit);
        if (d.isNotEmpty) return d;
      } catch (_) {}
    }
    return <Candle>[];
  }

  @override
  Future<Map<String, dynamic>> getOrderBook({required String symbol, int limit = 20}) async {
    for (final p in _providers) {
      try {
        final d = await p.getOrderBook(symbol: symbol, limit: limit);
        if (d.isNotEmpty) return d;
      } catch (_) {}
    }
    return {'bids': [], 'asks': []};
  }
}