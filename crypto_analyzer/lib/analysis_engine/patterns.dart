import '../domain/entities/candle.dart';

class DetectedPattern {
  final String name;
  final DateTime at;
  final double confidence;
  DetectedPattern(this.name, this.at, this.confidence);
}

// Very simple double-top/bottom heuristic
List<DetectedPattern> detectSimplePatterns(List<Candle> c) {
  final out = <DetectedPattern>[];
  if (c.length < 30) return out;
  for (var i = 5; i < c.length - 5; i++) {
    final prev = c[i-5].close;
    final cur = c[i].close;
    final next = c[i+5].close;
    // double bottom-ish
    if ((prev - cur).abs()/cur < 0.01 && next > cur*1.02) {
      out.add(DetectedPattern('Double Bottom (simple)', c[i].time, 0.55));
    }
    // double top-ish
    if ((prev - cur).abs()/cur < 0.01 && next < cur*0.98) {
      out.add(DetectedPattern('Double Top (simple)', c[i].time, 0.55));
    }
  }
  return out;
}