import '../domain/entities/candle.dart';

class FibLevel { final double ratio; final double price; FibLevel(this.ratio,this.price); }

List<FibLevel> fibRetracement(List<Candle> c) {
  if (c.length < 2) return [];
  final n = (c.length * 0.25).clamp(20, 120).toInt();
  final recent = c.sublist(c.length - n);
  double high = recent.first.high, low = recent.first.low;
  for (final x in recent) { if (x.high > high) high = x.high; if (x.low < low) low = x.low; }
  final ratios = [0.236, 0.382, 0.5, 0.618, 0.786];
  return ratios.map((r){
    final price = high - (high - low) * r;
    return FibLevel(r, price);
  }).toList();
}