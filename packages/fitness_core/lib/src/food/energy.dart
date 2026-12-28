import 'dart:math';

import '../training/exercise.dart';
import '../units.dart';

/// Resting calories a day (Mifflin and St Jeor, 1990).
double restingCalories({
  required bool female,
  required double weightKg,
  required double heightCm,
  required int age,
}) => 10 * weightKg + 6.25 * heightCm - 5 * age + (female ? -161 : 5);

/// Everyday activity outside workouts. My starting values, to be confirmed by
/// a dietitian.
const activityFactors = {
  'sitting': 1.4,
  'some_standing': 1.5,
  'mostly_standing': 1.6,
  'physical_job': 1.8,
};

/// How hard each kind of session is, as a multiple of resting. From the 2024
/// Adult Compendium of Physical Activities where it has a match: resistance
/// training 3.5, hatha yoga 2.3, Pilates 2.8, Tai Chi 3.3, stretching 2.3.
/// Cardio is brisk walking to easy cycling and is my estimate.
const sessionEffort = {
  TrainingKind.strength: 3.5,
  TrainingKind.cardio: 5.0,
  TrainingKind.yoga: 2.3,
  TrainingKind.taiChi: 3.3,
  TrainingKind.pilates: 2.8,
  TrainingKind.mobility: 2.3,
};

/// Calories a session burns on top of what resting would have.
double sessionCalories(TrainingKind kind, int minutes, double weightKg) =>
    (sessionEffort[kind]! - 1) * weightKg * minutes / 60;

/// Middle of the range in the product spec, in calories a day.
const _change = {
  'lose_fat': -400.0,
  'build_muscle': 325.0,
  'tone_up': -250.0,
  'get_stronger': 125.0,
  'flexibility': 0.0,
  'stay_fit': 0.0,
};

/// Grams for each pound of body weight, from the same table.
const _proteinPerLb = {
  'lose_fat': 0.8,
  'build_muscle': 0.8,
  'tone_up': 0.9,
  'get_stronger': 0.8,
  'flexibility': 0.6,
  'stay_fit': 0.6,
};

const lowestCaloriesWomen = 1200, lowestCaloriesMen = 1500;

/// What to eat in a day to follow the goal.
class DietTargets {
  const DietTargets({
    required this.maintenance,
    required this.restDay,
    required this.trainingDay,
    required this.average,
    required this.proteinG,
    required this.raisedToMinimum,
  });

  /// Calories that keep the weight steady, workouts included.
  final int maintenance;
  final int restDay;
  final int trainingDay;

  /// Over the whole week.
  final int average;
  final int proteinG;

  /// Whether the goal asked for less than is safe to plan.
  final bool raisedToMinimum;

  int on({required bool training}) => training ? trainingDay : restDay;
}

/// [workoutCalories] holds one value for each training day of the week.
DietTargets dietTargets({
  required bool female,
  required int age,
  required double heightCm,
  required double weightKg,
  required String? activity,
  required String? goal,
  List<double> workoutCalories = const [],
  bool pregnant = false,
}) {
  final resting = restingCalories(
    female: female,
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
  );
  final maintenance =
      resting * (activityFactors[activity] ?? activityFactors['sitting']!) +
      workoutCalories.fold(0.0, (a, b) => a + b) / 7;
  var change = _change[goal] ?? 0;
  if (pregnant) change = max(0, change);
  final lowest = female ? lowestCaloriesWomen : lowestCaloriesMen;
  final wanted = maintenance + change;
  final average = max(wanted, lowest.toDouble());

  // Rest days get 100 fewer than training days, with the same week in total.
  final days = min(workoutCalories.length, 7);
  final apart = days == 0 || days == 7 ? 0.0 : 100.0;
  int round(double v) => max((v / 10).round() * 10, lowest);

  // Protein past 30% of calories is hard to eat every day, and the need of
  // very heavy people is overstated by body weight.
  final protein = min(
    kgToLb(weightKg) * (_proteinPerLb[goal] ?? 0.6),
    average * 0.30 / 4,
  );
  return DietTargets(
    maintenance: round(maintenance),
    restDay: round(average - apart * days / 7),
    trainingDay: round(average + apart * (7 - days) / 7),
    average: round(average),
    proteinG: protein.round(),
    raisedToMinimum: wanted < lowest,
  );
}

/// Half the body weight in ounces, with 12 oz more on training days.
double waterTargetMl(double weightKg, {required bool training}) =>
    (kgToLb(weightKg) / 2 + (training ? 12 : 0)) * mlPerOz;

const mlPerOz = 29.5735295625;

/// Years old, from a birth month and year. The birth month itself counts as
/// not yet reached, the same way as [isAdult] does.
int ageOn(DateTime day, {required int birthYear, required int birthMonth}) =>
    ((day.year * 12 + day.month) - (birthYear * 12 + birthMonth) - 1) ~/ 12;
