import 'dart:math';

import 'package:fitness_core/fitness_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'labels.dart';

/// Weight in kg by day.
class ChartLine {
  const ChartLine({
    required this.name,
    required this.color,
    required this.points,
    this.low,
    this.high,
  });
  final String name;
  final Color color;
  final List<({int day, double kg})> points;

  /// The likely range, drawn as a band. The same days as [points].
  final List<double>? low;
  final List<double>? high;
}

/// One color for each plan, in the order plans are listed. It stays the same
/// when others are left out. Checked for color blindness on both surfaces.
Color planColor(BuildContext context, int index) =>
    Theme.of(context).brightness == Brightness.light
    ? const [
        Color(0xFF257DE0),
        Color(0xFFF47230),
        Color(0xFF00B894),
        Color(0xFFF2A600),
      ][index % 4]
    : const [
        Color(0xFF338CED),
        Color(0xFFE76624),
        Color(0xFF00A888),
        Color(0xFFD28E05),
      ][index % 4];

/// Predicted weight over time, with real weigh-ins as dots.
class PredictionChart extends StatelessWidget {
  const PredictionChart({
    super.key,
    required this.lines,
    required this.start,
    required this.days,
    required this.units,
    this.weighIns = const [],
    this.target,
  });
  final List<ChartLine> lines;
  final DateTime start;
  final int days;
  final UnitSystem units;
  final List<({int day, double kg})> weighIns;

  /// The person's weight target, in kg.
  final double? target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    double show(double kg) => toDisplay(kg, Quantity.mass, units);
    final unit = unitLabel(Quantity.mass, units);
    final values = [
      for (final l in lines) ...[
        for (final p in l.points) show(p.kg),
        ...?l.low?.map(show),
        ...?l.high?.map(show),
      ],
      for (final w in weighIns) show(w.kg),
    ];
    final lowest = values.reduce(min), highest = values.reduce(max);
    // A target far outside would flatten everything else.
    final aim = target == null ? null : show(target!);
    final room = max(highest - lowest, 4.0);
    final showAim =
        aim != null && aim > lowest - room / 2 && aim < highest + room / 2;
    final bottom = showAim ? min(lowest, aim) : lowest;
    final top = showAim ? max(highest, aim) : highest;
    final step = _step(max(top - bottom, 4) / 4);
    final minY = (bottom / step - 0.1).floor() * step;
    final maxY = (top / step + 0.1).ceil() * step;
    final small = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    String date(double day) =>
        showDate(formatDate(start.add(Duration(days: day.round()))));

    final bars = <LineChartBarData>[];
    final bands = <BetweenBarsData>[];
    LineChartBarData line(
      Iterable<FlSpot> spots,
      Color color, {
      double width = 2,
    }) => LineChartBarData(
      spots: spots.toList(),
      color: color,
      barWidth: width,
      isStrokeCapRound: true,
      dotData: const FlDotData(show: false),
    );
    for (final l in lines) {
      if (l.low case final low?) {
        for (final edge in [low, l.high!]) {
          bars.add(
            line(
              [
                for (final (i, p) in l.points.indexed)
                  FlSpot(p.day.toDouble(), show(edge[i])),
              ],
              Colors.transparent,
              width: 0,
            ),
          );
        }
        bands.add(
          BetweenBarsData(
            fromIndex: bars.length - 2,
            toIndex: bars.length - 1,
            color: l.color.withValues(alpha: 0.14),
          ),
        );
      }
    }
    final names = <int, String>{};
    for (final l in lines) {
      names[bars.length] = l.name;
      bars.add(
        line(
          l.points.map((p) => FlSpot(p.day.toDouble(), show(p.kg))),
          l.color,
        ),
      );
    }
    if (weighIns.isNotEmpty) {
      names[bars.length] = 'Your weight';
      bars.add(
        LineChartBarData(
          spots: [
            for (final w in weighIns) FlSpot(w.day.toDouble(), show(w.kg)),
          ],
          color: Colors.transparent,
          barWidth: 0,
          dotData: FlDotData(
            getDotPainter: (_, _, _, _) => FlDotCirclePainter(
              radius: 4,
              color: colors.onSurface,
              strokeWidth: 2,
              strokeColor: colors.surface,
            ),
          ),
        ),
      );
    }
    final ends = [
      for (final l in lines)
        '${l.name} ends at ${formatNumber(show(l.points.last.kg))} $unit',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (lines.length > 1 || weighIns.isNotEmpty)
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final l in lines)
                _Key(
                  name: l.name,
                  mark: Container(width: 16, height: 3, color: l.color),
                ),
              if (weighIns.isNotEmpty)
                _Key(
                  name: 'Your weight',
                  mark: CircleAvatar(
                    radius: 4,
                    backgroundColor: colors.onSurface,
                  ),
                ),
            ],
          ),
        Semantics(
          label: 'Chart of weight over time. ${ends.join('. ')}.',
          child: SizedBox(
            height: 240,
            child: LineChart(
              duration: Duration.zero,
              LineChartData(
                minX: 0,
                maxX: days.toDouble(),
                minY: minY,
                maxY: maxY,
                clipData: const FlClipData.none(),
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
                        child: Text(formatNumber(v), style: small),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: days.toDouble(),
                      getTitlesWidget: (v, meta) => v != 0 && v != days
                          ? const SizedBox.shrink()
                          : SideTitleWidget(
                              meta: meta,
                              fitInside: SideTitleFitInsideData.fromTitleMeta(
                                meta,
                                distanceFromEdge: 0,
                              ),
                              child: Text(date(v), style: small),
                            ),
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  extraLinesOnTop: false,
                  horizontalLines: [
                    if (showAim)
                      HorizontalLine(
                        y: aim,
                        color: colors.onSurfaceVariant,
                        strokeWidth: 1.5,
                        dashArray: [6, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          // Lines start away from the target, so nothing is under it.
                          alignment: Alignment.topLeft,
                          style: small,
                          labelResolver: (_) =>
                              'Target ${formatNumber(aim)} $unit',
                        ),
                      ),
                  ],
                ),
                lineTouchData: LineTouchData(
                  touchSpotThreshold: 24,
                  getTouchedSpotIndicator: (bar, spots) => [
                    for (final _ in spots)
                      bar.color == Colors.transparent
                          ? null
                          : TouchedSpotIndicatorData(
                              FlLine(color: colors.outline, strokeWidth: 1),
                              const FlDotData(),
                            ),
                  ],
                  touchTooltipData: LineTouchTooltipData(
                    maxContentWidth: 220,
                    getTooltipColor: (_) => colors.inverseSurface,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (touched) {
                      final first = touched
                          .where((s) => names.containsKey(s.barIndex))
                          .firstOrNull;
                      return [
                        for (final s in touched)
                          if (names[s.barIndex] case final name?)
                            LineTooltipItem(
                              '${s == first ? '${date(s.x)}\n' : ''}$name: ${formatNumber(s.y)} $unit',
                              TextStyle(color: colors.onInverseSurface),
                            )
                          else
                            null,
                      ];
                    },
                  ),
                ),
                betweenBarsData: bands,
                lineBarsData: bars,
              ),
            ),
          ),
        ),
      ],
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

class _Key extends StatelessWidget {
  const _Key({required this.name, required this.mark});
  final String name;
  final Widget mark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      mark,
      Flexible(child: Text(name)),
    ],
  );
}

/// The points to draw: every day for a short time, and at most about 200.
List<({int day, double kg})> thinned(Iterable<({int day, double kg})> days) {
  final list = days.toList();
  final every = (list.length / 200).ceil();
  return [
    for (final (i, d) in list.indexed)
      if (i % every == 0 || i == list.length - 1) d,
  ];
}
