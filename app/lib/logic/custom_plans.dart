import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import 'food.dart';
import 'insights.dart';

/// "Every day", "Mon, Wed and Fri".
String describeDays(Iterable<String> days) {
  final chosen = [
    for (final MapEntry(:key, value: name) in weekdays.entries)
      if (days.contains(key)) name.substring(0, 3),
  ];
  return switch (chosen.length) {
    7 => 'Every day',
    0 => 'No days',
    1 => chosen.single,
    _ =>
      '${chosen.sublist(0, chosen.length - 1).join(', ')} and ${chosen.last}',
  };
}

FoodItem itemOfPlanFood(CustomPlanFood f) => {
  'food_ref': f.foodRef,
  'name': f.name,
  'brand': f.brand,
  'amount': f.amount,
  'unit': f.unit,
  'grams': f.grams,
  'nutrients': f.nutrients,
};

/// What ticks off [food] on [day], see [FoodLog.planMealId].
String plannedFoodId(CustomPlanFood food, String day) =>
    derivedId(food.id, day);

PlannedItem? plannedItemOf(CustomExercise e) =>
    switch (exerciseLibrary[e.exerciseId]) {
      null => null,
      final exercise => PlannedItem(
        exercise,
        block: 'main',
        sets: e.sets,
        reps: e.reps,
        seconds: e.seconds,
        rest: e.restSeconds,
      ),
    };

/// The exercises of a workout with its warm-up and cool-down.
List<PlannedItem> itemsAround(
  bool warmUp,
  List<CustomExercise> exercises, {
  required int level,
  required HealthLimits limits,
}) {
  final main = [for (final e in exercises) ?plannedItemOf(e)];
  return warmUp ? aroundWorkout(main, level: level, limits: limits) : main;
}

/// The sessions that a person's own workouts give from [from] to [to], both
/// included, in the shape that the rest of the app trains from. Their ids
/// follow from the workout and the day, so every device makes the same ones.
({List<PlanSession> sessions, Map<String, List<PlanItem>> items}) sessionsOf(
  List<CustomWorkout> workouts,
  Map<String, List<CustomExercise>> exercises, {
  required DateTime from,
  required DateTime to,
  required int level,
  required HealthLimits limits,
}) {
  final sessions = <PlanSession>[];
  final items = <String, List<PlanItem>>{};
  final contents = {
    for (final w in workouts)
      w.id: itemsAround(
        w.warmUp == 1,
        exercises[w.id] ?? const [],
        level: level,
        limits: limits,
      ),
  };
  for (
    var day = DateTime.utc(from.year, from.month, from.day);
    !day.isAfter(to);
    day = day.add(const Duration(days: 1))
  ) {
    final date = formatDate(day);
    for (final w in workouts) {
      if (!w.days.contains(weekdayOf(day))) continue;
      final id = derivedId(w.id, date);
      sessions.add(
        PlanSession(
          id: id,
          editedAt: w.editedAt,
          rev: 0,
          planId: ownWeekId(w.customPlanId, weekStart(day)),
          day: date,
          kind: w.kind,
          title: w.title,
          minutes: w.minutes,
        ),
      );
      final seen = <String, int>{};
      items[id] = [
        for (final (position, i) in contents[w.id]!.indexed)
          PlanItem(
            // Named after the exercise, so that adding another one during a
            // workout does not lose the sets already done.
            id: derivedId(
              id,
              '${i.block}/${i.exercise.id}/${seen.update('${i.block}/${i.exercise.id}', (n) => n + 1, ifAbsent: () => 0)}',
            ),
            editedAt: w.editedAt,
            rev: 0,
            planSessionId: id,
            block: i.block,
            position: position,
            exerciseId: i.exercise.id,
            sets: i.sets,
            reps: i.reps,
            seconds: i.seconds,
            restSeconds: i.rest,
          ),
      ];
    }
  }
  return (sessions: sessions, items: items);
}

/// Stands for one week of a person's own plan.
String ownWeekId(String customPlanId, DateTime week) =>
    derivedId(customPlanId, 'week/${formatDate(week)}');

WeeklyWorkout weeklyOf(CustomWorkout w) => WeeklyWorkout(
  kind: TrainingKind.fromWire(w.kind) ?? TrainingKind.cardio,
  minutes: w.minutes,
  timesAWeek: w.days.length.toDouble(),
  effort: w.effort,
);

/// What the workout mostly is, which decides the calories it burns.
TrainingKind mainKind(List<PlannedItem> items) {
  final seconds = <TrainingKind, int>{};
  for (final i in items.where((i) => i.block == 'main')) {
    seconds.update(
      i.exercise.kind,
      (s) => s + i.workSeconds,
      ifAbsent: () => i.workSeconds,
    );
  }
  if (seconds.isEmpty) return TrainingKind.strength;
  return seconds.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

/// Changes some fields of a record.
Future<void> change(
  LocalStore store,
  SyncTable table,
  String id,
  Map<String, Object?> fields,
) async =>
    store.save(table, {...await store.fieldsOf(table, id), ...fields}, id: id);

/// Works out the length and kind of a workout again after its exercises or
/// its warm-up changed.
Future<void> refreshWorkout(
  LocalStore store,
  String id, {
  required int level,
  required HealthLimits limits,
}) async {
  final fields = await store.fieldsOf(customWorkoutsTable, id);
  if (fields.isEmpty || fields['effort'] != null) return;
  final exercises = (await store.watchCustomExercises().first)
      .where((e) => e.customWorkoutId == id)
      .toList();
  final items = itemsAround(
    fields['warm_up'] == 1,
    exercises,
    level: level,
    limits: limits,
  );
  await store.save(customWorkoutsTable, {
    ...fields,
    'kind': mainKind(items).wire,
    'minutes': minutesOf(items).clamp(1, 600),
  }, id: id);
}

/// How much of [e] to start with. The person can change it.
({int sets, int? reps, int? seconds, int rest}) usualDose(Exercise e) =>
    switch (e.kind) {
      TrainingKind.strength => (
        sets: 3,
        reps: e.timed ? null : (e.maxReps ?? 10).clamp(1, 10),
        seconds: e.seconds,
        rest: 90,
      ),
      // Library times are for one part of a session, which is too short here.
      TrainingKind.cardio => (sets: 1, reps: null, seconds: 1200, rest: 0),
      _ => (
        sets: 1,
        reps: e.timed ? null : (e.maxReps ?? 10).clamp(1, 10),
        seconds: e.seconds,
        rest: 0,
      ),
    };

int _nextPosition(Iterable<int> used) =>
    used.isEmpty ? 0 : used.reduce((a, b) => a > b ? a : b) + 1;

Future<String> createPlan(LocalStore store, String name) => store.save(
  customPlansTable,
  {'name': name, 'created_at': formatInstant(store.now())},
);

Future<String> addExercise(
  LocalStore store,
  String workoutId,
  Exercise e,
  List<CustomExercise> before,
) {
  final dose = usualDose(e);
  return store.save(customExercisesTable, {
    'custom_workout_id': workoutId,
    'position': _nextPosition(before.map((b) => b.position)),
    'exercise_id': e.id,
    'sets': dose.sets,
    'reps': dose.reps,
    'seconds': dose.seconds,
    'rest_seconds': dose.rest,
  });
}

Future<String> addWorkout(
  LocalStore store,
  String planId, {
  required String title,
  required Iterable<String> days,
  required List<CustomWorkout> before,
  TrainingKind kind = TrainingKind.strength,
  int minutes = 1,
  String? effort,
}) => store.save(customWorkoutsTable, {
  'custom_plan_id': planId,
  'position': _nextPosition(before.map((b) => b.position)),
  'title': title,
  'kind': kind.wire,
  'days': days.toList(),
  'minutes': minutes,
  'effort': effort,
  'warm_up': effort == null ? 1 : 0,
});

Future<String> addPlanFood(
  LocalStore store,
  String planId,
  FoodItem item, {
  required Iterable<String> days,
  required MealSlot slot,
  required List<CustomPlanFood> before,
}) => store.save(customPlanFoodsTable, {
  ...item,
  'custom_plan_id': planId,
  'days': days.toList(),
  'slot': slot.wire,
  'position': _nextPosition(before.map((b) => b.position)).clamp(0, 1000),
});

/// Copies one week of the suggested workouts into a plan, to change from
/// there. The same session on several days becomes one workout.
Future<void> copyWorkouts(
  LocalStore store,
  String planId,
  List<PlanSession> sessions,
  Map<String, List<PlanItem>> items, {
  required int level,
  required HealthLimits limits,
}) => store.db.transaction(() async {
  final byContent = <String, List<PlanSession>>{};
  for (final s in sessions) {
    final main = _mainOf(items[s.id]);
    final key = [
      s.title,
      for (final i in main) '${i.exerciseId}/${i.sets}/${i.reps}/${i.seconds}',
    ].join('|');
    (byContent[key] ??= []).add(s);
  }
  for (final (position, same) in byContent.values.indexed) {
    final s = same.first;
    final all = items[s.id] ?? const <PlanItem>[];
    // Yoga and Tai Chi open and close with their own poses, so those stay.
    final own = const {'yoga', 'tai_chi', 'mobility'}.contains(s.kind);
    final id = await store.save(customWorkoutsTable, {
      'custom_plan_id': planId,
      'position': position,
      'title': s.title,
      'kind': s.kind,
      'days': {for (final d in same) weekdayOf(DateTime.parse(d.day))}.toList(),
      'minutes': s.minutes,
      'effort': null,
      'warm_up': own ? 0 : 1,
    });
    for (final (n, i) in (own ? all : _mainOf(all)).indexed) {
      await store.save(customExercisesTable, {
        'custom_workout_id': id,
        'position': n,
        'exercise_id': i.exerciseId,
        'sets': i.sets,
        'reps': i.reps,
        'seconds': i.seconds,
        'rest_seconds': i.restSeconds,
      });
    }
    await refreshWorkout(store, id, level: level, limits: limits);
  }
});

List<PlanItem> _mainOf(List<PlanItem>? items) => [
  for (final i in items ?? const <PlanItem>[])
    if (i.block == 'main') i,
];

/// Copies planned meals into a plan. A meal on several days is one record.
Future<void> copyMeals(LocalStore store, String planId, List<PlanMeal> meals) =>
    store.db.transaction(() async {
      final same = <(String, String, double), Set<String>>{};
      for (final m in meals) {
        (same[(m.slot, m.recipeId, m.servings)] ??= {}).add(
          weekdayOf(DateTime.parse(m.day)),
        );
      }
      var position = 0;
      for (final MapEntry(key: (slot, recipeId, servings), value: days)
          in same.entries) {
        final food = recipeLibrary[recipeId]?.asFood;
        if (food == null) continue;
        await store.save(customPlanFoodsTable, {
          ...itemOf(food, food.portions.first, servings),
          'custom_plan_id': planId,
          'days': days.toList(),
          'slot': slot,
          'position': position++,
        });
      }
    });

Future<void> deleteCustomWorkout(LocalStore store, String id) =>
    store.db.transaction(() async {
      for (final e in await store.watchCustomExercises().first) {
        if (e.customWorkoutId == id) {
          await store.delete(customExercisesTable, e.id);
        }
      }
      await store.delete(customWorkoutsTable, id);
    });

/// Removes a plan with everything in it. What was logged stays.
Future<void> deletePlan(LocalStore store, String id) => store.db.transaction(
  () async {
    for (final w in await store.watchCustomWorkouts().first) {
      if (w.customPlanId == id) await deleteCustomWorkout(store, w.id);
    }
    for (final f in await store.watchCustomPlanFoods().first) {
      if (f.customPlanId == id) await store.delete(customPlanFoodsTable, f.id);
    }
    final choice = await store.watchPlanChoice().first;
    if (choice?.customPlanId == id) await choosePlan(store, null);
    await store.delete(customPlansTable, id);
  },
);

/// Follows a plan from today. Null is the suggested one.
Future<void> choosePlan(LocalStore store, String? customPlanId) =>
    store.save(planChoicesTable, {
      'custom_plan_id': customPlanId,
      'started_on': formatDate(store.now()),
      'chosen_at': formatInstant(store.now()),
    });

/// The food of one weekday.
List<CustomPlanFood> foodsOn(String weekday, List<CustomPlanFood> foods) => [
  for (final slot in MealSlot.values)
    for (final f in foods)
      if (f.slot == slot.wire && f.days.contains(weekday)) f,
];

/// Every day it is planned for counts once.
({NutritionTotal total, int days}) averageOfPlan(List<CustomPlanFood> foods) =>
    averageFood({
      for (final d in weekdays.keys)
        d: [
          for (final f in foods)
            if (f.days.contains(d)) f.nutrients,
        ],
    });

/// The share of calories from carbs, or null when a food does not say.
double? carbShareOf(NutritionTotal total) {
  final calories = total.of(Nutrient.calories);
  if (calories <= 0 || total.missing(Nutrient.carbs) > 0) return null;
  return total.of(Nutrient.carbs) * 4 / calories;
}

/// Keeps a prediction, one value a week and the last day.
Future<String> savePrediction(
  LocalStore store,
  Prediction p, {
  required String? customPlanId,
  required String name,
}) {
  final points = [
    for (final d in p.days)
      if (d.day % 7 == 0) d,
  ];
  return store.save(predictionsTable, {
    'custom_plan_id': customPlanId,
    'plan_name': name,
    'starts_on': formatDate(store.now()),
    'days': p.asked,
    'made_at': formatInstant(store.now()),
    'engine_version': predictionEngineVersion,
    'female': p.body.female ? 1 : 0,
    'age': p.body.age.round(),
    'height_cm': p.body.heightM * 100,
    'weight_kg': p.body.weightKg,
    'fat_percent': p.body.fatPercent,
    'activity': p.body.activity,
    'intake_change': p.change.intake,
    'activity_change': p.change.activity,
    'muscle_per_day': p.change.musclePerDay,
    'carb_share': p.change.carbShare,
    'correction': p.change.correction,
    'low': [for (final d in points) d.low],
    'middle': [for (final d in points) d.middle],
    'high': [for (final d in points) d.high],
  });
}

/// How a saved prediction compares with what the scale said since.
class Forecast {
  const Forecast({
    required this.weighIns,
    required this.updated,
    required this.correction,
    required this.doubt,
  });
  final List<({int day, double kg})> weighIns;

  /// The weight on each day, corrected by the weigh-ins. Null until there are
  /// two weeks of them.
  final List<DayState>? updated;
  final double correction;
  final double? doubt;
}

/// The correction changes every two weeks, from at least two weigh-ins.
Forecast forecastOf(
  SavedPrediction p,
  List<Measurement> newestFirst,
  DateTime today,
) {
  final start = parseDate(p.startsOn)!;
  int dayOf(String date) => parseDate(date)!.difference(start).inDays;
  final byDay = <int, double>{};
  for (final m in newestFirst) {
    if (m.kind != MeasurementKind.weight.wire) continue;
    final day = dayOf(m.measuredOn);
    if (day < 0 || day > p.days) continue;
    byDay.putIfAbsent(day, () => m.value);
  }
  final weighIns = [
    for (final day in byDay.keys.toList()..sort()) (day: day, kg: byDay[day]!),
  ];
  final passed = dayOf(formatDate(today)) ~/ 14 * 14;
  final counted = [
    for (final w in weighIns)
      if (w.day > 0 && w.day <= passed) w,
  ];
  if (counted.length < 2) {
    return Forecast(
      weighIns: weighIns,
      updated: null,
      correction: p.correction,
      doubt: null,
    );
  }
  final body = Body(
    female: p.female == 1,
    age: p.age.toDouble(),
    heightM: p.heightCm / 100,
    weightKg: p.weightKg,
    activity: p.activity,
    fatPercent: p.fatPercent,
  );
  final plan = PlanChange(
    intake: p.intakeChange,
    activity: p.activityChange,
    musclePerDay: p.musclePerDay,
    carbShare: p.carbShare,
    correction: p.correction,
  );
  final found = recalibrate(body, plan, counted);
  return Forecast(
    weighIns: weighIns,
    updated: simulate(body, plan.corrected(found.correction), p.days),
    correction: p.correction + found.correction,
    doubt: found.doubt,
  );
}

/// Whether the weight fell faster than 2 lb a week over the last three weeks.
bool losingTooFast(List<Measurement> newestFirst, DateTime today) {
  final weights = [
    for (final m in newestFirst)
      if (m.kind == MeasurementKind.weight.wire) m,
  ];
  if (weights.isEmpty) return false;
  final last = weights.first;
  int daysTo(String date) =>
      parseDate(last.measuredOn)!.difference(parseDate(date)!).inDays;
  final now = DateTime.utc(today.year, today.month, today.day);
  if (now.difference(parseDate(last.measuredOn)!).inDays > 7) return false;
  final before = weights
      .where((m) => daysTo(m.measuredOn) >= 21 && daysTo(m.measuredOn) <= 35)
      .firstOrNull;
  if (before == null) return false;
  final weeks = daysTo(before.measuredOn) / 7;
  return (before.value - last.value) / weeks > fastestLossKgPerWeek;
}

/// Tape readings of [kind], each with the closest weigh-in of that week.
List<({DateTime day, double girthCm, double weightKg})> girthReadings(
  List<Measurement> newestFirst,
  MeasurementKind kind,
) {
  final weights = [
    for (final m in newestFirst)
      if (m.kind == MeasurementKind.weight.wire)
        (day: parseDate(m.measuredOn)!, kg: m.value),
  ];
  final result = <({DateTime day, double girthCm, double weightKg})>[];
  for (final m in newestFirst.where((m) => m.kind == kind.wire)) {
    final day = parseDate(m.measuredOn)!;
    int away(DateTime d) => d.difference(day).inDays.abs();
    final near = weights.where((w) => away(w.day) <= 7).toList()
      ..sort((a, b) => away(a.day).compareTo(away(b.day)));
    if (near.isEmpty) continue;
    result.add((day: day, girthCm: m.value, weightKg: near.first.kg));
  }
  return result;
}
