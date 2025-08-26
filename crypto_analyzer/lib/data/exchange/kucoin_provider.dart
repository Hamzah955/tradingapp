import 'package:dio/dio.dart';
import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';
import 'exchange_provider.dart';

class KuCoinProvider implements IExchangeProvider {
  final Dio _dio = HttpHelper.build('https://api.kucoin.com');
  @override
  String get name => 'KuCoin';

  @override
  Future<List<Candle>> getHistoricalCandles({required String symbol, required Timeframe tf, int limit = 500}) async {
    final tfMap = {
      Timeframe.m30: '30min',
      Timeframe.h1: '1hour',
      Timeframe.h4: '4hour',
      Timeframe.d1: '1day',
      Timeframe.w1: '1week',
      Timeframe.mo1: '1month',
    };
    final r = await _dio.get('/api/v1/market/candles', queryParameters: {
      'symbol': symbol.replaceAll('USDT', '-USDT'),
      'type': tfMap[tf],
    });
    final data = (r.data['data'] as List).cast<List<dynamic>>();
    final out = <Candle>[];
    for (final e in data) {
      out.add(Candle(
        time: DateTime.fromMillisecondsSinceEpoch((e[0] as int) * 1000, isUtc: true),
        open: double.parse(e[1]),
        close: double.parse(e[2]),
        high: double.parse(e[3]),
        low: double.parse(e[4]),
        volume: double.parse(e[5]),
      ));
    }
    return out.reversed.toList();
  }

  @override
  Future<Map<String, dynamic>> getOrderBook({required String symbol, int limit = 20}) async {
    final r = await _dio.get('/api/v1/market/orderbook/level2_20', queryParameters: {
      'symbol': symbol.replaceAll('USDT', '-USDT'),
    });
    return r.data as Map<String, dynamic>;
  }
}