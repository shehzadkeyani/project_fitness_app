import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'chart.dart';
import 'goal_card.dart';
import 'labels.dart';
import 'measure_form.dart';
import 'today.dart';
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
    final recorded =
        <SeriesKey>{for (final m in data.measurements) ?seriesOf(m)}.toList()
          ..sort(
            (a, b) => a.kind.index != b.kind.index
                ? a.kind.index - b.kind.index
                : (a.label ?? '').compareTo(b.label ?? ''),
          );
    final series = recorded.contains(_series) ? _series : recorded.firstOrNull;
    final all = data.measurements.where((m) => seriesOf(m) == series).toList();
    final now = data.store.now();
    final from = _days == null
        ? ''
        : formatDate(DateTime(now.year, now.month, now.day - _days!));
    final shown = all.where((m) => m.measuredOn.compareTo(from) >= 0).toList();
    final goal = data.goal;
    return PageBody(
      maxWidth: 900,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Progress', style: theme.textTheme.headlineMedium),
            ),
            FilledButton.tonalIcon(
              onPressed: () => openMeasure(context),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        GoalCard(onTap: () => openGoal(context)),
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
                    target: goal?.targetKind == series.kind.wire
                        ? goal?.targetValue
                        : null,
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
          Text('Body fat (estimate)', style: heading),
          const Text(
            'The US Navy tape method (Hodgdon and Beckett, 1984). It uses height and neck with the belly for men, '
            'or with the waist and hips for women. It can be several points off for one person, so watch the trend. '
            'If you enter body fat yourself, we show your number instead.',
          ),
          const Text(disclaimer),
        ],
      ),
    );
  }
}
