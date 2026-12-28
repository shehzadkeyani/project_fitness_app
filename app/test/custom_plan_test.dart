import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/logic/custom_plans.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _food = <String, Object?>{
  'food_ref': null,
  'name': 'Oats',
  'brand': null,
  'amount': 1.0,
  'unit': 'cup',
  'grams': 80.0,
  'nutrients': {'calories': 300.0, 'protein': 10.0, 'carbs': 54.0},
};

void main() {
  late TestBackend backend;
  final monday = DateTime.utc(2027, 1, 4, 12);
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: () => monday,
    );
  });
  tearDownAll(() => backend.stop());

  Future<String> makePlan(Device d, {String name = 'Mine'}) async {
    final id = await createPlan(d.store, name);
    final workout = await addWorkout(
      d.store,
      id,
      title: 'Legs',
      days: ['mon', 'thu'],
      before: const [],
    );
    await addExercise(
      d.store,
      workout,
      exercisesOf(LibraryPart.strength).first,
      const [],
    );
    await refreshWorkout(
      d.store,
      workout,
      level: 1,
      limits: const HealthLimits(),
    );
    await addPlanFood(
      d.store,
      id,
      _food,
      days: weekdays.keys,
      slot: MealSlot.breakfast,
      before: const [],
    );
    await choosePlan(d.store, id);
    return id;
  }

  test('a plan built offline reaches the other device whole', () async {
    final user = newId();
    final phone = Device(backend, user, now: () => monday);
    final laptop = Device(backend, user, now: () => monday);
    final id = await makePlan(phone);
    await phone.engine.syncNow();
    await laptop.engine.syncNow();
    expect(await phone.waiting(), 0);
    expect(await laptop.contents(), await phone.contents());
    expect((await laptop.store.watchPlanChoice().first)!.customPlanId, id);

    await deletePlan(laptop.store, id);
    await laptop.engine.syncNow();
    await phone.engine.syncNow();
    expect(await phone.store.watchCustomPlans().first, isEmpty);
    expect(await phone.store.watchCustomWorkouts().first, isEmpty);
    expect(await phone.store.watchCustomExercises().first, isEmpty);
    expect(await phone.store.watchCustomPlanFoods().first, isEmpty);
    expect((await phone.store.watchPlanChoice().first)!.customPlanId, isNull);
    await phone.close();
    await laptop.close();
  });

  test('sessions repeat on their weekdays with the same ids', () async {
    final d = Device(backend, newId(), now: () => monday);
    await makePlan(d);
    final workouts = await d.store.watchCustomWorkouts().first;
    final exercises = {
      workouts.single.id: await d.store.watchCustomExercises().first,
    };
    ({List<PlanSession> sessions, Map<String, List<PlanItem>> items}) make(
      List<CustomExercise> list,
    ) => sessionsOf(
      workouts,
      {workouts.single.id: list},
      from: DateTime.utc(2027, 1, 4),
      to: DateTime.utc(2027, 1, 17),
      level: 1,
      limits: const HealthLimits(),
    );
    final first = make(exercises.values.single);
    expect(first.sessions.map((s) => s.day), [
      '2027-01-04',
      '2027-01-07',
      '2027-01-11',
      '2027-01-14',
    ]);
    final items = first.items[first.sessions.first.id]!;
    expect(items.first.block, isNot('main'), reason: 'a warm-up first');
    final main = items.singleWhere((i) => i.block == 'main');

    // An exercise put in front does not lose what was already done.
    await addExercise(
      d.store,
      workouts.single.id,
      exercisesOf(LibraryPart.strength)[1],
      const [],
    );
    final again = make(
      (await d.store.watchCustomExercises().first).reversed.toList(),
    );
    expect(
      again.items[again.sessions.first.id]!.map((i) => i.id),
      contains(main.id),
    );
    await d.close();
  });

  test('a day off in the food does not count as a day of fasting', () async {
    final d = Device(backend, newId(), now: () => monday);
    final id = await createPlan(d.store, 'Weekdays');
    for (final days in [
      ['mon', 'tue'],
      ['mon'],
    ]) {
      await addPlanFood(
        d.store,
        id,
        _food,
        days: days,
        slot: MealSlot.lunch,
        before: const [],
      );
    }
    final average = averageOfPlan(await d.store.watchCustomPlanFoods().first);
    expect(average.days, 2);
    expect(average.total.of(Nutrient.calories) / 2, 450);
    expect(carbShareOf(average.total), closeTo(0.72, 0.001));
    await d.close();
  });

  group('forecast', () {
    final start = Starting(
      female: false,
      age: 36,
      heightCm: 178,
      weightKg: 87,
      dailyActivity: 'sitting',
      level: 1,
      workoutsBefore: 0,
      minutesBefore: 45,
    );
    const plan = PlanToPredict(calories: 1900, proteinG: 130);

    Future<(Device, SavedPrediction)> saved() async {
      final d = Device(backend, newId(), now: () => monday);
      await savePrediction(
        d.store,
        predict(start, plan, 84),
        customPlanId: null,
        name: 'Suggested plan',
      );
      return (d, (await d.store.watchPredictions().first).single);
    }

    Future<List<Measurement>> weighs(Device d, Map<int, double> kg) async {
      for (final MapEntry(key: day, :value) in kg.entries) {
        final at = monday.add(Duration(days: day));
        await d.store.save(measurementsTable, {
          'kind': 'weight',
          'value': value,
          'measured_on': formatDate(at),
          'measured_at': formatInstant(at),
        });
      }
      return d.store.watchMeasurements().first;
    }

    test('waits two weeks, then follows the scale', () async {
      final (d, p) = await saved();
      final planned = predict(start, plan, 84);
      // Losing half of what was expected.
      double real(int day) => 87 - (87 - planned.days[day].middle) / 2;
      final list = await weighs(d, {
        for (final day in [0, 4, 8, 11, 14, 18]) day: real(day),
      });
      expect(
        forecastOf(p, list, monday.add(const Duration(days: 13))).updated,
        isNull,
      );
      final f = forecastOf(p, list, monday.add(const Duration(days: 18)));
      expect(f.correction, lessThan(0), reason: 'burns less than expected');
      expect(f.updated!.last.weight, greaterThan(planned.last.middle + 0.5));
      expect(f.updated!.last.weight, lessThan(87));
      // Nothing new is counted until the next two weeks are over.
      final later = forecastOf(p, list, monday.add(const Duration(days: 27)));
      expect(later.correction, f.correction);
      await d.close();
    });

    test('warns only when the loss stays fast for three weeks', () async {
      final (d, _) = await saved();
      final today = monday.add(const Duration(days: 21));
      expect(losingTooFast(await weighs(d, {0: 87, 14: 84}), today), isFalse);
      expect(losingTooFast(await weighs(d, {21: 83.5}), today), isTrue);
      expect(losingTooFast(await weighs(d, {21: 85.5}), today), isFalse);
      await d.close();
    });
  });

  test('days read naturally', () {
    expect(describeDays(weekdays.keys), 'Every day');
    expect(describeDays(['fri', 'mon', 'wed']), 'Mon, Wed and Fri');
    expect(describeDays(['sun']), 'Sun');
  });
}
