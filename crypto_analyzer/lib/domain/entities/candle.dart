class Candle {
  final DateTime time;
  final double open, high, low, close, volume;
  Candle({required this.time, required this.open, required this.high, required this.low, required this.close, required this.volume});

  static Candle fromBinanceKline(List<dynamic> e) {
    final ts = DateTime.fromMillisecondsSinceEpoch(e[0] as int, isUtc: true);
    return Candle(
      time: ts,
      open: double.parse(e[1]),
      high: double.parse(e[2]),
      low: double.parse(e[3]),
      close: double.parse(e[4]),
      volume: double.parse(e[5]),
    );
  }

  Map<String, dynamic> toMap() => {
    't': time.millisecondsSinceEpoch,
    'o': open,
    'h': high,
    'l': low,
    'c': close,
    'v': volume,
  };

  static Candle fromMap(Map m) => Candle(
    time: DateTime.fromMillisecondsSinceEpoch(m['t'] as int, isUtc: true),
    open: (m['o'] as num).toDouble(),
    high: (m['h'] as num).toDouble(),
    low: (m['l'] as num).toDouble(),
    close: (m['c'] as num).toDouble(),
    volume: (m['v'] as num).toDouble(),
  );
}