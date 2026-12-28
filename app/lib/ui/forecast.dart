import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/custom_plans.dart';
import 'account_data.dart';
import 'labels.dart';
import 'plan_data.dart';
import 'prediction_chart.dart';
import 'predictor.dart';
import 'widgets.dart';

/// The prediction of the plan in use next to what the scale says. Hidden when
/// there is none.
class ForecastPanel extends StatefulWidget {
  const ForecastPanel({super.key});
  @override
  State<ForecastPanel> createState() => _ForecastPanelState();
}

class _ForecastPanelState extends State<ForecastPanel> {
  // Fitting takes a moment, so it is done once for the same numbers.
  (SavedPrediction, List<Measurement>, String)? _of;
  late Forecast _forecast;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final p = data.runningPrediction;
    final now = data.store.now();
    final tooFast = losingTooFast(data.measurements, now);
    if (p == null && !tooFast) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (tooFast)
          Panel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Icon(Icons.warning_amber, color: theme.colorScheme.error),
                Expanded(
                  child: Text(
                    'You have lost more than ${data.units == UnitSystem.us ? '2 lb' : '0.9 kg'} a week for the last 3 weeks. '
                    'That is faster than is usually safe. Eat a little more, and talk to a doctor if you did not mean to lose weight.',
                  ),
                ),
              ],
            ),
          ),
        if (p != null) _panel(context, data, p, now),
      ],
    );
  }

  Widget _panel(
    BuildContext context,
    AccountData data,
    SavedPrediction p,
    DateTime now,
  ) {
    final theme = Theme.of(context);
    final key = (p, data.measurements, formatDate(now));
    if (key != _of) {
      _of = key;
      _forecast = forecastOf(p, data.measurements, now);
    }
    final f = _forecast;
    final units = data.units;
    String weight(double kg) => formatValue(kg, Quantity.mass, units);
    final last = f.weighIns.where((w) => w.day > 0).lastOrNull;
    // One value is kept for each week, so days between are filled in.
    double planned(int day) {
      final week = (day ~/ 7).clamp(0, p.middle.length - 1);
      if (week + 1 >= p.middle.length) return p.middle.last;
      return p.middle[week] +
          (p.middle[week + 1] - p.middle[week]) * (day % 7) / 7;
    }

    final String said;
    if (last == null) {
      said = 'Weigh in at least once a week to see how you compare.';
    } else {
      final off = last.kg - planned(last.day);
      // Water alone moves the scale this much.
      said = off.abs() < 0.8
          ? 'At your last weigh-in you were right about where we expected.'
          : 'At your last weigh-in you were ${weight(off.abs())} ${off < 0 ? 'under' : 'over'} what we expected.';
    }
    final updated = f.updated;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Predicted and real weight',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                '${p.planName}, predicted on ${showDate(p.startsOn)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          if (p.days > lowConfidenceAfter) const LowConfidence(),
          Text(said),
          PredictionChart(
            start: parseDate(p.startsOn)!,
            days: p.days,
            units: units,
            weighIns: f.weighIns,
            target: data
                .targets[(kind: MeasurementKind.weight, label: null)]
                ?.targetValue,
            lines: [
              ChartLine(
                name: 'Prediction',
                color: theme.colorScheme.primary,
                points: [
                  for (final (i, kg) in p.middle.indexed) (day: i * 7, kg: kg),
                ],
                low: p.low,
                high: p.high,
              ),
              if (updated != null)
                ChartLine(
                  name: 'Corrected by your weigh-ins',
                  color: planColor(context, 1),
                  points: thinned(
                    updated.indexed.map((d) => (day: d.$1, kg: d.$2.weight)),
                  ),
                ),
            ],
          ),
          Text(
            updated == null
                ? 'After 2 weeks and 2 weigh-ins, we correct the prediction with your own numbers.'
                : 'With your own numbers, you would end at about ${weight(updated.last.weight)} instead of ${weight(p.middle.last)}.',
          ),
        ],
      ),
    );
  }
}
