import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/food.dart';
import 'account_data.dart';
import 'food_widgets.dart';
import 'labels.dart';
import 'widgets.dart';

void openNutrition(BuildContext context, String day, {bool planned = false}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NutritionPage(day: day, planned: planned),
      ),
    );

enum _Of { day, week, plan }

/// Every nutrient of a day, a week or a planned day against its target.
class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key, required this.day, this.planned = false});
  final String day;
  final bool planned;
  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  late _Of _of = widget.planned ? _Of.plan : _Of.day;
  Stream<List<FoodLog>>? _logs;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final planned = data.plannedOn(widget.day);
    _logs ??= data.store.watchFoodLogs(nextDay(widget.day, -6), widget.day);
    return Scaffold(
      appBar: AppBar(title: const Text('Vitamins and minerals')),
      body: StreamBuilder(
        stream: _logs,
        builder: (context, loaded) {
          final week = loaded.data ?? const <FoodLog>[];
          final (:total, :days) = switch (_of) {
            _Of.day => logsTotal(week.where((l) => l.eatenOn == widget.day)),
            _Of.week => logsTotal(week),
            _Of.plan => (total: planned, days: 1),
          };
          return PageBody(
            children: [
              SegmentedButton<_Of>(
                showSelectedIcon: false,
                segments: [
                  const ButtonSegment(value: _Of.day, label: Text('Eaten')),
                  const ButtonSegment(value: _Of.week, label: Text('7 days')),
                  if (planned.count > 0)
                    const ButtonSegment(
                      value: _Of.plan,
                      label: Text('Planned'),
                    ),
                ],
                selected: {_of},
                onSelectionChanged: (v) => setState(() => _of = v.first),
              ),
              Text(switch (_of) {
                _Of.day => showDate(widget.day),
                _Of.week =>
                  'Average of the $days ${days == 1 ? 'day' : 'days'} you logged in the 7 days up to ${showDate(widget.day)}. '
                      'Vitamins and minerals even out over a week, so this matters more than one day.',
                _Of.plan => 'The food planned for ${showDate(widget.day)}.',
              }),
              if (total.count == 0)
                const Text('Nothing is logged here yet.')
              else
                ..._groups(context, data, total, days),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _groups(
    BuildContext context,
    AccountData data,
    NutritionTotal total,
    int days,
  ) {
    final dayTargets = data.targetsOn(widget.day);
    final targets = dayTargets == null
        ? const <Nutrient, DailyTarget>{}
        : data.nutrientsFor(dayTargets);
    double amount(Nutrient n) => total.of(n) / days;
    // Tips need a fair picture: a full day of eating, or the plan.
    final enough =
        _of != _Of.day ||
        (dayTargets != null &&
            amount(Nutrient.calories) >= dayTargets.calories * 0.8);
    return [
      if (dayTargets == null)
        const Text('Add your weight to see your daily targets.'),
      NutrientPanels(
        total: total,
        days: days,
        targets: targets,
        showTips: enough,
      ),
    ];
  }
}

/// Every nutrient of [total], averaged over [days], by group.
class NutrientPanels extends StatelessWidget {
  const NutrientPanels({
    super.key,
    required this.total,
    required this.days,
    required this.targets,
    required this.showTips,
  });
  final NutritionTotal total;
  final int days;
  final Map<Nutrient, DailyTarget> targets;
  final bool showTips;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final group in NutrientGroup.values)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                Text(_groupNames[group]!, style: theme.textTheme.titleMedium),
                for (final n in Nutrient.values)
                  if (n.group == group)
                    NutrientRow(
                      nutrient: n,
                      amount: total.of(n) / days,
                      target: targets[n],
                      unknown: total.isUnknown(n),
                      missing: total.missing(n),
                      foods: total.count,
                      tips: showTips
                          ? foodsRichIn(
                              n,
                              dietType: data.profile?.dietType,
                              limits: data.foodLimits ?? const FoodLimits(),
                            )
                          : const [],
                    ),
              ],
            ),
          ),
        Text(
          'Targets: Dietary Reference Intakes from the National Academies, for your age and sex. '
          'Food data: US Department of Agriculture, FoodData Central. Food labels leave out many vitamins, '
          'so the real amount can be higher. This is not a test for a deficiency. Ask a doctor before taking supplements.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

const _groupNames = {
  NutrientGroup.energy: 'Energy and macros',
  NutrientGroup.vitamins: 'Vitamins',
  NutrientGroup.minerals: 'Minerals',
  NutrientGroup.other: 'Other',
};

class NutrientRow extends StatelessWidget {
  const NutrientRow({
    super.key,
    required this.nutrient,
    required this.amount,
    required this.target,
    required this.unknown,
    required this.missing,
    required this.foods,
    required this.tips,
  });
  final Nutrient nutrient;
  final double amount;
  final DailyTarget? target;
  final bool unknown;
  final int missing;
  final int foods;
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final n = nutrient, t = target;
    if (unknown) {
      return ValueLine(n.label, 'Not known', color: scheme.onSurfaceVariant);
    }
    final aim = t?.goal ?? t?.stayUnder;
    // Going over a daily calorie, carb or fat target is not a health limit.
    final level = intakeLevel(amount, t);
    final (icon, word) = switch (level) {
      null => (null, null),
      IntakeLevel.over => (
        Icons.warning_amber,
        t!.stayUnder != null ? 'Over the limit' : 'Over the safe upper limit',
      ),
      _ when t!.goal == null => (Icons.check, 'Within the limit'),
      IntakeLevel.met => (Icons.check, 'Reached'),
      IntakeLevel.close => (null, 'Getting there'),
      IntakeLevel.low => (Icons.arrow_downward, 'Low'),
    };
    final color = level == IntakeLevel.over
        ? scheme.error
        : scheme.onSurfaceVariant;
    final short = level == IntakeLevel.low || level == IntakeLevel.close;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ValueLine(
          n.label,
          aim == null
              ? '${formatNutrient(n, amount)} ${n.unit}'
              : '${formatNutrient(n, amount)} ${t!.goal == null ? 'of at most' : 'of'} ${formatNutrient(n, aim)} ${n.unit}',
        ),
        if (aim != null)
          Meter(share: amount / aim, over: level == IntakeLevel.over),
        if (word != null)
          Row(
            spacing: 4,
            children: [
              if (icon != null) Icon(icon, size: 16, color: color),
              Flexible(
                child: Text(
                  [
                    word,
                    if (missing > 0)
                      'not known for $missing of $foods ${foods == 1 ? 'food' : 'foods'}',
                  ].join(', '),
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
        if (short && tips.isNotEmpty)
          Text(
            'Good sources: ${tips.join(', ')}.',
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}
