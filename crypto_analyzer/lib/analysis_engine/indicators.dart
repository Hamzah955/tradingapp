import '../domain/entities/candle.dart';

List<double?> ema(List<double> values, int length) {
  if (values.isEmpty || length <= 0) return List.filled(values.length, null);
  final k = 2 / (length + 1);
  final out = List<double?>.filled(values.length, null);
  double? prev;
  for (var i = 0; i < values.length; i++) {
    final v = values[i];
    prev = prev == null ? v : (v - prev) * k + prev;
    out[i] = prev;
  }
  return out;
}

List<double?> rsi(List<Candle> candles, int length) {
  if (candles.length < length + 1) return List.filled(candles.length, null);
  final gains = <double>[]; final losses = <double>[];
  for (var i = 1; i < candles.length; i++) {
    final ch = candles[i].close - candles[i-1].close;
    gains.add(ch > 0 ? ch : 0);
    losses.add(ch < 0 ? -ch : 0);
  }
  double avgGain = 0, avgLoss = 0;
  for (var i = 0; i < length; i++) { avgGain += gains[i]; avgLoss += losses[i]; }
  avgGain /= length; avgLoss /= length;
  final rsis = List<double?>.filled(candles.length, null);
  double rs = avgGain / (avgLoss == 0 ? 1e-9 : avgLoss);
  rsis[length] = 100 - (100 / (1 + rs));
  for (var i = length+1; i < candles.length; i++) {
    avgGain = (avgGain * (length - 1) + gains[i-1]) / length;
    avgLoss = (avgLoss * (length - 1) + losses[i-1]) / length;
    rs = avgGain / (avgLoss == 0 ? 1e-9 : avgLoss);
    rsis[i] = 100 - (100 / (1 + rs));
  }
  return rsis;
}

List<double?> macd(List<double> values, {int fast=12, int slow=26, int signal=9}) {
  if (values.isEmpty) return List.filled(values.length, null);
  final efast = ema(values, fast);
  final eslow = ema(values, slow);
  final macdLine = List<double?>.generate(values.length, (i) => (efast[i] != null && eslow[i] != null) ? (efast[i]! - eslow[i]!) : null);
  final raw = macdLine.map((e) => e ?? 0).toList();
  final signalLine = ema(raw, signal);
  final hist = List<double?>.generate(values.length, (i) => (macdLine[i] != null && signalLine[i] != null) ? (macdLine[i]! - signalLine[i]!) : null);
  return hist;
}