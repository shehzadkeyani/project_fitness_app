import 'dart:convert';
import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:test/test.dart';

const _man = Starting(
  female: false,
  age: 35,
  heightCm: 178,
  weightKg: 87,
  dailyActivity: 'sitting',
  level: 1,
  workoutsBefore: 0,
  minutesBefore: 45,
  bellyCm: 98,
);
const _gym = WeeklyWorkout(
  kind: TrainingKind.strength,
  minutes: 45,
  timesAWeek: 3,
);

void main() {
  final cases = jsonDecode(
    File('test/prediction/cases.json').readAsStringSync(),
  ) as Map<String, Object?>;
  Body bodyOf(Map<String, Object?> c) => Body(
    female: c['sex'] == 'f',
    age: (c['age']! as num).toDouble(),
    heightM: (c['height']! as num).toDouble(),
    weightKg: (c['weight']! as num).toDouble(),
    activity: (c['pal']! as num).toDouble(),
    fatPercent: (c['fat'] as num?)?.toDouble(),
  );
  PlanChange changeOf(Map<String, Object?> plan) {
    double of(String key, [double or = 0]) =>
        (plan[key] as num?)?.toDouble() ?? or;
    return PlanChange(
      intake: of('d_intake'),
      activity: of('d_activity'),
      musclePerDay: of('muscle0'),
      carbShare: of('carb1', 0.5),
      correction: of('ee_offset'),
    );
  }

  test('matches the reference model within 0.01 kg for five years', () {
    final list = (cases['cases']! as List).cast<Map<String, Object?>>();
    expect(list, hasLength(25));
    for (final c in list) {
      final plan = c['plan']! as Map<String, Object?>;
      final run = simulate(bodyOf(c), changeOf(plan), 1826);
      for (final MapEntry(key: day, value: pair)
          in (c['days']! as Map<String, Object?>).entries) {
        final [weight, fat] = (pair! as List).cast<num>();
        final got = run[int.parse(day)];
        expect(got.weight, closeTo(weight, 0.01), reason: '$plan day $day');
        expect(got.fat, closeTo(fat, 0.01), reason: '$plan day $day');
      }
    }
  });

  test('the correction from weigh-ins matches the reference', () {
    final known = cases['recalibrate']! as Map<String, Object?>;
    final list = (cases['cases']! as List).cast<Map<String, Object?>>();
    final c = list[6]; // the second person with the second plan
    final body = bodyOf(c);
    final change = changeOf(c['plan']! as Map<String, Object?>);
    final logs = [
      for (final l in (known['logs']! as List).cast<List<Object?>>())
        (day: l[0]! as int, kg: (l[1]! as num).toDouble()),
    ];
    final two = recalibrate(body, change, logs.take(2).toList());
    final eight = recalibrate(body, change, logs);
    expect(two.correction, closeTo(known['two_weeks']! as num, 0.5));
    expect(eight.correction, closeTo(known['eight_weeks']! as num, 0.5));
    // More weigh-ins leave less doubt.
    expect(two.doubt, lessThan(usualDoubt(body)));
    expect(eight.doubt, lessThan(two.doubt));
  });

  group('a plan', () {
    test('that changes nothing keeps the weight', () {
      final p = predict(_man, const PlanToPredict(), 1826);
      expect(p.last.middle, closeTo(87, 0.05));
      expect(p.warnings, isEmpty);
      expect(p.lowConfidence, isTrue);
      expect(predict(_man, const PlanToPredict(), 365).lowConfidence, isFalse);
    });

    test('with new workouts counts only what is new', () {
      // Too little protein for muscle, so only the calories count.
      const plan = PlanToPredict(workouts: [_gym], proteinG: 60);
      final fresh = predict(_man, plan, 365);
      final already = predict(
        const Starting(
          female: false,
          age: 35,
          heightCm: 178,
          weightKg: 87,
          dailyActivity: 'sitting',
          level: 1,
          workoutsBefore: 3,
          minutesBefore: 45,
        ),
        plan,
        365,
      );
      expect(already.change.activity, 0);
      expect(already.last.middle, closeTo(87, 0.05));
      expect(fresh.last.middle, inInclusiveRange(84, 86));
    });

    test('loses fat, levels off, and gets less certain with time', () {
      final p = predict(
        _man,
        PlanToPredict(calories: _man.body.maintenance - 400, proteinG: 150),
        1826,
      );
      double lost(int from, int to) => p.days[from].middle - p.days[to].middle;
      expect(lost(0, 365), inInclusiveRange(6, 14));
      expect(lost(1461, 1826), lessThan(lost(0, 365) / 5));
      double width(int d) => p.days[d].high - p.days[d].low;
      expect(width(28), lessThan(width(182)));
      expect(width(182), lessThan(width(730)));
      expect(p.warnings, isEmpty);
      final belly = p.bellyOn(p.last)!;
      expect(belly, closeTo(98 + p.fatChangeOn(p.last), 1e-9));
      expect(p.dayReaching(82, (d) => d.middle), inInclusiveRange(60, 365));
      expect(p.dayReaching(95, (d) => d.middle), isNull);
    });

    test('builds muscle only with strength training and enough protein', () {
      double muscle(PlanToPredict plan) => changeOf0(_man, plan).musclePerDay;
      final eat = _man.body.maintenance + 400;
      final full = muscle(
        PlanToPredict(workouts: const [_gym], calories: eat, proteinG: 150),
      );
      expect(full * 30.4, closeTo(kgPerLb, 1e-9));
      expect(muscle(PlanToPredict(calories: eat, proteinG: 150)), 0);
      expect(
        muscle(
          PlanToPredict(workouts: const [_gym], calories: eat, proteinG: 60),
        ),
        0,
      );
      expect(
        muscle(
          const PlanToPredict(workouts: [_gym], calories: 1800, proteinG: 150),
        ),
        closeTo(full / 2, 1e-9),
      );
    });

    test('that is unsafe is still predicted, with a safer one', () {
      const plan = PlanToPredict(calories: 1000, proteinG: 80);
      final p = predict(_man, plan, 182);
      expect(p.last.middle, lessThan(80));
      expect(
        p.warnings,
        containsAll([PlanWarning.fewCalories, PlanWarning.fastLoss]),
      );
      final safer = saferPlan(_man, plan, 182)!;
      expect(safer.calories, greaterThanOrEqualTo(1500));
      expect(safer.prediction.warnings, isEmpty);
      expect(safer.prediction.last.middle, greaterThan(p.last.middle));
    });

    test('stops before a body fat that nobody should aim for', () {
      const lean = Starting(
        female: true,
        age: 28,
        heightCm: 165,
        weightKg: 55,
        dailyActivity: 'some_standing',
        level: 2,
        workoutsBefore: 0,
        minutesBefore: 45,
        fatPercent: 19,
      );
      final p = predict(lean, const PlanToPredict(calories: 1200), 365);
      expect(p.stopped, isTrue);
      expect(p.last.fatPercent, greaterThanOrEqualTo(12));
      expect(
        p.warnings,
        containsAll([PlanWarning.veryLean, PlanWarning.underweight]),
      );
      for (final d in p.days) {
        expect(d.low <= d.middle && d.middle <= d.high, isTrue);
      }
    });
  });

  test('the belly ratio moves to the person’s own with enough readings', () {
    final body = _man.body;
    ({DateTime day, double girthCm, double weightKg}) at(
      int day,
      double girth,
      double kg,
    ) => (
      day: DateTime.utc(2027).add(Duration(days: day)),
      girthCm: girth,
      weightKg: kg,
    );
    expect(girthPerKg(body, [at(0, 98, 87), at(40, 90, 83)]), 1);
    expect(
      girthPerKg(body, [at(0, 98, 87), at(10, 96, 86), at(20, 94, 85)]),
      1,
    );
    final own = girthPerKg(body, [
      at(0, 98, 87),
      at(30, 94, 84),
      at(60, 88, 80),
    ]);
    expect(own, inInclusiveRange(1.2, 2.0));
  });

  group('custom plans', () {
    test('days without food do not count as fasting', () {
      const day = {'calories': 2000.0, 'protein': 100.0};
      final food = averageFood({
        'mon': [day],
        'tue': [day, day],
        'wed': [],
      });
      expect(food.days, 2);
      expect(food.total.of(Nutrient.calories) / food.days, 3000);
    });

    test('nutrients that nobody knows are not called low', () {
      final targets = dailyTargets(
        female: true,
        age: 30,
        calories: 2000,
        proteinG: 100,
      );
      final score = scoreNutrients(
        NutritionTotal([
          {
            'calories': 2000,
            'protein': 110,
            'vitamin_c': 20,
            'iron': 9,
            'sodium': 4000,
          },
        ]),
        1,
        targets,
      );
      expect(score.met, [Nutrient.protein]);
      expect(score.low, [Nutrient.vitaminC, Nutrient.iron]);
      expect(score.over, [Nutrient.sodium]);
      expect(score.unknown, contains(Nutrient.calcium));
    });

    test('a workout gets a warm-up and cool-down, yoga does not', () {
      PlannedItem item(String id) => PlannedItem(
        exerciseLibrary[id]!,
        block: 'main',
        sets: 3,
        reps: exerciseLibrary[id]!.timed ? null : 10,
        seconds: exerciseLibrary[id]!.seconds,
      );
      final squat = item(exercisesIn(Slot.squat).first.id);
      final blocks = aroundWorkout([squat], level: 1).map((i) => i.block);
      expect(blocks.toSet(), {'warm_up', 'main', 'cool_down'});
      final pose = item(exercisesIn(Slot.standing).first.id);
      expect(aroundWorkout([pose], level: 1), [pose]);
    });

    test('records are checked', () {
      Map<String, Object?> clean(SyncTable table, Map<String, Object?> data) =>
          table.normalize(
            id: newId(),
            userId: newId(),
            data: data,
            now: DateTime.utc(2027),
          );
      final workout = {
        'custom_plan_id': newId(),
        'position': 0,
        'title': 'Swim',
        'kind': 'cardio',
        'days': ['wed', 'mon'],
        'minutes': 30,
        'effort': 'moderate',
        'warm_up': 0,
      };
      expect(clean(customWorkoutsTable, workout)['days'], ['mon', 'wed']);
      expect(
        () => clean(customWorkoutsTable, {...workout, 'days': <String>[]}),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        () => clean(customExercisesTable, {
          'custom_workout_id': newId(),
          'position': 0,
          'exercise_id': 'back-squat',
          'sets': 3,
          'rest_seconds': 60,
        }),
        throwsA(isA<InvalidRecord>()),
      );
    });
  });
}

PlanChange changeOf0(Starting start, PlanToPredict plan) =>
    changeOf(start, plan);
