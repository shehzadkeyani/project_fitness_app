import 'dart:math';

import 'package:fitness_core/fitness_core.dart';
import 'package:test/test.dart';

final _monday = DateTime.utc(2026, 12, 28);

TrainingSettings settings({
  String goal = 'build_muscle',
  List<String> styles = const ['gym'],
  int days = 4,
  int minutes = 60,
  int level = 2,
  List<String> gear = const ['full_gym'],
  GymProgram? program,
}) => TrainingSettings(
  goal: goal,
  styles: styles,
  days: days,
  minutes: minutes,
  level: level,
  gear: gear,
  program: program,
);

List<PlannedItem> main_(PlannedSession s) =>
    s.items.where((i) => i.block == 'main').toList();

String describe(List<PlannedSession> week) => [
  for (final s in week) ...[
    '${s.day} ${s.title} ${s.minutes}',
    for (final i in s.items)
      '${i.block} ${i.exercise.id} ${i.sets} ${i.reps} ${i.seconds} ${i.rest}',
  ],
].join('\n');

void main() {
  group('library', () {
    test('ids are unique and safe, and every entry is complete', () {
      expect(exerciseLibrary.length, greaterThan(140));
      for (final e in exerciseLibrary.values) {
        expect(e.id, matches(RegExp(r'^[a-z0-9-]{3,60}$')));
        expect(e.cues, hasLength(3), reason: e.id);
        expect(e.level, inInclusiveRange(1, 3), reason: e.id);
        expect(bodyAreas, containsAll(e.strains), reason: e.id);
        expect(equipmentChoices, containsAll(e.gear), reason: e.id);
      }
      // A repeated id would silently replace an exercise.
      final all = [for (final s in Slot.values) ...exercisesIn(s)];
      expect(all.length, exerciseLibrary.length);
    });
  });

  group('a week', () {
    test('fits every kind of person', () {
      final random = Random(7);
      T one<T>(List<T> from) => from[random.nextInt(from.length)];
      List<T> some<T>(List<T> from) => [
        for (final x in from)
          if (random.nextInt(3) == 0) x,
      ];
      for (var i = 0; i < 4000; i++) {
        final styles = some(trainingStyles);
        final s = settings(
          goal: one([
            'lose_fat',
            'build_muscle',
            'tone_up',
            'get_stronger',
            'flexibility',
            'stay_fit',
          ]),
          styles: styles.isEmpty ? ['other'] : styles,
          days: 1 + random.nextInt(7),
          minutes: one([15, 20, 30, 45, 60, 90]),
          level: 1 + random.nextInt(3),
          gear: some(equipmentChoices),
          program: one([null, ...GymProgram.values]),
        );
        final limits = HealthLimits(
          areas: random.nextBool() ? {} : some(bodyAreas).toSet(),
          takeItEasy: random.nextInt(4) == 0,
          pregnant: random.nextInt(4) == 0,
        );
        final suits = Suitability(level: s.level, gear: s.gear, limits: limits);
        final week = planWeek(week: _monday, settings: s, limits: limits);
        final why = '${s.fingerprint} ${limits.toJson()}\n${describe(week)}';
        expect(week, hasLength(s.days), reason: why);
        expect(week.map((x) => x.day).toSet(), hasLength(s.days), reason: why);
        for (final session in week) {
          expect(main_(session), isNotEmpty, reason: why);
          expect(session.items.first.block, 'warm_up', reason: why);
          expect(session.items.last.block, 'cool_down', reason: why);
          expect(
            session.minutes,
            inInclusiveRange(4, s.minutes + 6),
            reason: why,
          );
          for (final item in session.items) {
            expect(suits.allows(item.exercise), isTrue, reason: why);
            expect((item.reps == null) != (item.seconds == null), isTrue);
            expect(item.exercise.timed, item.seconds != null, reason: why);
          }
        }
      }
    });

    test('follows the goal table and spreads strength days', () {
      Map<TrainingKind, int> count(String goal, int days, List<String> styles) {
        final kinds = <TrainingKind, int>{};
        for (final s in planWeek(
          week: _monday,
          settings: settings(goal: goal, days: days, styles: styles),
        )) {
          kinds.update(s.kind, (n) => n + 1, ifAbsent: () => 1);
        }
        return kinds;
      }

      expect(count('lose_fat', 5, ['gym', 'yoga']), {
        TrainingKind.strength: 2,
        TrainingKind.cardio: 2,
        TrainingKind.yoga: 1,
      });
      expect(count('build_muscle', 5, ['gym']), {
        TrainingKind.strength: 4,
        TrainingKind.cardio: 1,
      });
      // The spec's example: gym 3 days plus yoga.
      expect(count('build_muscle', 4, ['gym', 'yoga']), {
        TrainingKind.strength: 3,
        TrainingKind.yoga: 1,
      });
      expect(count('stay_fit', 5, ['tai_chi']), {TrainingKind.taiChi: 5});
      expect(count('lose_fat', 4, ['yoga', 'tai_chi']).keys, {
        TrainingKind.yoga,
        TrainingKind.taiChi,
      });

      final week = planWeek(
        week: _monday,
        settings: settings(goal: 'tone_up', days: 5, styles: ['gym', 'yoga']),
      );
      final strength = [
        for (final s in week)
          if (s.kind == TrainingKind.strength) s.day,
      ];
      expect(strength, hasLength(3));
      for (var i = 1; i < strength.length; i++) {
        expect(strength[i].difference(strength[i - 1]).inDays, greaterThan(1));
      }
    });

    test(
      'upper and lower body days do not train the same muscles in a row',
      () {
        final week = planWeek(week: _monday, settings: settings(days: 6));
        for (var i = 1; i < week.length; i++) {
          if (week[i].day.difference(week[i - 1].day).inDays > 1) continue;
          Set<Muscle> worked(PlannedSession s) =>
              s.kind != TrainingKind.strength
              ? {}
              : {
                  for (final item in main_(s))
                    if (item.exercise.slot != Slot.core)
                      item.exercise.muscles.first,
                };
          expect(worked(week[i]).intersection(worked(week[i - 1])), isEmpty);
        }
      },
    );

    test('warm-up and cool-down match what is trained', () {
      final week = planWeek(week: _monday, settings: settings());
      for (final s in week.where((s) => s.kind == TrainingKind.strength)) {
        final main = {for (final i in main_(s)) ...i.exercise.muscles};
        final cool = {
          for (final i in s.items)
            if (i.block == 'cool_down') ...i.exercise.muscles,
        };
        expect(cool.intersection(main), hasLength(greaterThan(2)));
        final warm = s.items.where((i) => i.block == 'warm_up').toList();
        expect(minutesOf(warm), inInclusiveRange(4, 5));
        expect(
          minutesOf(s.items.where((i) => i.block == 'cool_down').toList()),
          inInclusiveRange(3, 5),
        );
      }
    });

    test('keeps the same exercises for weeks at a time', () {
      Set<String> strength(DateTime week) => {
        for (final s in planWeek(week: week, settings: settings()))
          if (s.kind == TrainingKind.strength)
            for (final i in main_(s)) i.exercise.id,
      };
      // Some week in a row of 5 starts a new block, but only one.
      final weeks = [
        for (var i = 0; i < 5; i++)
          strength(_monday.add(Duration(days: 7 * i))),
      ];
      var changes = 0;
      for (var i = 1; i < weeks.length; i++) {
        if (weeks[i].difference(weeks[i - 1]).isNotEmpty) changes++;
      }
      expect(changes, 1);
    });

    test('starting midweek plans fewer sessions, never in the past', () {
      final friday = DateTime.utc(2027, 1, 1);
      final week = planWeek(week: _monday, settings: settings(), from: friday);
      expect(week, hasLength(2));
      expect(week.every((s) => !s.day.isBefore(friday)), isTrue);
      expect(
        planWeek(
          week: _monday,
          settings: settings(),
          from: DateTime.utc(2027, 1, 4),
        ),
        isEmpty,
      );
      // What is already done is not planned again.
      final rest = planWeek(
        week: _monday,
        settings: settings(goal: 'lose_fat', days: 3),
        from: DateTime.utc(2026, 12, 30),
        done: [TrainingKind.strength, TrainingKind.cardio],
      );
      expect(rest.single.kind, TrainingKind.strength);
    });

    test('pregnancy gives only safe yoga and walking', () {
      final week = planWeek(
        week: _monday,
        settings: settings(days: 5, styles: ['gym', 'cardio']),
        limits: const HealthLimits(pregnant: true),
      );
      expect(week.map((s) => s.kind).toSet(), {
        TrainingKind.yoga,
        TrainingKind.cardio,
      });
      for (final s in week.where((s) => s.kind == TrainingKind.cardio)) {
        expect(main_(s).single.exercise.id, 'brisk-walk');
      }
    });

    test('a swap is remembered while it still suits', () {
      final before = planWeek(week: _monday, settings: settings());
      final squat = before
          .expand(main_)
          .firstWhere((i) => i.exercise.slot == Slot.squat);
      final suits = Suitability(level: 2, gear: {'full_gym'});
      final other = alternativesTo(squat.exercise, suits).first;
      expect(other.slot, Slot.squat);
      final history = History(swaps: {squat.exercise.id: other.id});
      final after = planWeek(
        week: _monday,
        settings: settings(),
        history: history,
      ).expand(main_).where((i) => i.swappedFrom == squat.exercise.id);
      expect(after, isNotEmpty);
      expect(after.first.exercise.id, other.id);
      final limited = planWeek(
        week: _monday,
        settings: settings(),
        history: history,
        limits: HealthLimits(areas: other.strains.toSet()),
      ).expand(main_).map((i) => i.exercise.id);
      expect(limited, isNot(contains(other.id)));
    });
  });

  group('a gym program', () {
    const parts = {
      GymProgram.pushPullLegs: ['Push', 'Pull', 'Legs'],
      GymProgram.doubleBodyPart: [
        'Chest and triceps',
        'Back and biceps',
        'Legs and shoulders',
      ],
    };
    List<PlannedSession> gym(List<PlannedSession> week) => [
      for (final s in week)
        if (s.kind == TrainingKind.strength) s,
    ];
    List<String> titles(List<PlannedSession> week) => [
      for (final s in gym(week)) s.title,
    ];

    test('trains the whole body, in order, whatever the goal', () {
      for (final MapEntry(key: program, value: round) in parts.entries) {
        for (final goal in ['lose_fat', 'build_muscle', 'flexibility']) {
          final week = planWeek(
            week: _monday,
            settings: settings(goal: goal, days: 3, program: program),
          );
          expect(titles(week), round, reason: goal);
        }
        expect(
          titles(
            planWeek(
              week: _monday,
              settings: settings(days: 6, program: program),
            ),
          ),
          [...round, ...round],
        );
      }
    });

    test('goes on next week where a short week ended', () {
      for (final days in [1, 2, 4, 5]) {
        for (final MapEntry(key: program, value: round) in parts.entries) {
          final all = [
            for (var w = 0; w < 6; w++)
              ...titles(
                planWeek(
                  week: _monday.add(Duration(days: 7 * w)),
                  settings: settings(days: days, program: program),
                ),
              ),
          ];
          final start = round.indexOf(all.first);
          expect(all, [
            for (var i = 0; i < all.length; i++) round[(start + i) % 3],
          ]);
        }
      }
    });

    test('leaves a day for everything else the person chose', () {
      final week = planWeek(
        week: _monday,
        settings: settings(
          goal: 'lose_fat',
          days: 5,
          styles: ['gym', 'yoga', 'cardio'],
          program: GymProgram.pushPullLegs,
        ),
      );
      expect(titles(week), ['Push', 'Pull', 'Legs']);
      expect(week.map((s) => s.kind), contains(TrainingKind.yoga));
      expect(week.map((s) => s.kind), contains(TrainingKind.cardio));
    });

    test('planning again goes on with the parts that are left', () {
      List<String> rest(List<String> done) => titles(
        planWeek(
          week: _monday,
          settings: settings(days: 3, program: GymProgram.pushPullLegs),
          from: _monday.add(const Duration(days: 1)),
          done: [for (final _ in done) TrainingKind.strength],
          doneTitles: done,
        ),
      );
      expect(rest(['Push']), ['Pull', 'Legs']);
      // Something done before the program was chosen is not part of it.
      expect(rest(['Full body A']), ['Push', 'Pull']);
    });

    test('each double body part workout has both parts, first one first', () {
      const slots = {
        'Chest and triceps': ({Slot.pushFlat, Slot.chest}, {Slot.triceps}),
        'Back and biceps': ({Slot.pullDown, Slot.pullFlat}, {Slot.biceps}),
        'Legs and shoulders': (
          {Slot.squat, Slot.hinge, Slot.lunge, Slot.legCurl, Slot.calves},
          {Slot.pushUp, Slot.shoulder, Slot.rearShoulder},
        ),
      };
      for (final minutes in [15, 30, 60, 90]) {
        for (final s in planWeek(
          week: _monday,
          settings: settings(
            days: 3,
            minutes: minutes,
            program: GymProgram.doubleBodyPart,
          ),
        )) {
          final (first, second) = slots[s.title]!;
          final order = [
            for (final i in main_(s))
              if (first.contains(i.exercise.slot))
                0
              else if (second.contains(i.exercise.slot))
                1
              else
                2,
          ];
          expect(order, containsAll([0, 1]), reason: '${s.title} $minutes');
          expect(order, [...order]..sort());
        }
      }
    });

    test('is for the gym only, and gives way to health limits', () {
      const program = GymProgram.pushPullLegs;
      expect(settings(styles: ['home'], program: program).program, isNull);
      for (final limits in const [
        HealthLimits(pregnant: true),
        HealthLimits(takeItEasy: true),
      ]) {
        final week = planWeek(
          week: _monday,
          settings: settings(program: program),
          limits: limits,
        );
        expect(gym(week), isEmpty);
      }
    });

    test('plans made before there were programs still match', () {
      expect(
        settings().fingerprint,
        endsWith('/build_muscle/gym/4/60/2/full_gym'),
      );
      expect(
        settings(program: GymProgram.pushPullLegs).fingerprint,
        isNot(settings().fingerprint),
      );
    });
  });

  group('progress', () {
    PastWeek week(int planned, List<String?> ratings) =>
        PastWeek(planned: planned, ratings: ratings);

    test('missed and hard weeks hold, easy weeks speed up', () {
      expect(
        progressSteps(TrainingKind.yoga, [
          week(2, ['right', 'right']),
          week(3, ['right']),
          week(2, ['hard', 'hard']),
          week(2, ['easy', 'easy']),
          week(2, [null]),
        ]),
        4,
      );
      expect(
        progressSteps(TrainingKind.taiChi, [
          week(3, ['easy', 'easy', 'easy']),
        ]),
        1,
      );
    });

    test('Tai Chi adds a section a week until the form is complete', () {
      List<PlannedItem> at(int steps) => main_(
        planWeek(
          week: _monday,
          settings: settings(styles: ['tai_chi'], days: 3, minutes: 30),
          history: History(steps: {TrainingKind.taiChi: steps}),
        ).first,
      );
      expect(at(0).map((i) => i.exercise.id).toSet(), {'tai-chi-1-opening'});
      expect(at(4).first.exercise.id, 'tai-chi-5-cloud-hands');
      expect(at(9).first.exercise.id, 'tai-chi-10-closing');
      expect(at(10).single.exercise, taiChiFlow);
      expect(at(200).single.exercise, taiChiFlow);
    });

    test('cardio grows by about a tenth and stops at the session length', () {
      int seconds(int steps) => main_(
        planWeek(
          week: _monday,
          settings: settings(
            styles: ['cardio'],
            goal: 'stay_fit',
            days: 3,
            minutes: 60,
            level: 1,
          ),
          history: History(steps: {TrainingKind.cardio: steps}),
        ).first,
      ).single.seconds!;
      expect(seconds(1) / seconds(0), closeTo(1.1, 0.03));
      expect(seconds(50), 51 * 60);
    });
  });

  group('next weight', () {
    final bench = exerciseLibrary['bench-press']!;
    final raise = exerciseLibrary['dumbbell-lateral-raise']!;
    PastSets did(double lb, List<int> reps, [String? rating = 'right']) =>
        PastSets(
          rating: rating,
          sets: [
            for (final r in reps) SetResult(weightKg: lbToKg(lb), reps: r),
          ],
        );
    ({double? lb, int? reps}) next(
      List<PastSets> past, {
      Exercise? of,
      int reps = 8,
    }) {
      final s = suggestNext(
        exercise: of ?? bench,
        targetSets: 3,
        targetReps: reps,
        newestFirst: past,
        units: UnitSystem.us,
      );
      return (
        lb: s.weightKg == null
            ? null
            : double.parse(kgToLb(s.weightKg!).toStringAsFixed(3)),
        reps: s.reps,
      );
    }

    test('no guess without a first session', () {
      expect(next([]), (lb: null, reps: 8));
    });
    test('about 5% more after every set was completed', () {
      expect(
        next([
          did(100, [8, 8, 8]),
        ]),
        (lb: 105, reps: 8),
      );
      expect(
        next([
          did(200, [8, 9, 8]),
        ]),
        (lb: 210, reps: 8),
      );
      expect(
        next([
          did(100, [8, 8, 8], 'easy'),
        ]),
        (lb: 110, reps: 8),
      );
    });
    test(
      'the same again after missed reps, a missed set or a hard session',
      () {
        expect(
          next([
            did(100, [8, 8, 6]),
          ]),
          (lb: 100, reps: 8),
        );
        expect(
          next([
            did(100, [8, 8]),
          ]),
          (lb: 100, reps: 8),
        );
        expect(
          next([
            did(100, [8, 8, 8], 'hard'),
          ]),
          (lb: 100, reps: 8),
        );
      },
    );
    test('5% less after two hard sessions', () {
      final hard = did(200, [8, 7, 6], 'hard');
      expect(next([hard, hard]), (lb: 190, reps: 8));
      expect(
        next([
          did(5, [8], 'hard'),
          did(5, [8], 'hard'),
        ]).lb,
        5,
      );
    });
    test('light weights add reps before the next weight', () {
      expect(
        next(
          [
            did(10, [12, 12, 12]),
          ],
          of: raise,
          reps: 12,
        ),
        (lb: 10, reps: 13),
      );
      expect(
        next(
          [
            did(10, [15, 15, 15]),
          ],
          of: raise,
          reps: 12,
        ),
        (lb: 15, reps: 12),
      );
    });
    test('body weight adds a rep, up to half as many again', () {
      final pushUp = exerciseLibrary['push-up']!;
      PastSets did(int reps) => PastSets(
        rating: 'right',
        sets: [for (var i = 0; i < 3; i++) SetResult(reps: reps)],
      );
      expect(next([did(8)], of: pushUp), (lb: null, reps: 9));
      expect(next([did(12)], of: pushUp), (lb: null, reps: 12));
      expect(next([did(5)], of: pushUp), (lb: null, reps: 8));
    });
  });

  test('health limits refuse anything unexpected', () {
    const limits = HealthLimits(areas: {'knees'}, takeItEasy: true);
    expect(HealthLimits.fromJson(limits.toJson())!.areas, {'knees'});
    for (final bad in [
      null,
      'x',
      {'areas': 'knees', 'easy': false, 'pregnant': false},
      {
        'areas': ['brain'],
        'easy': false,
        'pregnant': false,
      },
      {'areas': <String>[], 'easy': 1, 'pregnant': false},
    ]) {
      expect(HealthLimits.fromJson(bad), isNull);
    }
  });

  test('next week is planned from Friday', () {
    expect(weeksToPlan(DateTime(2026, 12, 31)), [_monday]);
    expect(weeksToPlan(DateTime(2027, 1, 1)), [
      _monday,
      DateTime.utc(2027, 1, 4),
    ]);
    expect(weeksToPlan(DateTime(2027, 1, 3)).first, _monday);
  });
  test(
    'published changes reach new plans, and hidden exercises leave them',
    () {
      addTearDown(() => publishExercises(const []));
      final settings = TrainingSettings(
        goal: 'build_muscle',
        styles: ['gym'],
        days: 3,
        minutes: 45,
        level: 2,
        gear: ['full_gym'],
      );
      List<PlannedSession> plan() =>
          planWeek(week: DateTime.utc(2027, 1, 4), settings: settings);
      Set<String> main() => {
        for (final s in plan())
          for (final i in s.items)
            if (i.block == 'main') i.exercise.id,
      };
      final before = main();
      final gone = before.first;
      publishExercises(const [], hidden: {gone, 'standing-breathing'});
      expect(main(), isNot(contains(gone)));
      expect(exerciseLibrary[gone], isNotNull);
      expect(
        exercisesOf(LibraryPart.stretch).map((e) => e.id),
        contains('standing-breathing'),
      );
      publishExercises(const []);
      expect(main(), before);
    },
  );
  test('every built-in exercise survives being written and read', () {
    for (final e in builtInExercises.values) {
      final json = exerciseToJson(e);
      expect(exerciseToJson(exerciseFromJson(json)), json, reason: e.id);
    }
  });

  test('an unfinished exercise says what is missing', () {
    final good = exerciseToJson(builtInExercises['bench-press']!);
    void refuses(String field, Object? value) => expect(
      () => exerciseFromJson({...good, field: value}),
      throwsA(isA<InvalidRecord>().having((e) => e.field, 'field', field)),
    );
    refuses('id', '../bench');
    refuses('name', ' ');
    refuses('slot', 'form');
    refuses('level', 4);
    refuses('cues', <String>[]);
    refuses('strains', ['soul']);
    refuses('pregnancy_safe', null);
    refuses('video', '../../etc');
    refuses('muscles', <String>[]);
  });
}
