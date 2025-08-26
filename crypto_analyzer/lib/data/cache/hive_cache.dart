import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/candle.dart';
import '../../core/utils/timeframes.dart';

class HiveCache {
  static Box get _box => Hive.box('candles');

  static String _key(String symbol, Timeframe tf) => 'candles|$symbol|${tf.name}';

  static Future<void> saveCandles(String symbol, Timeframe tf, List<Candle> list) async {
    final data = list.map((e) => e.toMap()).toList();
    await _box.put(_key(symbol, tf), data);
  }

  static List<Candle> loadCandles(String symbol, Timeframe tf) {
    final data = _box.get(_key(symbol, tf));
    if (data == null) return <Candle>[];
    final l = (data as List).cast<Map>().map(Candle.fromMap).toList();
    l.sort((a,b) => a.time.compareTo(b.time));
    return l;
  }
}