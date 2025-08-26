import 'package:dio/dio.dart';
import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';
import 'exchange_provider.dart';

class BinanceProvider implements IExchangeProvider {
  final Dio _dio = HttpHelper.build('https://api.binance.com');
  @override
  String get name => 'Binance';

  @override
  Future<List<Candle>> getHistoricalCandles({required String symbol, required Timeframe tf, int limit = 500}) async {
    final r = await _dio.get('/api/v3/klines', queryParameters: {
      'symbol': symbol,
      'interval': tfToBinance(tf),
      'limit': limit.clamp(1, 1000),
    });
    final list = (r.data as List).cast<List<dynamic>>();
    return list.map(Candle.fromBinanceKline).toList();
  }

  @override
  Future<Map<String, dynamic>> getOrderBook({required String symbol, int limit = 20}) async {
    final r = await _dio.get('/api/v3/depth', queryParameters: {'symbol': symbol, 'limit': limit});
    return r.data as Map<String, dynamic>;
  }
}