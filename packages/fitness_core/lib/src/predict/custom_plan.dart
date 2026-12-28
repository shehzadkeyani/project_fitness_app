import '../food/daily_targets.dart';
import '../food/energy.dart';
import '../food/nutrients.dart';
import '../training/exercise.dart';

/// How many plans a person can keep.
const maxCustomPlans = 3;

/// Monday first, by the names that records use.
const weekdays = {
  'mon': 'Monday',
  'tue': 'Tuesday',
  'wed': 'Wednesday',
  'thu': 'Thursday',
  'fri': 'Friday',
  'sat': 'Saturday',
  'sun': 'Sunday',
};

String weekdayOf(DateTime day) => weekdays.keys.elementAt(day.weekday - 1);

/// How hard an activity feels that is not in the library, as a multiple of
/// resting. In the 2024 Adult Compendium light is under 3, moderate 3 to 5.9
/// and vigorous 6 or more. The values inside those ranges are my choice.
const effortLevels = {'light': 2.5, 'moderate': 4.5, 'hard': 7.5};
const effortLabels = {
  'light': 'Light, you can sing',
  'moderate': 'Moderate, you can talk',
  'hard': 'Hard, only a few words',
};

/// One workout of a plan, on every day it is done.
class WeeklyWorkout {
  const WeeklyWorkout({
    required this.kind,
    required this.minutes,
    required this.timesAWeek,
    this.effort,
  });
  final TrainingKind kind;
  final int minutes;
  final double timesAWeek;

  /// From [effortLevels], for an activity the person added.
  final String? effort;

  double get _met => effortLevels[effort] ?? sessionEffort[kind]!;

  /// Calories on top of resting, for each kg of body weight, in one session.
  double get perKg => (_met - 1) * minutes / 60;
}

/// Extra calories burned a day, for each kg of body weight.
double exercisePerKg(Iterable<WeeklyWorkout> week) =>
    week.fold(0.0, (sum, w) => sum + w.perKg * w.timesAWeek) / 7;

/// The food of an average day. [byDay] holds what is planned for each weekday.
/// Days with nothing planned are taken to be like the others, because an
/// unfinished plan is not a fast.
({NutritionTotal total, int days}) averageFood(
  Map<String, List<Amounts>> byDay,
) {
  final filled = byDay.values.where((d) => d.isNotEmpty).toList();
  return (total: NutritionTotal(filled.expand((d) => d)), days: filled.length);
}

/// Vitamins, minerals and the like that a plan reaches, out of those known.
class NutrientScore {
  const NutrientScore({
    required this.met,
    required this.low,
    required this.over,
    required this.unknown,
  });
  final List<Nutrient> met;

  /// Under the target, the furthest from it first.
  final List<Nutrient> low;

  /// Over a limit.
  final List<Nutrient> over;
  final List<Nutrient> unknown;

  int get known => met.length + low.length;
}

/// Compares an average day with what a person needs.
NutrientScore scoreNutrients(
  NutritionTotal total,
  int days,
  Map<Nutrient, DailyTarget> targets,
) {
  final met = <Nutrient>[], over = <Nutrient>[], unknown = <Nutrient>[];
  final low = <(Nutrient, double)>[];
  for (final n in Nutrient.values) {
    final target = targets[n];
    if (target == null || days == 0) continue;
    // Calories, carbs and fat follow from the plan and are not a need.
    final need =
        target.goal != null &&
        !const {Nutrient.calories, Nutrient.carbs, Nutrient.fat}.contains(n);
    if (total.isUnknown(n)) {
      if (need) unknown.add(n);
      continue;
    }
    final amount = total.of(n) / days;
    if (target.isOver(amount)) over.add(n);
    if (!need) continue;
    if (amount / target.goal! >= 0.995) {
      met.add(n);
    } else {
      low.add((n, amount / target.goal!));
    }
  }
  low.sort((a, b) => a.$2.compareTo(b.$2));
  return NutrientScore(
    met: met,
    low: [for (final (n, _) in low) n],
    over: over,
    unknown: unknown,
  );
}
