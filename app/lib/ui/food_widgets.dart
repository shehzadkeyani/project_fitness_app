import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/food.dart';
import '../logic/insights.dart';
import 'account_data.dart';

/// What to eat on one day.
typedef DayTargets = ({int calories, int protein, bool training});

extension FoodTargets on AccountData {
  MealPlan? mealPlanFor(String day) {
    final monday = formatDate(weekStart(DateTime.parse(day)));
    return mealPlans.where((p) => p.weekStart == monday).firstOrNull;
  }

  int get _age => ageOn(
    store.now(),
    birthYear: profile!.birthYear,
    birthMonth: profile!.birthMonth,
  );
  bool get _pregnant => limits?.pregnant ?? false;

  /// From the week's meal plan, or worked out here when there is none. Null
  /// until there is a weight.
  DayTargets? targetsOn(String day) {
    final training = sessions.any((s) => s.day == day);
    if (mealPlanFor(day) case final plan?) {
      return (
        calories: training ? plan.trainingCalories : plan.restCalories,
        protein: plan.proteinG,
        training: training,
      );
    }
    final weight = latestOf(measurements, MeasurementKind.weight)?.value;
    if (weight == null) return null;
    final monday = formatDate(weekStart(DateTime.parse(day)));
    final sunday = nextDay(monday, 6);
    final targets = dietTargets(
      female: profile!.sex == 'female',
      age: _age,
      heightCm: profile!.heightCm,
      weightKg: weight,
      activity: profile!.dailyActivity,
      goal: goal?.type,
      pregnant: _pregnant,
      workoutCalories: [
        for (final s in sessions)
          if (s.day.compareTo(monday) >= 0 && s.day.compareTo(sunday) <= 0)
            sessionCalories(TrainingKind.fromWire(s.kind)!, s.minutes, weight),
      ],
    );
    return (
      calories: targets.on(training: training),
      protein: targets.proteinG,
      training: training,
    );
  }

  Map<Nutrient, DailyTarget> nutrientsFor(DayTargets targets) => dailyTargets(
    female: profile!.sex == 'female',
    age: _age,
    calories: targets.calories.toDouble(),
    proteinG: targets.protein.toDouble(),
    pregnant: _pregnant,
  );

  double? waterTargetOn(String day) {
    final weight = latestOf(measurements, MeasurementKind.weight)?.value;
    return weight == null
        ? null
        : waterTargetMl(weight, training: sessions.any((s) => s.day == day));
  }
}

/// How full something is. The number beside it always says the same.
class Meter extends StatelessWidget {
  const Meter({super.key, required this.share, this.over = false});
  final double share;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: share.clamp(0, 1),
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        color: over ? scheme.error : scheme.primary,
        backgroundColor: scheme.primaryContainer,
        // No dot at the end, it reads as a value of its own.
        stopIndicatorColor: Colors.transparent,
        trackGap: 0,
      ),
    );
  }
}

/// A name with its value at the far side. With large text the value moves to
/// the next line instead of off the screen.
class ValueLine extends StatelessWidget {
  const ValueLine(this.label, this.value, {super.key, this.color});
  final String label;
  final String value;

  /// Of the value.
  final Color? color;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 12,
    children: [
      Text(label),
      Text(value, style: TextStyle(color: color)),
    ],
  );
}

class AmountRow extends StatelessWidget {
  const AmountRow({
    super.key,
    required this.label,
    required this.text,
    required this.share,
    this.over = false,
  });
  final String label;
  final String text;
  final double share;
  final bool over;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      ValueLine(label, text),
      Meter(share: share, over: over),
    ],
  );
}

/// Calories and protein of a day against its targets.
class DaySummary extends StatelessWidget {
  const DaySummary({super.key, required this.total, required this.targets});
  final NutritionTotal total;
  final DayTargets? targets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calories = total.of(Nutrient.calories);
    final protein = total.of(Nutrient.protein);
    final t = targets;
    if (t == null) {
      return Text(
        '${formatThousands(calories)} kcal, ${protein.round()} g protein',
        style: theme.textTheme.titleLarge,
      );
    }
    final left = t.calories - calories.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatThousands(left.abs())} kcal',
              style: theme.textTheme.headlineMedium,
            ),
            Text(
              left >= 0 ? 'left for the day' : 'more than planned',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        AmountRow(
          label: 'Calories',
          text:
              '${formatThousands(calories)} of ${formatThousands(t.calories)}',
          share: calories / t.calories,
        ),
        AmountRow(
          label: 'Protein',
          text: '${protein.round()} of ${t.protein} g',
          share: protein / t.protein,
        ),
      ],
    );
  }
}

/// A planned meal with a box to tick when it is eaten.
class MealTile extends StatelessWidget {
  const MealTile({super.key, required this.meal, required this.onTap});
  final PlanMeal meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final log = logOfMeal(meal, data.foodLogs);
    final ahead = meal.day.compareTo(formatDate(data.store.now())) > 0;
    final recipe = recipeOf(meal);
    return ListTile(
      leading: Checkbox(
        semanticLabel: '${mealName(meal)}, eaten',
        value: log != null,
        onChanged: recipe == null || (ahead && log == null)
            ? null
            : (_) => unawaited(
                log == null
                    ? eatMeal(data.store, meal)
                    : data.store.delete(foodLogsTable, log.id),
              ),
      ),
      title: Text(mealName(meal)),
      subtitle: Text(
        [
          MealSlot.fromWire(meal.slot)!.label,
          '${formatThousands(mealCalories(meal))} kcal',
          if (recipe != null) '${recipe.minutes} min',
        ].join(', '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
