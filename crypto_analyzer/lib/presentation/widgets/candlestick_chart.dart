import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../domain/entities/candle.dart';

class CandleChart extends StatelessWidget {
  final List<Candle> data;
  final List<_Pt>? emaLine;
  final List<double>? srLevels;
  final List<double>? fibLevels;
  final bool showVolume;
  const CandleChart({super.key, required this.data, this.emaLine, this.srLevels, this.fibLevels, this.showVolume = true});

  @override
  Widget build(BuildContext context) {
    final yAxis = NumericAxis();
    final List<ChartSeries<dynamic, DateTime>> series = [
      CandleSeries<Candle, DateTime>(
        dataSource: data,
        xValueMapper: (c, _) => c.time.toLocal(),
        lowValueMapper: (c, _) => c.low,
        highValueMapper: (c, _) => c.high,
        openValueMapper: (c, _) => c.open,
        closeValueMapper: (c, _) => c.close,
      ),
      if (emaLine != null)
        LineSeries<_Pt, DateTime>(
          dataSource: emaLine!,
          xValueMapper: (p, _) => p.t,
          yValueMapper: (p, _) => p.v,
        ),
    ];
    if (showVolume) {
      series.add(ColumnSeries<Candle, DateTime>(
        yAxisName: 'vol',
        dataSource: data,
        xValueMapper: (c, _) => c.time.toLocal(),
        yValueMapper: (c, _) => c.volume,
        width: 0.8,
      ));
    }

    return SfCartesianChart(
      enableAxisAnimation: true,
      trackballBehavior: TrackballBehavior(enable: true, activationMode: ActivationMode.singleTap, tooltipDisplayMode: TrackballDisplayMode.floatAllPoints),
      primaryXAxis: DateTimeAxis(intervalType: DateTimeIntervalType.auto),
      primaryYAxis: yAxis,
      axes: [NumericAxis(name: 'vol', opposedPosition: true, interval: null, title: AxisTitle(text: 'Vol'))],
      series: series,
      plotAreaBorderWidth: 0,
      annotations: [
        if (srLevels != null)
          for (final p in srLevels!) CartesianChartAnnotation(
            widget: Container(width: double.infinity, height: 1, color: Colors.grey),
            coordinateUnit: CoordinateUnit.point,
            x: data.isNotEmpty ? data.last.time.toLocal() : DateTime.now(),
            y: p,
            horizontalAlignment: ChartAlignment.near,
            region: AnnotationRegion.chart,
          ),
      ],
    );
  }
}

class _Pt { final DateTime t; final double v; _Pt(this.t,this.v); }
List<_Pt> zipEma(List<Candle> c, List<double?> ema) {
  final out = <_Pt>[];
  for (var i = 0; i < c.length; i++) {
    final v = ema[i];
    if (v != null) out.add(_Pt(c[i].time.toLocal(), v));
  }
  return out;
}