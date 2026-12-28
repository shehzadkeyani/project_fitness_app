import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/custom_plans.dart';
import '../logic/food.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'food_widgets.dart';
import 'health_form.dart';
import 'home.dart';
import 'labels.dart';
import 'my_plans.dart';
import 'plan.dart';
import 'plan_data.dart';
import 'prediction_chart.dart';
import 'profile_forms.dart';
import 'today.dart';
import 'subscription.dart';
import 'widgets.dart';

void openPredictor(BuildContext context, {String? planId}) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => PredictorPage(planId: planId)));

enum _Unit {
  weeks('Weeks', 7, 2, 260),
  months('Months', 365.25 / 12, 1, 60),
  years('Years', 365.25, 1, 5);

  const _Unit(this.label, this.days, this.least, this.most);
  final String label;
  final double days;
  final int least;
  final int most;
}

/// "in 12 weeks", "in 1 year".
String _period(int count, _Unit unit) {
  final name = unit.label.toLowerCase();
  return '$count ${count == 1 ? name.substring(0, name.length - 1) : name}';
}

typedef _Result = ({PlanOverview plan, Prediction prediction, int index});

/// What would happen after a period the person picks, for one plan or up to
/// three next to each other.
class PredictorPage extends StatefulWidget {
  const PredictorPage({super.key, this.planId});

  /// The plan to start with, or null for the one that is followed.
  final String? planId;
  @override
  State<PredictorPage> createState() => _PredictorPageState();
}

class _PredictorPageState extends State<PredictorPage> {
  final _count = TextEditingController(text: '12');
  _Unit _unit = _Unit.weeks;
  int _periods = 12;
  String? _error;
  Set<String?>? _chosen;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  void _setPeriod({String? text, _Unit? unit}) => setState(() {
    if (unit != null && unit != _unit) {
      // The same length in the new unit, as near as it gets.
      _periods = (_periods * _unit.days / unit.days).round().clamp(
        unit.least,
        unit.most,
      );
      _unit = unit;
      _count.text = '$_periods';
      _error = null;
      return;
    }
    final n = double.tryParse(text ?? '');
    if (n == null ||
        n != n.roundToDouble() ||
        n < _unit.least ||
        n > _unit.most) {
      _error = '${_unit.least} to ${_unit.most}';
    } else {
      _periods = n.round();
      _error = null;
    }
  });

  int get _days => (_periods * _unit.days).round().clamp(
    shortestPrediction,
    longestPrediction,
  );

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final all = data.overviews;
    final usable = [
      for (final o in all)
        if (o.hasWorkouts || o.plan.calories != null) o,
    ];
    final first =
        usable
            .where((o) => o.id == (widget.planId ?? data.ownPlan?.id))
            .firstOrNull ??
        usable.firstOrNull;
    final chosen = _chosen ?? {if (first != null) first.id};
    final start = data.starting;
    final blocker = data.blocker;
    return Scaffold(
      appBar: AppBar(title: const Text('Predict results')),
      body: PageBody(
        maxWidth: 800,
        children: [
          if (!data.canBuildPlans)
            const ClosedNotice(
              title: 'Predictions have stopped',
              text: 'Predictions you made before stay under My plans.',
            )
          else if (blocker != null)
            _blocked(context, blocker)
          else if (usable.isEmpty)
            const Text('Build a plan first. Then its results show up here.')
          else ...[
            if (usable.length > 1)
              FieldGroup(
                title: 'Plans to compare, up to 3',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in usable)
                      FilterChip(
                        label: Text(o.name),
                        selected: chosen.contains(o.id),
                        onSelected: !chosen.contains(o.id) && chosen.length == 3
                            ? null
                            : (on) {
                                final next = on
                                    ? {...chosen, o.id}
                                    : ({...chosen}..remove(o.id));
                                // One always stays.
                                if (next.isNotEmpty) {
                                  setState(() => _chosen = next);
                                }
                              },
                      ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    key: const Key('period'),
                    controller: _count,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => _setPeriod(text: v),
                    decoration: InputDecoration(
                      labelText: 'After',
                      errorText: _error,
                    ),
                  ),
                ),
                Expanded(
                  child: SegmentedButton<_Unit>(
                    showSelectedIcon: false,
                    segments: [
                      for (final u in _Unit.values)
                        ButtonSegment(value: u, label: Text(u.label)),
                    ],
                    selected: {_unit},
                    onSelectionChanged: (v) => _setPeriod(unit: v.first),
                  ),
                ),
              ],
            ),
            ..._results(context, data, start!, [
              for (final (i, o) in all.indexed)
                if (chosen.contains(o.id) && usable.contains(o))
                  (
                    plan: o,
                    prediction: predict(start, o.plan, _days),
                    index: i,
                  ),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _blocked(BuildContext context, Blocker why) => switch (why) {
    Blocker.weight => NoticePanel(
      title: 'Add your weight first',
      text: 'Every prediction starts from it.',
      action: 'Add weight',
      onAction: () => openMeasure(context),
    ),
    Blocker.healthCheck => NoticePanel(
      title: 'A quick health check',
      text: 'Whether we can predict anything depends on one of the answers.',
      action: 'Answer now',
      onAction: () => openHealthCheck(context),
    ),
    Blocker.pregnant => const NoticePanel(
      title: 'No predictions during pregnancy',
      text: 'The research behind them does not cover pregnancy, so a number here could mislead you. Your doctor or midwife can tell you what weight change to expect.',
    ),
  };

  List<Widget> _results(
    BuildContext context,
    AccountData data,
    Starting start,
    List<_Result> results,
  ) {
    if (results.isEmpty) return const [];
    final theme = Theme.of(context);
    final now = data.store.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final target =
        data.targets[(kind: MeasurementKind.weight, label: null)]?.targetValue;
    final single = results.length == 1;
    return [
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (single)
              _Headline(
                result: results.single,
                period: _period(_periods, _unit),
              )
            else
              Text(
                'Weight in ${_period(_periods, _unit)}',
                style: theme.textTheme.titleMedium,
              ),
            if (results.first.prediction.lowConfidence) const LowConfidence(),
            PredictionChart(
              start: today,
              days: _days,
              units: data.units,
              target: target,
              lines: [
                for (final r in results)
                  _lineOf(
                    r,
                    single
                        ? theme.colorScheme.primary
                        : planColor(context, r.index),
                    band: single,
                  ),
              ],
            ),
            if (single)
              Text(
                'The shaded area is the likely range. It allows for people burning more or less than average and for not following the plan exactly.',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
      for (final r in results)
        if (r.prediction.warnings.isNotEmpty)
          _Warnings(
            result: r,
            days: _days,
            period: _period(_periods, _unit),
            named: !single,
          ),
      if (single) ...[
        _Summary(result: results.single),
        _TargetDates(result: results.single, today: today),
        _OtherResults(plan: results.single.plan),
      ] else
        _Comparison(results: results),
      _NumbersOverTime(results: results, today: today),
      _Assumptions(start: start, plans: [for (final r in results) r.plan]),
      if (single) _Follow(result: results.single),
    ];
  }

  static ChartLine _lineOf(_Result r, Color color, {required bool band}) {
    final p = r.prediction;
    final points = thinned(p.days.map((d) => (day: d.day, kg: d.middle)));
    return ChartLine(
      name: r.plan.name,
      color: color,
      points: points,
      low: band ? [for (final d in points) p.days[d.day].low] : null,
      high: band ? [for (final d in points) p.days[d.day].high] : null,
    );
  }
}

class LowConfidence extends StatelessWidget {
  const LowConfidence({super.key});
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.secondary),
      const Expanded(
        child: Text(
          'Low confidence after 1 year. Few people keep exactly the same habits for so long, so read it as a direction, not a number.',
        ),
      ),
    ],
  );
}

class _Headline extends StatelessWidget {
  const _Headline({required this.result, required this.period});
  final _Result result;
  final String period;

  @override
  Widget build(BuildContext context) {
    final units = AccountScope.of(context).units;
    final theme = Theme.of(context);
    final p = result.prediction, last = p.last;
    String weight(double kg) => formatValue(kg, Quantity.mass, units);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.stopped
              ? 'About ${weight(last.middle)}, then the prediction stops'
              : 'About ${weight(last.middle)} in $period',
          style: theme.textTheme.headlineSmall,
        ),
        Text(
          'From ${weight(p.days.first.middle)} today. Likely between '
          '${weight(last.low)} and ${weight(last.high)}.',
        ),
        const SizedBox(height: 4),
        Text(
          'An estimate for following this plan all the way. Not a guarantee.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Warnings extends StatelessWidget {
  const _Warnings({
    required this.result,
    required this.days,
    required this.period,
    required this.named,
  });
  final _Result result;
  final int days;
  final String period;
  final bool named;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final p = result.prediction, start = p.start;
    final units = data.units;
    final safer = saferPlan(start, result.plan.plan, days);
    String text(PlanWarning w) => switch (w) {
      PlanWarning.fewCalories =>
        'It has fewer than ${formatThousands(start.lowestCalories)} calories a day, which is too few for most ${start.female ? 'women' : 'men'} without a doctor’s help.',
      PlanWarning.fastLoss =>
        'You would lose more than ${units == UnitSystem.us ? '2 lb' : '0.9 kg'} a week. That costs muscle and is hard to keep up.',
      PlanWarning.veryLean =>
        'Your body fat would drop to about ${p.last.fatPercent.round()}%, which is harmful. The prediction stops there, on day ${p.last.day}.',
      PlanWarning.underweight =>
        'You would end up underweight, with a BMI under 18.5.',
    };
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(Icons.warning_amber, color: theme.colorScheme.error),
              Expanded(
                child: Text(
                  named
                      ? '${result.plan.name} may not be safe'
                      : 'This plan may not be safe',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          for (final w in PlanWarning.values)
            if (p.warnings.contains(w)) Text(text(w)),
          if (safer != null) ...[
            Text('A safer version', style: theme.textTheme.titleSmall),
            Text(
              'Eat about ${formatThousands(safer.calories)} kcal a day with the same exercise. '
              'You would be at about ${formatValue(safer.prediction.last.middle, Quantity.mass, units)} in $period.',
            ),
          ],
          const Text('Talk to a doctor before you follow a plan like this.'),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.result});
  final _Result result;

  @override
  Widget build(BuildContext context) {
    final units = AccountScope.of(context).units;
    final theme = Theme.of(context);
    final p = result.prediction;
    final first = p.days.first, last = p.last;
    String show(double v, Quantity q) => formatValue(v, q, units);
    String change(double kg) {
      final amount = formatValue(kg.abs(), Quantity.mass, units);
      return amount.startsWith('0 ')
          ? 'No change'
          : '$amount ${kg < 0 ? 'less' : 'more'}';
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('What changes', style: theme.textTheme.titleMedium),
          ValueLine(
            'Weight',
            '${show(first.middle, Quantity.mass)} to ${show(last.middle, Quantity.mass)}',
          ),
          ValueLine(
            'Body fat',
            '${first.fatPercent.round()}% to ${last.fatPercent.round()}%',
          ),
          ValueLine('Fat', change(p.fatChangeOn(last))),
          ValueLine('Muscle, water and other', change(p.leanChangeOn(last))),
          if (p.bellyOn(last) case final belly?)
            ValueLine(
              'Belly',
              '${show(p.start.bellyCm!, Quantity.length)} to about ${show(belly, Quantity.length)}',
            ),
          if (p.waistOn(last) case final waist?)
            ValueLine(
              'Waist',
              '${show(p.start.waistCm!, Quantity.length)} to about ${show(waist, Quantity.length)}',
            ),
          if (p.start.fatPercent == null)
            Text(
              'Your body fat today is an average for your age and size. Measure your neck and ${p.start.female ? 'waist and hips' : 'belly'} for a closer start.',
              style: theme.textTheme.bodySmall,
            ),
          if (p.start.bellyCm == null && p.start.waistCm == null)
            Text(
              'Add a belly or waist measurement to see how it would change.',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

/// When the plan gets to each target that can be predicted.
class _TargetDates extends StatelessWidget {
  const _TargetDates({required this.result, required this.today});
  final _Result result;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final p = result.prediction;
    final lines = <Widget>[];
    for (final MapEntry(key: series, value: target) in data.targets.entries) {
      final double? Function(PredictedDay)? value = switch (series.kind) {
        MeasurementKind.weight => (d) => d.middle,
        MeasurementKind.bodyFat => (d) => d.fatPercent,
        MeasurementKind.belly => p.bellyOn,
        MeasurementKind.waist => p.waistOn,
        _ => null,
      };
      if (value == null || value(p.days.first) == null) continue;
      final day = p.dayReaching(target.targetValue, value);
      lines.add(
        ValueLine(
          '${seriesName(series)} ${formatValue(target.targetValue, series.kind.quantity, data.units)}',
          switch (day) {
            null => 'Not in this period',
            0 => 'Reached',
            _ =>
              'About ${showDate(formatDate(today.add(Duration(days: day))))}',
          },
        ),
      );
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Your targets', style: Theme.of(context).textTheme.titleMedium),
          ...lines,
        ],
      ),
    );
  }
}

/// What cannot be put into numbers, in plain words, and the daily needs.
class _OtherResults extends StatelessWidget {
  const _OtherResults({required this.plan});
  final PlanOverview plan;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final workouts = plan.plan.workouts ?? const <WeeklyWorkout>[];
    double times(Set<TrainingKind> kinds) => workouts
        .where((w) => kinds.contains(w.kind))
        .fold(0.0, (n, w) => n + w.timesAWeek);
    final strength = times({TrainingKind.strength});
    final supple = times({
      TrainingKind.yoga,
      TrainingKind.taiChi,
      TrainingKind.pilates,
      TrainingKind.mobility,
    });
    final cardio = times({TrainingKind.cardio});
    final score = data.scoreOf(plan);
    final lines = [
      if (strength >= 2)
        'Strength: expect to lift clearly more than today. The gains are quickest in the first months.'
      else if (strength > 0)
        'Strength: one session a week mostly keeps what you have. Two or more build it.',
      if (supple > 0) 'Flexibility and balance: expect to move more easily after a few weeks of regular practice.',
      if (cardio > 0)
        'Stamina: the same pace should feel easier after a few weeks.',
      if (score != null && score.known > 0)
        'Nutrition: ${score.met.length} of ${score.known} daily needs met'
            '${score.low.isEmpty ? '' : ', lowest in ${score.low.take(3).map((n) => n.label).join(', ')}'}.',
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            'What else to expect',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final l in lines) Text(l),
          Text(
            'We cannot predict growth in one body part, such as arms or chest. Your measurements will show it.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Plans side by side, one column each.
class _Comparison extends StatelessWidget {
  const _Comparison({required this.results});
  final List<_Result> results;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final units = data.units;
    final theme = Theme.of(context);
    String needs(_Result r) {
      final score = data.scoreOf(r.plan);
      return score == null || score.known == 0
          ? 'Not known'
          : '${score.met.length} of ${score.known}';
    }

    final rows = <(String, String Function(_Result))>[
      (
        'Weight',
        (r) => formatValue(r.prediction.last.middle, Quantity.mass, units),
      ),
      (
        'Likely range',
        (r) =>
            '${formatNumber(toDisplay(r.prediction.last.low, Quantity.mass, units))} to '
            '${formatNumber(toDisplay(r.prediction.last.high, Quantity.mass, units))}',
      ),
      ('Body fat', (r) => '${r.prediction.last.fatPercent.round()}%'),
      if (results.first.prediction.start.bellyCm != null)
        (
          'Belly',
          (r) => formatValue(
            r.prediction.bellyOn(r.prediction.last)!,
            Quantity.length,
            units,
          ),
        ),
      if (results.first.prediction.start.waistCm != null)
        (
          'Waist',
          (r) => formatValue(
            r.prediction.waistOn(r.prediction.last)!,
            Quantity.length,
            units,
          ),
        ),
      (
        'Calories a day',
        (r) => switch (r.plan.plan.calories) {
          null => 'As now',
          final kcal => formatThousands(kcal),
        },
      ),
      (
        'Protein a day',
        (r) => switch (r.plan.plan.proteinG) {
          null => 'As now',
          final g => '${g.round()} g',
        },
      ),
      (
        'Workouts a week',
        (r) => r.plan.hasWorkouts ? '${r.plan.timesAWeek}' : 'As now',
      ),
      ('Daily needs met', needs),
      (
        'Safety',
        (r) => r.prediction.warnings.isEmpty ? 'No warnings' : 'See warning',
      ),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Side by side', style: theme.textTheme.titleMedium),
          Table(
            columnWidths: const {0: FlexColumnWidth(1.1)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(
              horizontalInside: BorderSide(
                color: theme.colorScheme.outlineVariant,
              ),
            ),
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final r in results)
                    _cell(Text(r.plan.name, style: theme.textTheme.titleSmall)),
                ],
              ),
              for (final (label, value) in rows)
                TableRow(
                  children: [
                    _cell(Text(label)),
                    for (final r in results) _cell(Text(value(r))),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _cell(Widget child) =>
      Padding(padding: const EdgeInsets.fromLTRB(0, 12, 8, 12), child: child);
}

/// The chart as a table.
class _NumbersOverTime extends StatelessWidget {
  const _NumbersOverTime({required this.results, required this.today});
  final List<_Result> results;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final units = AccountScope.of(context).units;
    final asked = results.first.prediction.asked;
    final marks = {for (var i = 0; i <= 6; i++) (asked * i / 6).round()};
    String show(double kg) => formatNumber(toDisplay(kg, Quantity.mass, units));
    final single = results.length == 1;
    return Panel(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        title: const Text('See the numbers over time'),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 24,
              columns: [
                const DataColumn(label: Text('Date')),
                for (final r in results)
                  DataColumn(
                    label: Text(
                      single
                          ? 'Weight, ${unitLabel(Quantity.mass, units)}'
                          : r.plan.name,
                    ),
                  ),
                if (single) const DataColumn(label: Text('Likely range')),
              ],
              rows: [
                for (final day in marks)
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          showDate(formatDate(today.add(Duration(days: day)))),
                        ),
                      ),
                      for (final r in results)
                        DataCell(
                          Text(
                            day < r.prediction.days.length
                                ? show(r.prediction.days[day].middle)
                                : 'Stopped',
                          ),
                        ),
                      if (single)
                        DataCell(
                          Text(
                            day < results.single.prediction.days.length
                                ? '${show(results.single.prediction.days[day].low)} to ${show(results.single.prediction.days[day].high)}'
                                : '',
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Assumptions extends StatelessWidget {
  const _Assumptions({required this.start, required this.plans});
  final Starting start;
  final List<PlanOverview> plans;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final n = start.workoutsBefore;
    final answered = data.profile!.currentWorkoutDays != null;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('What this is based on', style: theme.textTheme.titleMedium),
          Text(
            'Today you burn about ${formatThousands(start.body.maintenance)} kcal a day: '
            '${(activityLabels[start.dailyActivity] ?? activityLabels['sitting']!).toLowerCase()}, '
            'with ${n == 0 ? 'no workouts' : '$n ${n == 1 ? 'workout' : 'workouts'} a week'}'
            '${answered ? '' : ' (our guess, because you skipped that question)'}. '
            'Only what the plan adds to that changes the result, so a wrong answer here matters.',
          ),
          for (final o in plans) ...[
            if (o.plan.calories == null)
              Text(
                '${o.name} has no food, so we assume you eat as you do now.',
              ),
            if (!o.hasWorkouts)
              Text(
                '${o.name} has no workouts, so we assume you exercise as you do now.',
              ),
            if (o.food.missing(Nutrient.calories) > 0)
              Text('${o.name} has foods without known calories.'),
          ],
          if (start.correction != 0)
            const Text('Your own weigh-ins have been used to correct it.'),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => openForm(
              context,
              'Your training',
              (close) => TrainingForm(onSaved: close),
            ),
            child: const Text('Change my answers'),
          ),
          Text(
            'Weight and fat come from a published model of how the body uses energy (Hall and others, The Lancet, 2011). '
            'It levels off with time, as real weight does. Muscle gain, belly and waist are our own estimates.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Follow extends StatelessWidget {
  const _Follow({required this.result});
  final _Result result;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final following = data.ownPlan?.id == result.plan.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FilledButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            if (!following) await followPlan(context, result.plan.id);
            await savePrediction(
              data.store,
              result.prediction,
              customPlanId: result.plan.id,
              name: result.plan.name,
            );
            if (following && context.mounted) {
              showNotice(context, 'Your new prediction is saved');
            }
            navigator.pop();
          },
          child: Text(
            following
                ? 'Compare my weight with this'
                : 'Follow this plan from today',
          ),
        ),
        const Text(
          'We keep this prediction, show your real weight next to it, and correct it every 2 weeks from your weigh-ins.',
        ),
      ],
    );
  }
}
