import '../domain/entities/candle.dart';

class SRLevel {
  final double price; final int touches; final double distancePct; final double strength;
  SRLevel(this.price, this.touches, this.distancePct, this.strength);
}

List<SRLevel> detectSR(List<Candle> c, {int pivot = 3, double tolerancePct = 0.2}) {
  if (c.length < pivot*2+1) return [];
  final levels = <double>[];
  for (var i = pivot; i < c.length - pivot; i++) {
    bool isHigh = true, isLow = true;
    for (var k = i-pivot; k <= i+pivot; k++) {
      if (c[i].high < c[k].high) isHigh = false;
      if (c[i].low  > c[k].low ) isLow  = false;
    }
    if (isHigh) levels.add(c[i].high);
    if (isLow)  levels.add(c[i].low);
  }
  levels.sort();
  final grouped = <double>[];
  for (final p in levels) {
    if (grouped.isEmpty || (((p - grouped.last).abs() / grouped.last) * 100) > tolerancePct) {
      grouped.add(p);
    }
  }
  final px = c.last.close;
  final out = <SRLevel>[];
  for (final g in grouped) {
    final touches = c.where((k) => ((k.high - g).abs()/g*100 < tolerancePct) || ((k.low - g).abs()/g*100 < tolerancePct)).length;
    final distance = ((px - g).abs()/g)*100;
    final strength = touches / (1 + distance/5);
    out.add(SRLevel(g, touches, distance, strength));
  }
  out.sort((a,b)=> b.strength.compareTo(a.strength));
  return out.take(10).toList();
}