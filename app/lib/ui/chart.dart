import 'dart:math';

import 'package:fitness_core/fitness_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import 'labels.dart';

/// One measurement over time. The history list below it is the same data as a
/// table. [readings] are newest first.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.series,
    required this.readings,
    required this.units,
    this.target,
  });
  final SeriesKey series;
  final List<Measurement> readings;
  final UnitSystem units;

  /// The goal's target in stored units, drawn as a dashed line.
  final double? target;

  static double _day(String date) =>
      parseDate(date)!.millisecondsSinceEpoch / Duration.millisecondsPerDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quantity = series.kind.quantity;
    // Two readings on one day: the later one counts.
    final byDay = <double, double>{
      for (final m in readings.reversed)
        _day(m.measuredOn): toDisplay(m.value, quantity, units),
    };
    final spots = [for (final e in byDay.entries) FlSpot(e.key, e.value)]
      ..sort((a, b) => a.x.compareTo(b.x));
    final goal = target == null ? null : toDisplay(target!, quantity, units);
    final values = [...spots.map((s) => s.y), ?goal];
    final low = values.reduce(min), high = values.reduce(max);
    final step = _step(max(high - low, 2) / 3);
    final minY = ((low - step * 0.2) / step).floor() * step;
    final maxY = ((high + step * 0.2) / step).ceil() * step;
    // A little room on each side keeps a single reading in the middle.
    final span = max(spots.last.x - spots.first.x, 6.0);
    final middle = (spots.last.x + spots.first.x) / 2;
    final minX = middle - span / 2, maxX = middle + span / 2;
    final label = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    String date(double day, {bool year = false}) {
      final text = showDate(
        formatDate(
          DateTime.fromMillisecondsSinceEpoch(
            (day * Duration.millisecondsPerDay).round(),
            isUtc: true,
          ),
        ),
      );
      return year ? text : text.split(',').first;
    }

    return Semantics(
      label:
          '${seriesName(series)} chart, ${spots.length} ${spots.length == 1 ? 'day' : 'days'}, '
          'latest ${formatNumber(spots.last.y)} ${unitLabel(quantity, units)}',
      child: SizedBox(
        height: 240,
        child: LineChart(
          duration: Duration.zero,
          LineChartData(
            minX: minX,
            maxX: maxX,
            minY: minY,
            maxY: maxY,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: step,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: colors.outlineVariant, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  interval: step,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(formatNumber(v), style: label),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: span,
                  // Only the first and last day, so labels never run together.
                  getTitlesWidget: (v, meta) => v != minX && v != maxX
                      ? const SizedBox.shrink()
                      : SideTitleWidget(
                          meta: meta,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(
                            meta,
                            distanceFromEdge: 0,
                          ),
                          child: Text(date(v), style: label),
                        ),
                ),
              ),
            ),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                if (goal != null)
                  HorizontalLine(
                    y: goal,
                    color: colors.onSurfaceVariant,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      style: label,
                      labelResolver: (_) => 'Target ${formatNumber(goal)}',
                    ),
                  ),
              ],
            ),
            lineTouchData: LineTouchData(
              touchSpotThreshold: 40,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => colors.inverseSurface,
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItems: (touched) => [
                  for (final s in touched)
                    LineTooltipItem(
                      '${formatNumber(s.y)} ${unitLabel(quantity, units)}\n${date(s.x, year: true)}',
                      TextStyle(color: colors.onInverseSurface),
                    ),
                ],
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                color: colors.primary,
                barWidth: 2,
                isCurved: false,
                dotData: FlDotData(
                  show: spots.length <= 40,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 4,
                    color: colors.primary,
                    strokeWidth: 2,
                    strokeColor: colors.surface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A round step of 1, 2 or 5 times a power of ten.
  static double _step(double rough) {
    final power = pow(10, (log(rough) / ln10).floor()).toDouble();
    for (final m in [1, 2, 5]) {
      if (rough <= m * power) return m * power;
    }
    return 10 * power;
  }
}
