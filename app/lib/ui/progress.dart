import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/food.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'chart.dart';
import 'food_day.dart';
import 'food_widgets.dart';
import 'nutrition.dart';
import 'goal_card.dart';
import 'labels.dart';
import 'measure_form.dart';
import 'share.dart';
import 'today.dart';
import 'training_panels.dart';
import 'widgets.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});
  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  SeriesKey _series = (kind: MeasurementKind.weight, label: null);
  int? _days = 90;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final recorded = <SeriesKey>{
      for (final m in data.measurements) ?seriesOf(m),
    }.toList()..sort(compareSeries);
    final series = recorded.contains(_series) ? _series : recorded.firstOrNull;
    final all = data.measurements.where((m) => seriesOf(m) == series).toList();
    final now = data.store.now();
    final week = thisWeeksWorkouts(data);
    final from = _days == null
        ? ''
        : formatDate(DateTime(now.year, now.month, now.day - _days!));
    final shown = all.where((m) => m.measuredOn.compareTo(from) >= 0).toList();
    return PageBody(
      maxWidth: 900,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Progress', style: theme.textTheme.headlineMedium),
            ),
            if (data.targets.isNotEmpty || week.done > 0)
              IconButton(
                tooltip: 'Share my progress',
                icon: const Icon(Icons.share),
                onPressed: () => openShare(
                  context,
                  progressToShare(data, done: week.done, planned: week.planned),
                ),
              ),
            FilledButton.tonalIcon(
              onPressed: () => openMeasure(context),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        GoalCard(onTap: () => openGoal(context)),
        const TrainingPanel(),
        const FoodPanel(),
        if (series == null)
          const Panel(
            child: Text(
              'Add your first measurement to see your progress here.',
            ),
          )
        else ...[
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in recorded)
                      ChoiceChip(
                        label: Text(seriesName(s)),
                        selected: s == series,
                        onSelected: (_) => setState(() {
                          _series = s;
                          _showAll = false;
                        }),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<int?>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 30, label: Text('1 month')),
                      ButtonSegment(value: 90, label: Text('3 months')),
                      ButtonSegment(value: null, label: Text('All')),
                    ],
                    selected: {_days},
                    onSelectionChanged: (v) => setState(() => _days = v.first),
                  ),
                ),
                if (shown.isEmpty)
                  const SizedBox(
                    height: 120,
                    child: Center(child: Text('No readings in this period.')),
                  )
                else ...[
                  Text(
                    _change(shown, series, data.units),
                    style: theme.textTheme.titleMedium,
                  ),
                  TrendChart(
                    series: series,
                    readings: shown,
                    units: data.units,
                    target: data.targets[series]?.targetValue,
                  ),
                ],
              ],
            ),
          ),
          _Calculated(data: data),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    '${seriesName(series)} history',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                for (final m in _showAll ? all : all.take(8))
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      formatValue(m.value, series.kind.quantity, data.units),
                    ),
                    subtitle: Text(showDate(m.measuredOn)),
                    trailing: const Icon(
                      Icons.edit_outlined,
                      semanticLabel: 'Edit',
                    ),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) =>
                          EditMeasurementDialog(measurement: m, data: data),
                    ),
                  ),
                if (!_showAll && all.length > 8)
                  TextButton(
                    onPressed: () => setState(() => _showAll = true),
                    child: Text('Show all ${all.length}'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _change(
    List<Measurement> shown,
    SeriesKey series,
    UnitSystem units,
  ) {
    final latest = formatValue(shown.first.value, series.kind.quantity, units);
    if (shown.length == 1) {
      return '$latest on ${showDate(shown.single.measuredOn)}';
    }
    final change = toDisplay(
      shown.first.value - shown.last.value,
      series.kind.quantity,
      units,
    );
    final amount = formatNumber(change.abs());
    final since = showDate(shown.last.measuredOn);
    if (amount == '0') return '$latest, unchanged since $since';
    return '$latest, ${change < 0 ? 'down' : 'up'} $amount ${unitLabel(series.kind.quantity, units)} since $since';
  }
}

/// Numbers worked out from the latest readings. They are never stored.
class _Calculated extends StatelessWidget {
  const _Calculated({required this.data});
  final AccountData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = data.profile!;
    final weight = latestOf(data.measurements, MeasurementKind.weight);
    final waist = latestOf(data.measurements, MeasurementKind.waist);
    final fat = bodyFat(profile, data.measurements);
    final items = [
      if (weight != null)
        (
          'BMI',
          formatNumber(bmi(weightKg: weight.value, heightCm: profile.heightCm)),
        ),
      if (waist != null)
        (
          'Waist to height',
          waistToHeight(
            waistCm: waist.value,
            heightCm: profile.heightCm,
          ).toStringAsFixed(2),
        ),
      if (fat != null)
        (
          fat.estimated ? 'Body fat (estimate)' : 'Body fat',
          '${formatNumber(fat.percent)}%',
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Wrap(
            spacing: 40,
            runSpacing: 16,
            children: [
              for (final (name, value) in items)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.bodySmall),
                    Text(value, style: theme.textTheme.headlineSmall),
                  ],
                ),
            ],
          ),
          if (fat == null)
            Text(
              profile.sex == 'female'
                  ? 'Add neck, waist and hips to see a body fat estimate.'
                  : 'Add neck and belly to see a body fat estimate.',
              style: theme.textTheme.bodySmall,
            ),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HowWeCalculate()),
            ),
            child: const Text('How we calculate this'),
          ),
        ],
      ),
    );
  }
}

class HowWeCalculate extends StatelessWidget {
  const HowWeCalculate({super.key});
  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('How we calculate this')),
      body: PageBody(
        children: [
          Text('BMI', style: heading),
          const Text(
            'Weight in kilograms divided by height in meters, squared. It does not tell muscle from fat.',
          ),
          Text('Waist to height', style: heading),
          const Text('Waist divided by height, in the same unit.'),
          Text('Calories and protein', style: heading),
          const Text(
            'Resting calories come from the Mifflin-St Jeor equation, with your weight, height, age and sex. We add '
            'your daily activity and planned workouts, then a little more or less for your goal, never under 1,200 '
            'calories a day for women or 1,500 for men. It is an estimate, so watch your weight over a few weeks.',
          ),
          Text('Water', style: heading),
          const Text(
            'Half an ounce for each pound you weigh, with 12 oz more on training days. A rule of thumb. Drink more '
            'when it is hot.',
          ),
          Text('Body fat (estimate)', style: heading),
          const Text(
            'The US Navy tape method (Hodgdon and Beckett, 1984). It uses height and neck with the belly for men, '
            'or with the waist and hips for women. It can be several points off for one person, so watch the trend. '
            'If you enter body fat yourself, we show your number instead.',
          ),
          Text('Predicted results', style: heading),
          const Text(
            'A published model of how the body uses energy (Hall and others, The Lancet, 2011), worked out day by day. '
            'As you lose weight you burn less, so the loss slows down, as it does in real life. We add an estimate of '
            'muscle gain for people who lift and eat enough protein, and change belly and waist with your fat, using '
            'your own past measurements when there are enough. Every 2 weeks your weigh-ins correct the prediction.',
          ),
          const Text(disclaimer),
        ],
      ),
    );
  }
}

/// How the last 7 days of eating compare with the plan.
class FoodPanel extends StatelessWidget {
  const FoodPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final today = formatDate(data.store.now());
    // Today is still going on, so it would pull the average down.
    final from = nextDay(today, -7);
    final (:total, :days) = logsTotal(
      data.foodLogs.where(
        (l) => l.eatenOn.compareTo(from) >= 0 && l.eatenOn.compareTo(today) < 0,
      ),
    );
    if (days == 0) return const SizedBox.shrink();
    final plan = data.mealPlanFor(today);
    final target = plan?.averageCalories ?? data.targetsOn(today)?.calories;
    final protein = plan?.proteinG ?? data.targetsOn(today)?.protein;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Food', style: theme.textTheme.titleMedium),
          Text(
            'You logged $days of the last 7 days. On those days you ate about '
            '${formatThousands(total.of(Nutrient.calories) / days)} kcal'
            '${target == null ? '' : ' (target ${formatThousands(target)})'} and '
            '${(total.of(Nutrient.protein) / days).round()} g protein'
            '${protein == null ? '' : ' (target $protein)'}.',
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => openNutrition(context, today),
                child: const Text('Vitamins and minerals'),
              ),
              TextButton(
                onPressed: () => openFoodDay(context, nextDay(today, -1)),
                child: const Text('See each day'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
