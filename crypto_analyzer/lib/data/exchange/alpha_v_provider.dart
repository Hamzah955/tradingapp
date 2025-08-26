import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';
import 'exchange_provider.dart';

class AlphaVProvider implements IExchangeProvider {
  @override
  String get name => 'AlphaVantage';

  @override
  Future<List<Candle>> getHistoricalCandles({required String symbol, required Timeframe tf, int limit = 500}) async {
    // Placeholder: requires API key; implement as needed.
    return <Candle>[];
  }

  @override
  Future<Map<String, dynamic>> getOrderBook({required String symbol, int limit = 20}) async {
    // Not available; return empty.
    return {'bids': [], 'asks': []};
  }
}