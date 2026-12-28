import 'dart:math';

import '../body.dart';
import '../food/energy.dart';
import '../training/exercise.dart';
import '../units.dart';
import 'custom_plan.dart';
import 'model.dart';

const shortestPrediction = 14, longestPrediction = 1826;

/// After this many days a prediction is labelled as low confidence.
const lowConfidenceAfter = 365;

/// Where the plan starts from.
class Starting {
  const Starting({
    required this.female,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.dailyActivity,
    required this.level,
    required this.workoutsBefore,
    required this.minutesBefore,
    this.fatPercent,
    this.bellyCm,
    this.waistCm,
    this.bellyPerKg = usualGirthPerKg,
    this.waistPerKg = usualGirthPerKg,
    this.correction = 0,
    this.doubt,
  });
  final bool female;
  final int age;
  final double heightCm;
  final double weightKg;

  /// From [activityFactors].
  final String? dailyActivity;

  /// 1 beginner, 2 intermediate, 3 advanced.
  final int level;

  /// Workouts a week before the plan, and how long each took.
  final int workoutsBefore;
  final int minutesBefore;
  final double? fatPercent;
  final double? bellyCm;
  final double? waistCm;

  /// Centimeters for each kg of fat. See [girthPerKg].
  final double bellyPerKg;
  final double waistPerKg;

  /// From [recalibrate], when an earlier prediction could be checked.
  final double correction;
  final double? doubt;

  /// What earlier workouts burned, taken as strength training.
  double get exerciseBefore => exercisePerKg([
    WeeklyWorkout(
      kind: TrainingKind.strength,
      minutes: minutesBefore,
      timesAWeek: workoutsBefore.toDouble(),
    ),
  ]);

  Body get body {
    Body at(double activity) => Body(
      female: female,
      age: age.toDouble(),
      heightM: heightCm / 100,
      weightKg: weightKg,
      activity: activity,
      fatPercent: fatPercent,
    );
    final daily = activityFactors[dailyActivity] ?? activityFactors['sitting']!;
    return at(daily + exerciseBefore * weightKg / at(daily).resting);
  }

  int get lowestCalories => female ? lowestCaloriesWomen : lowestCaloriesMen;
}

/// When the question about workouts now was skipped: beginners do none, and
/// everyone else already trains as often as they want to.
int workoutsBefore({int? answered, required int level, int? planDays}) =>
    answered ?? (level == 1 ? 0 : planDays ?? 0);

/// What a person would do and eat.
class PlanToPredict {
  const PlanToPredict({
    this.workouts,
    this.calories,
    this.proteinG,
    this.carbShare,
  });

  /// Null keeps the exercise of before.
  final List<WeeklyWorkout>? workouts;

  /// A day. Null keeps the weight steady, exercise aside.
  final double? calories;
  final double? proteinG;
  final double? carbShare;

  PlanToPredict eating(double kcal) => PlanToPredict(
    workouts: workouts,
    calories: kcal,
    // The same meals, larger.
    proteinG: proteinG == null || calories == null || calories == 0
        ? proteinG
        : proteinG! * kcal / calories!,
    carbShare: carbShare,
  );
}

/// Protein below this, in grams for each kg, does not support new muscle.
/// My guess, like the other muscle numbers, for an expert to confirm.
const _enoughProtein = 1.2;

PlanChange changeOf(Starting start, PlanToPredict plan) {
  final body = start.body;
  final intake = plan.calories == null
      ? 0.0
      : plan.calories! - body.maintenance;
  final workouts = plan.workouts;
  final activity = workouts == null
      ? 0.0
      : exercisePerKg(workouts) - start.exerciseBefore;
  // Without workouts in the plan, nothing new builds muscle.
  final strengthDays = (workouts ?? const []).fold(
    0.0,
    (sum, w) => w.kind == TrainingKind.strength && w.effort == null
        ? sum + w.timesAWeek
        : sum,
  );
  final fed =
      plan.proteinG == null ||
      plan.proteinG! >= _enoughProtein * start.weightKg;
  final deficit = activity * start.weightKg - intake;
  // 1 lb a month for a man who begins, half of that for a woman, less with
  // experience, with one session a week, or while eating less.
  final muscle = !fed
      ? 0.0
      : kgPerLb /
            30.4 *
            (start.female ? 0.5 : 1) *
            const {1: 1.0, 2: 0.5, 3: 0.25}[start.level]! *
            min(strengthDays / 2, 1) *
            // Down to half at 300 kcal a day short, without a sudden step.
            (1 - 0.5 * (deficit / 300).clamp(0, 1));
  return PlanChange(
    intake: intake,
    activity: activity,
    musclePerDay: muscle,
    carbShare: (plan.carbShare ?? 0.5).clamp(0.02, 0.9),
    correction: start.correction,
  );
}

enum PlanWarning { fewCalories, fastLoss, veryLean, underweight }

class PredictedDay {
  const PredictedDay({
    required this.day,
    required this.low,
    required this.middle,
    required this.high,
    required this.fatKg,
  });
  final int day;

  /// Weight in kg. The real one is likely between [low] and [high].
  final double low;
  final double middle;
  final double high;
  final double fatKg;

  double get fatPercent => 100 * fatKg / middle;
}

class Prediction {
  const Prediction({
    required this.start,
    required this.body,
    required this.change,
    required this.asked,
    required this.days,
    required this.warnings,
  });
  final Starting start;
  final Body body;
  final PlanChange change;

  /// How many days were asked for. Fewer are in [days] when it was stopped.
  final int asked;
  final List<PredictedDay> days;
  final Set<PlanWarning> warnings;

  PredictedDay get last => days.last;
  bool get stopped => last.day < asked;
  bool get lowConfidence => asked > lowConfidenceAfter;

  double fatChangeOn(PredictedDay day) => day.fatKg - days.first.fatKg;
  double leanChangeOn(PredictedDay day) =>
      day.middle - days.first.middle - fatChangeOn(day);

  double? bellyOn(PredictedDay day) => start.bellyCm == null
      ? null
      : start.bellyCm! + start.bellyPerKg * fatChangeOn(day);
  double? waistOn(PredictedDay day) => start.waistCm == null
      ? null
      : start.waistCm! + start.waistPerKg * fatChangeOn(day);

  /// The first day that [value] gets to [target], or null if it does not.
  int? dayReaching(double target, double? Function(PredictedDay day) value) {
    final from = value(days.first);
    if (from == null) return null;
    if (from == target) return 0;
    for (final d in days) {
      final v = value(d)!;
      if (target > from ? v >= target : v <= target) return d.day;
    }
    return null;
  }
}

/// Faster than this is flagged: 2 lb a week.
const _fastestLoss = 2 * kgPerLb;

/// Predicts [days] days of following [plan]. Unsafe plans are predicted too,
/// with warnings.
Prediction predict(Starting start, PlanToPredict plan, int days) {
  final body = start.body, change = changeOf(start, plan);
  // The first two weeks lose water, so pace is read from the four after them.
  const paceFrom = 14, paceTo = 42;
  final length = max(days, paceTo);
  final startPercent = 100 * body.fatKg / body.weightKg;
  // Someone who is already very lean can still keep their weight.
  final leanest = min(start.female ? 12.0 : 5.0, startPercent - 0.5);
  bool tooLean(DayState d) => 100 * d.fat / d.weight < leanest;
  List<DayState> run(double offset) =>
      simulate(body, change.corrected(offset), length, stopWhen: tooLean);

  // How far energy needs and following the plan can be off.
  final gap = change.intake - change.activity * start.weightKg;
  final u = sqrt(pow(start.doubt ?? usualDoubt(body), 2) + pow(0.25 * gap, 2));
  final middle = run(0), low = run(u), high = run(-u);

  DayState at(List<DayState> list, int day) => list[min(day, list.length - 1)];
  final result = [
    for (var d = 0; d <= days && d < middle.length; d++)
      PredictedDay(
        day: d,
        low: min(at(low, d).weight, middle[d].weight),
        middle: middle[d].weight,
        high: max(at(high, d).weight, middle[d].weight),
        fatKg: middle[d].fat,
      ),
  ];
  final paceEnd = min(paceTo, middle.length - 1);
  final pace = paceEnd <= paceFrom
      ? 0.0
      : (middle[paceFrom].weight - middle[paceEnd].weight) /
            (paceEnd - paceFrom) *
            7;
  double bmiOf(double kg) => bmi(weightKg: kg, heightCm: start.heightCm);
  return Prediction(
    start: start,
    body: body,
    change: change,
    asked: days,
    days: result,
    warnings: {
      if (plan.calories != null && plan.calories! < start.lowestCalories)
        PlanWarning.fewCalories,
      if (pace > _fastestLoss) PlanWarning.fastLoss,
      if (result.last.day < days) PlanWarning.veryLean,
      // Only when the plan makes it so, or makes it worse.
      if (bmiOf(result.last.middle) < 18.5 &&
          result.last.middle < start.weightKg - 0.5)
        PlanWarning.underweight,
    },
  );
}

/// The same plan with just enough more to eat to have no warnings, or null
/// when food alone does not solve it.
({double calories, Prediction prediction})? saferPlan(
  Starting start,
  PlanToPredict plan,
  int days,
) {
  final from = plan.calories ?? start.body.maintenance;
  final first = max((from / 50).ceil() * 50.0, start.lowestCalories.toDouble());
  bool safe(double kcal) =>
      predict(start, plan.eating(kcal), days).warnings.isEmpty;
  var low = 0, high = 80; // steps of 50 kcal
  if (!safe(first + high * 50)) return null;
  while (low < high) {
    final middle = (low + high) ~/ 2;
    if (safe(first + middle * 50)) {
      high = middle;
    } else {
      low = middle + 1;
    }
  }
  final kcal = first + low * 50;
  return (calories: kcal, prediction: predict(start, plan.eating(kcal), days));
}

/// Centimeters off the belly or waist for each kg of fat. My guess.
const usualGirthPerKg = 1.0;

/// The person's own ratio, blended with the usual one. It needs 3 tape
/// readings over 4 weeks. [readings] pairs each with the weight at that time.
double girthPerKg(
  Body body,
  List<({DateTime day, double girthCm, double weightKg})> readings,
) {
  if (readings.length < 3) return usualGirthPerKg;
  final sorted = [...readings]..sort((a, b) => a.day.compareTo(b.day));
  final first = sorted.first;
  if (sorted.last.day.difference(first.day).inDays < 28) return usualGirthPerKg;
  // The share of a small weight change that is fat, from the same model.
  final fatShare = body.fatKg / (body.fatKg + 10.4);
  // As much evidence as a change of 2 kg of fat.
  const weightOfUsual = 4.0;
  var xy = weightOfUsual * usualGirthPerKg, xx = weightOfUsual;
  for (final r in sorted.skip(1)) {
    final fat = (r.weightKg - first.weightKg) * fatShare;
    xy += fat * (r.girthCm - first.girthCm);
    xx += fat * fat;
  }
  return (xy / xx).clamp(0.3, 2.0);
}
