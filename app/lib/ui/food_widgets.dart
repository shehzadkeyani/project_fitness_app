import 'dart:async';
import 'dart:math';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/custom_plans.dart';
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

  /// What the goal asks for in the week of [day], worked out here. Null until
  /// there is a weight.
  DietTargets? goalTargetsFor(String day) {
    final weight = latestOf(measurements, MeasurementKind.weight)?.value;
    if (weight == null) return null;
    final monday = formatDate(weekStart(DateTime.parse(day)));
    final sunday = nextDay(monday, 6);
    final own = ownPlan == null
        ? const <String, String?>{}
        : {for (final w in workoutsOf(ownPlan!.id)) w.title: w.effort};
    return dietTargets(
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
            WeeklyWorkout(
                  kind: TrainingKind.fromWire(s.kind)!,
                  minutes: s.minutes,
                  timesAWeek: 1,
                  effort: ownWorkoutsOn(s.day) ? own[s.title] : null,
                ).perKg *
                weight,
      ],
    );
  }

  DietTargets? get goalTargets => goalTargetsFor(formatDate(store.now()));

  /// What the person's own plan says to eat on [day].
  List<CustomPlanFood> ownFoodsOn(String day) => ownFoodOn(day)
      ? foodsOn(weekdayOf(DateTime.parse(day)), foodsOf(ownPlan!.id))
      : const [];

  /// Everything planned for [day], ticked or not.
  NutritionTotal plannedOn(String day) => NutritionTotal([
    for (final m in this.planMeals)
      if (m.day == day)
        if (recipeOf(m) case final r?) scaled(r.perServing, m.servings),
    for (final f in ownFoodsOn(day)) f.nutrients,
  ]);

  /// From the person's own plan or the week's meal plan, or worked out here
  /// when there is neither. Null until there is a weight.
  DayTargets? targetsOn(String day) {
    final training = sessions.any((s) => s.day == day);
    final own = ownFoodsOn(day);
    if (own.isNotEmpty) {
      return (
        calories: max(
          1,
          NutritionTotal(own.map((f) => f.nutrients))
              .of(Nutrient.calories)
              .round(),
        ),
        protein:
            goalTargetsFor(day)?.proteinG ?? mealPlanFor(day)?.proteinG ?? 1,
        training: training,
      );
    }
    if (mealPlanFor(day) case final plan?) {
      return (
        calories: training ? plan.trainingCalories : plan.restCalories,
        protein: plan.proteinG,
        training: training,
      );
    }
    final targets = goalTargetsFor(day);
    if (targets == null) return null;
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

/// A food of the person's own plan, with a box to tick when it is eaten.
class PlannedFoodTile extends StatelessWidget {
  const PlannedFoodTile({super.key, required this.food, required this.day});
  final CustomPlanFood food;
  final String day;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final id = plannedFoodId(food, day);
    final log = data.foodLogs.where((l) => l.planMealId == id).firstOrNull;
    final ahead = day.compareTo(formatDate(data.store.now())) > 0;
    final item = itemOfPlanFood(food);
    return CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      value: log != null,
      onChanged: ahead && log == null
          ? null
          : (_) => unawaited(
              log == null
                  ? logFood(
                      data.store,
                      item,
                      day: day,
                      slot: MealSlot.fromWire(food.slot)!,
                      planMealId: id,
                    )
                  : data.store.delete(foodLogsTable, log.id),
            ),
      title: Text(food.name),
      subtitle: Text(
        [
          MealSlot.fromWire(food.slot)!.label,
          describeItem(item),
          '${formatThousands(caloriesOf(item))} kcal',
        ].join(', '),
      ),
    );
  }
}
