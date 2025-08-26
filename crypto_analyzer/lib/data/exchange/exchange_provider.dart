import 'package:dio/dio.dart';
import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';

abstract class IExchangeProvider {
  String get name;
  Future<List<Candle>> getHistoricalCandles({required String symbol, required Timeframe tf, int limit});
  Future<Map<String, dynamic>> getOrderBook({required String symbol, int limit});
}

class HttpHelper {
  static Dio build(String base) => Dio(BaseOptions(baseUrl: base, connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20)));
}