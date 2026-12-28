import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';
import '../logic/custom_plans.dart';
import '../logic/food.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'food_widgets.dart';

/// A plan that can be predicted, with what it adds up to. A null id is the
/// suggested plan.
class PlanOverview {
  const PlanOverview({
    required this.id,
    required this.name,
    required this.plan,
    required this.food,
    required this.foodDays,
  });
  final String? id;
  final String name;
  final PlanToPredict plan;

  /// The food of [foodDays] days, to average.
  final NutritionTotal food;
  final int foodDays;

  bool get hasFood => foodDays > 0;
  bool get hasWorkouts => plan.workouts != null;
  int get timesAWeek =>
      (plan.workouts ?? const []).fold(0.0, (n, w) => n + w.timesAWeek).round();
}

/// Why nothing can be predicted yet.
enum Blocker { weight, healthCheck, pregnant }

extension Planning on AccountData {
  Blocker? get blocker {
    if (latestOf(measurements, MeasurementKind.weight) == null) {
      return Blocker.weight;
    }
    if (limits?.pregnant ?? false) return Blocker.pregnant;
    if (limits == null && profile!.sex == 'female') return Blocker.healthCheck;
    return null;
  }

  /// The plan followed now, among [predictions].
  SavedPrediction? get runningPrediction {
    final own = ownPlan?.id;
    return predictions
        .where(
          (p) =>
              p.customPlanId == own &&
              (planChoice == null ||
                  p.startsOn.compareTo(planChoice!.startedOn) >= 0),
        )
        .firstOrNull;
  }

  /// Null until there is a weight.
  Starting? get starting {
    final weight = latestOf(measurements, MeasurementKind.weight)?.value;
    if (weight == null) return null;
    final p = profile!;
    final level = switch (p.level) {
      'advanced' => 3,
      'intermediate' => 2,
      _ => 1,
    };
    Starting make({
      double belly = usualGirthPerKg,
      double waist = usualGirthPerKg,
    }) {
      final running = runningPrediction;
      final checked = running == null
          ? null
          : forecastOf(running, measurements, store.now());
      return Starting(
        female: p.sex == 'female',
        age: ageOn(
          store.now(),
          birthYear: p.birthYear,
          birthMonth: p.birthMonth,
        ),
        heightCm: p.heightCm,
        weightKg: weight,
        dailyActivity: p.dailyActivity,
        level: level,
        workoutsBefore: workoutsBefore(
          answered: p.currentWorkoutDays,
          level: level,
          planDays: p.planDays,
        ),
        minutesBefore: p.sessionMinutes ?? 45,
        fatPercent: bodyFat(p, measurements)?.percent,
        bellyCm: latestOf(measurements, MeasurementKind.belly)?.value,
        waistCm: latestOf(measurements, MeasurementKind.waist)?.value,
        bellyPerKg: belly,
        waistPerKg: waist,
        correction: checked?.updated == null ? 0 : checked!.correction,
        doubt: checked?.doubt,
      );
    }

    final body = make().body;
    double ratio(MeasurementKind kind) =>
        girthPerKg(body, girthReadings(measurements, kind));
    return make(
      belly: ratio(MeasurementKind.belly),
      waist: ratio(MeasurementKind.waist),
    );
  }

  PlanOverview overviewOf(CustomPlan p) {
    final mine = workoutsOf(p.id);
    final (:total, :days) = averageOfPlan(foodsOf(p.id));
    return PlanOverview(
      id: p.id,
      name: p.name,
      food: total,
      foodDays: days,
      plan: PlanToPredict(
        workouts: mine.isEmpty ? null : [for (final w in mine) weeklyOf(w)],
        calories: days == 0 ? null : total.of(Nutrient.calories) / days,
        proteinG: days == 0 ? null : total.of(Nutrient.protein) / days,
        carbShare: days == 0 ? null : carbShareOf(total),
      ),
    );
  }

  /// The suggested week with the most sessions, because a first week can start
  /// in the middle.
  List<PlanSession> get suggestedWeek {
    final byPlan = <String, List<PlanSession>>{};
    final monday = formatDate(weekStart(store.now()));
    for (final s in suggestedSessions) {
      if (s.day.compareTo(monday) >= 0) (byPlan[s.planId] ??= []).add(s);
    }
    if (byPlan.isEmpty) return const [];
    return byPlan.values.reduce((a, b) => b.length > a.length ? b : a);
  }

  /// The same for meals: the week with the most planned days.
  List<PlanMeal> get suggestedMealWeek {
    final byPlan = <String, List<PlanMeal>>{};
    final monday = formatDate(weekStart(store.now()));
    for (final m in suggestedMeals) {
      if (m.day.compareTo(monday) >= 0) (byPlan[m.mealPlanId] ??= []).add(m);
    }
    if (byPlan.isEmpty) return const [];
    return byPlan.values.reduce((a, b) => b.length > a.length ? b : a);
  }

  /// Null before there is a suggested plan.
  PlanOverview? get suggestedOverview {
    final week = suggestedWeek, meals = suggestedMealWeek;
    if (week.isEmpty && meals.isEmpty) return null;
    // A week that began in the middle stands for a full one.
    final wanted = training?.days ?? week.length;
    final scale = week.isEmpty || week.length >= wanted
        ? 1.0
        : wanted / week.length;
    final byDay = <String, List<Amounts>>{};
    for (final m in meals) {
      if (recipeOf(m) case final r?) {
        (byDay[m.day] ??= []).add(scaled(r.perServing, m.servings));
      }
    }
    final (:total, :days) = averageFood(byDay);
    final plan = mealPlans.lastOrNull;
    return PlanOverview(
      id: null,
      name: 'Suggested plan',
      food: total,
      foodDays: days,
      plan: PlanToPredict(
        workouts: week.isEmpty
            ? null
            : [
                for (final s in week)
                  WeeklyWorkout(
                    kind: TrainingKind.fromWire(s.kind)!,
                    minutes: s.minutes,
                    timesAWeek: scale,
                  ),
              ],
        calories:
            plan?.averageCalories.toDouble() ??
            (days == 0 ? null : total.of(Nutrient.calories) / days),
        proteinG: plan?.proteinG.toDouble(),
        carbShare: days == 0 ? null : carbShareOf(total),
      ),
    );
  }

  /// The suggested plan first, then the person's own.
  List<PlanOverview> get overviews => [
    ?suggestedOverview,
    for (final p in customPlans) overviewOf(p),
  ];

  /// What an average day of [o] is compared with.
  Map<Nutrient, DailyTarget> needsFor(PlanOverview o) {
    final day = goalTargets;
    if (day == null) return const {};
    return nutrientsFor((
      calories: o.hasFood
          ? (o.food.of(Nutrient.calories) / o.foodDays).round()
          : day.average,
      protein: day.proteinG,
      training: false,
    ));
  }

  NutrientScore? scoreOf(PlanOverview o) =>
      o.hasFood ? scoreNutrients(o.food, o.foodDays, needsFor(o)) : null;
}
