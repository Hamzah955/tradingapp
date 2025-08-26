import '../domain/entities/candle.dart';
import 'indicators.dart';
import 'sr_detector.dart';
import 'fibonacci.dart';

class TradeSignal {
  final String side; // BUY/SELL
  final double entry;
  final double stop;
  final double take;
  final double rr; // risk:reward
  final double confidence; // 0..1
  final String reason;
  final DateTime at;
  TradeSignal({required this.side, required this.entry, required this.stop, required this.take, required this.rr, required this.confidence, required this.reason, required this.at});
}

double _distancePct(double a, double b) => ((a - b).abs() / b) * 100.0;

List<TradeSignal> generateSignals(List<Candle> c) {
  // Signals use ONLY: RSI(14) momentum + Support/Resistance + Fibonacci retracement (points 2,3,4)
  if (c.length < 70) return [];
  final closes = c.map((e)=>e.close).toList();
  final rsi14 = rsi(c, 14);

  // last valid RSI and previous for cross detection
  double? lastRsi; double? prevRsi;
  for (int i = rsi14.length - 1; i >= 0; i--) {
    if (rsi14[i] != null) { lastRsi = rsi14[i]; break; }
  }
  for (int i = rsi14.length - 2; i >= 0; i--) {
    if (rsi14[i] != null) { prevRsi = rsi14[i]; break; }
  }
  if (lastRsi == null || prevRsi == null) return [];

  final sr = detectSR(c);
  final fibs = fibRetracement(c);
  final px = c.last.close;

  // nearest S/R level
  final nearSR = sr.isNotEmpty ? sr.reduce((a,b)=> (a.distancePct < b.distancePct) ? a : b) : null;
  // nearest Fib level
  final nearFib = fibs.isNotEmpty ? fibs.reduce((a,b)=> ((a.price - px).abs() < (b.price - px).abs()) ? a : b) : null;

  final out = <TradeSignal>[];

  // BUY conditions:
  // - RSI cross up above 50 (prev < 50 && last >= 50) OR RSI in 45..60 and rising
  // - price near a Support OR near Fib (0.5 or 0.618) within ~0.6%
  final bool rsiCrossUp = (prevRsi < 50 && lastRsi >= 50) || (lastRsi > prevRsi && lastRsi >= 45 && lastRsi <= 60);
  final bool nearSupport = nearSR != null && (nearSR.price <= px) && (nearSR.distancePct <= 0.6);
  final bool nearKeyFib = nearFib != null && (nearFib.ratio == 0.5 || nearFib.ratio == 0.618) && (_distancePct(px, nearFib.price) <= 0.6);

  if (rsiCrossUp && (nearSupport || nearKeyFib)) {
    final entry = px;
    // Stop: slightly below support/fib (~0.8% buffer)
    final ref = nearSupport ? nearSR!.price : (nearFib?.price ?? px*0.99);
    final stop = ref * 0.992; // 0.8% below ref
    // Take: R:R target ~1.8x (or next resistance if available)
    final rrTarget = 1.8;
    final risk = (entry - stop).abs();
    final take = entry + rrTarget * risk;
    // Confidence: base 0.6 + bonus from closeness to ref and rsi slope
    final closeness = nearSupport ? (0.6 - (nearSR!.distancePct/100)).clamp(0.0, 0.6) : (nearFib!=null ? (0.6 - (_distancePct(px, nearFib!.price)/100)).clamp(0.0, 0.6) : 0.0);
    final slope = ((lastRsi - prevRsi).abs()/100).clamp(0.0, 0.2);
    final conf = (0.6 + closeness + slope).clamp(0.0, 0.95);
    out.add(TradeSignal(side: 'BUY', entry: entry, stop: stop, take: take, rr: (take-entry)/risk, confidence: conf, reason: 'RSI صاعد + قرب دعم/فيبو', at: c.last.time));
  }

  // SELL conditions:
  // - RSI cross down below 50 (prev > 50 && last <= 50) OR RSI in 40..55 and falling
  // - price near a Resistance OR near Fib (0.5 or 0.618) within ~0.6%
  final bool rsiCrossDown = (prevRsi > 50 && lastRsi <= 50) || (lastRsi < prevRsi && lastRsi >= 40 && lastRsi <= 55);
  final bool nearResistance = nearSR != null && (nearSR.price >= px) && (nearSR.distancePct <= 0.6);
  final bool nearKeyFibS = nearFib != null && (nearFib.ratio == 0.5 || nearFib.ratio == 0.618) && (_distancePct(px, nearFib.price) <= 0.6);

  if (rsiCrossDown && (nearResistance || nearKeyFibS)) {
    final entry = px;
    // Stop: slightly above resistance/fib (~0.8% buffer)
    final ref = nearResistance ? nearSR!.price : (nearFib?.price ?? px*1.01);
    final stop = ref * 1.008;
    final rrTarget = 1.8;
    final risk = (stop - entry).abs();
    final take = entry - rrTarget * risk;
    final closeness = nearResistance ? (0.6 - (nearSR!.distancePct/100)).clamp(0.0, 0.6) : (nearFib!=null ? (0.6 - (_distancePct(px, nearFib!.price)/100)).clamp(0.0, 0.6) : 0.0);
    final slope = ((prevRsi - lastRsi).abs()/100).clamp(0.0, 0.2);
    final conf = (0.6 + closeness + slope).clamp(0.0, 0.95);
    out.add(TradeSignal(side: 'SELL', entry: entry, stop: stop, take: take, rr: (entry-take)/risk, confidence: conf, reason: 'RSI هابط + قرب مقاومة/فيبو', at: c.last.time));
  }

  return out;
}