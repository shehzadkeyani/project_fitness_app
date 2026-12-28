import 'package:fitness_core/fitness_core.dart';

import 'api_error.dart';
import 'plan_service.dart';
import 'sync_store.dart';

class MealPlanRequest {
  const MealPlanRequest({
    required this.week,
    required this.today,
    required this.limits,
    required this.pregnant,
    required this.rebuild,
  });

  factory MealPlanRequest.fromJson(Map<String, Object?> json) {
    final week = parseDate(json['week_start']),
        today = parseDate(json['today']);
    final limits = FoodLimits.fromJson(json['limits']);
    final pregnant = json['pregnant'];
    if (week == null || today == null || limits == null || pregnant is! bool) {
      throw const ApiError(
        400,
        'invalid_request',
        'week_start, today, limits and pregnant are needed',
      );
    }
    return MealPlanRequest(
      week: week,
      today: today,
      limits: limits,
      pregnant: pregnant,
      rebuild: json['rebuild'] == true,
    );
  }

  final DateTime week;

  /// The date where the person is, which the server cannot know.
  final DateTime today;

  /// Allergies and pregnancy are used to build this plan and then forgotten.
  final FoodLimits limits;
  final bool pregnant;
  final bool rebuild;
}

/// Builds the suggested meals of a week, to go with its workouts.
class MealPlanService {
  const MealPlanService(this._store);
  final SyncStore _store;

  /// Makes the plan for a week, or finds the one already made. With `rebuild`
  /// the days still to come are planned again, and eaten meals stay.
  Future<Map<String, Object?>> weekly(
    String userId,
    MealPlanRequest request,
  ) => _store.asWriter(userId, (records) async {
    final week = request.week, today = request.today;
    checkPlanDates(week: week, today: today, now: records.now);
    final planId = mealPlanId(userId, formatDate(week));
    final existing = await records.read(
      mealPlansTable,
      where: 'id = @value::uuid',
      value: planId,
    );
    if (existing.isNotEmpty && !request.rebuild) {
      return {'plan_id': planId, 'created': false};
    }
    await checkPlanAccess(records);

    final profile = (await records.read(profilesTable)).firstOrNull?.data;
    final weights = await records.read(
      measurementsTable,
      where: "kind = 'weight'",
    );
    if (profile == null || weights.isEmpty) {
      throw const ApiError(
        409,
        'setup_needed',
        'A profile and a weight are needed first',
      );
    }
    weights.sort(
      (a, b) => (b.data['measured_at']! as String).compareTo(
        a.data['measured_at']! as String,
      ),
    );
    final weight = weights.first.data['value']! as double;
    final goal = await currentGoal(records);
    final female = profile['sex'] == 'female';
    final age = ageOn(
      today,
      birthYear: profile['birth_year']! as int,
      birthMonth: profile['birth_month']! as int,
    );

    final last = week.add(const Duration(days: 6));
    final workouts = <DateTime, double>{};
    final own = await _ownWorkouts(records);
    for (var i = 0; own != null && i < 7; i++) {
      final day = week.add(Duration(days: i));
      final perKg = own[weekdayOf(day)] ?? 0;
      if (perKg > 0) workouts[day] = perKg * weight;
    }
    for (final s in await records.read(
      planSessionsTable,
      where: 'day >= @value::date',
      value: formatDate(week),
    )) {
      final day = parseDate(s.data['day'])!;
      if (own != null || day.isAfter(last)) continue;
      workouts[day] =
          (workouts[day] ?? 0) +
          sessionCalories(
            TrainingKind.fromWire(s.data['kind'])!,
            s.data['minutes']! as int,
            weight,
          );
    }
    final targets = dietTargets(
      female: female,
      age: age,
      heightCm: profile['height_cm']! as double,
      weightKg: weight,
      activity: profile['daily_activity'] as String?,
      goal: goal,
      workoutCalories: workouts.values.toList(),
      pregnant: request.pregnant,
    );

    final eaten = {
      for (final l in await records.read(
        foodLogsTable,
        where: 'plan_meal_id is not null and eaten_on >= @value::date',
        value: formatDate(week.subtract(const Duration(days: 1))),
      ))
        l.data['plan_meal_id'],
    };
    final planned = await records.read(planMealsTable);
    final mine = planned.where((m) => m.data['meal_plan_id'] == planId);
    // Someone who already ate a planned meal today keeps today as it is.
    final startedToday = mine.any(
      (m) => m.data['day'] == formatDate(today) && eaten.contains(m.id),
    );
    final from = startedToday ? today.add(const Duration(days: 1)) : today;
    for (final m in mine) {
      if (parseDate(m.data['day'])!.isBefore(from) || eaten.contains(m.id)) {
        continue;
      }
      await records.remove(planMealsTable, m.id);
    }

    final meals = planMeals(
      days: [
        for (var i = 0; i < 7; i++)
          if (!week.add(Duration(days: i)).isBefore(from))
            week.add(Duration(days: i)),
      ],
      recipes: suitableRecipes(
        openRecipes,
        dietType: profile['diet_type'] as String?,
        limits: request.limits,
      ),
      targets: targets,
      nutrients: dailyTargets(
        female: female,
        age: age,
        calories: targets.average.toDouble(),
        proteinG: targets.proteinG.toDouble(),
        pregnant: request.pregnant,
      ),
      trainingDays: workouts.keys.toSet(),
      mealsPerDay: profile['meals_per_day'] as int? ?? defaultMealsPerDay,
      seed: _seed('$userId/${formatDate(week)}'),
      disliked: {for (final m in planned) ?m.data['swapped_from'] as String?},
    );
    // The targets are saved even when no recipe fits, so the day's calories
    // still show.
    await records.save(mealPlansTable, id: planId, {
      'week_start': formatDate(week),
      'settings': mealSettingsOf(profile, goal),
      'rules_version': mealRulesVersion,
      'maintenance': targets.maintenance,
      'rest_calories': targets.restDay,
      'training_calories': targets.trainingDay,
      'average_calories': targets.average,
      'protein_g': targets.proteinG,
      'raised': targets.raisedToMinimum ? 1 : 0,
    });
    for (final m in meals) {
      await records.save(planMealsTable, {
        'meal_plan_id': planId,
        'day': formatDate(m.day),
        'slot': m.slot.wire,
        'position': m.position,
        'recipe_id': m.recipe.id,
        'servings': m.servings,
        'swapped_from': null,
      });
    }
    return {'plan_id': planId, 'created': true, 'meals': meals.length};
  });

  /// What each weekday burns for each kg when the person follows a plan of
  /// their own that has workouts. Null when they follow the suggested one.
  Future<Map<String, double>?> _ownWorkouts(RecordWriter records) async {
    final choices = await records.read(planChoicesTable);
    if (choices.isEmpty) return null;
    choices.sort(
      (a, b) => (b.data['chosen_at']! as String).compareTo(
        a.data['chosen_at']! as String,
      ),
    );
    final planId = choices.first.data['custom_plan_id'] as String?;
    if (planId == null) return null;
    if ((await records.read(
      customPlansTable,
      where: 'id = @value::uuid',
      value: planId,
    )).isEmpty) {
      return null;
    }
    final own = await records.read(
      customWorkoutsTable,
      where: 'custom_plan_id = @value::uuid',
      value: planId,
    );
    if (own.isEmpty) return null;
    final perDay = <String, double>{};
    for (final w in own) {
      final perKg = WeeklyWorkout(
        kind: TrainingKind.fromWire(w.data['kind'])!,
        minutes: w.data['minutes']! as int,
        effort: w.data['effort'] as String?,
        timesAWeek: 1,
      ).perKg;
      for (final day in w.data['days']! as List<String>) {
        perDay[day] = (perDay[day] ?? 0) + perKg;
      }
    }
    return perDay;
  }

  /// The same number for the same text on every machine.
  static int _seed(String text) =>
      text.codeUnits.fold(17, (h, c) => (h * 31 + c) & 0x3FFFFFFF);
}
