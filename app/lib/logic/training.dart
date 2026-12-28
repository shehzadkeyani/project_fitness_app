import 'package:clock/clock.dart';
import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';
import '../data/local_store.dart';

const blockLabels = {
  'warm_up': 'Warm-up',
  'main': 'Workout',
  'cool_down': 'Cool-down',
};

Exercise? exerciseOf(PlanItem item) => exerciseLibrary[item.exerciseId];

/// A new exercise can be in a plan a moment before its details arrive.
String exerciseName(String id) => exerciseLibrary[id]?.name ?? 'New exercise';

/// 45 sec, 1 min 30 sec, 20 min.
String describeSeconds(int seconds) {
  if (seconds < 60) return '$seconds sec';
  final rest = seconds % 60;
  return '${seconds ~/ 60} min${rest == 0 ? '' : ' $rest sec'}';
}

/// 1:05, for clocks.
String clockText(Duration left) {
  // Rounded up, so a countdown shows 0:00 only when it is over.
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// What to do, such as "3 sets of 8 reps, each side".
String describeDose(PlanItem item) {
  final amount = item.seconds != null
      ? describeSeconds(item.seconds!)
      : '${item.reps} reps';
  final sides = exerciseOf(item)?.eachSide ?? false ? ', each side' : '';
  return '${item.sets > 1 ? '${item.sets} sets of ' : ''}$amount$sides';
}

String describeSet(WorkoutSet set, UnitSystem units) {
  final exercise = exerciseLibrary[set.exerciseId];
  final amount = set.seconds != null
      ? describeSeconds(set.seconds!)
      : '${set.reps} reps';
  return set.weightKg == null
      ? amount
      : '${formatWeight(set.weightKg!, units)}${_each(exercise)} × ${set.reps}';
}

String _each(Exercise? e) => e?.load == Load.dumbbells ? ' each' : '';

String formatWeight(double kg, UnitSystem units) =>
    formatValue(kg, Quantity.mass, units);

/// The workout for [session], if it was started. The latest one counts.
WorkoutLog? workoutFor(PlanSession session, List<WorkoutLog> newestFirst) =>
    newestFirst.where((w) => w.planSessionId == session.id).firstOrNull;

/// The workout under way, which can be picked up again.
WorkoutLog? openWorkout(List<WorkoutLog> newestFirst, DateTime now) =>
    newestFirst
        .where((w) => w.endedAt == null && !_abandoned(w, now))
        .firstOrNull;

bool _abandoned(WorkoutLog w, DateTime now) =>
    now.difference(DateTime.parse(w.startedAt)) > const Duration(hours: 12);

/// Finishes workouts that were started and never ended, so that what was done
/// still counts.
Future<void> closeAbandoned(LocalStore store) async {
  for (final w in await store.watchWorkouts().first) {
    if (w.endedAt != null || !_abandoned(w, store.now())) continue;
    final sets = await store.setsOf(w.id);
    if (sets.isEmpty) continue;
    await endWorkout(store, w, endedAt: DateTime.parse(sets.last.doneAt));
  }
}

Future<void> endWorkout(
  LocalStore store,
  WorkoutLog workout, {
  required DateTime endedAt,
  String? rating,
}) async => store.save(workoutLogsTable, {
  ...await store.fieldsOf(workoutLogsTable, workout.id),
  'ended_at': formatInstant(endedAt),
  'rating': rating,
}, id: workout.id);

Future<String> startWorkout(LocalStore store, PlanSession session) {
  final now = store.now();
  return store.save(workoutLogsTable, {
    'plan_session_id': session.id,
    'kind': session.kind,
    'title': session.title,
    'performed_on': formatDate(now),
    'started_at': formatInstant(now),
  });
}

/// Logs a planned activity that has no exercises to go through as done today.
Future<void> logActivity(LocalStore store, PlanSession session) {
  final now = store.now();
  return store.save(workoutLogsTable, {
    'plan_session_id': session.id,
    'kind': session.kind,
    'title': session.title,
    'performed_on': formatDate(now),
    'started_at': formatInstant(
      now.subtract(Duration(minutes: session.minutes)),
    ),
    'ended_at': formatInstant(now),
  });
}

/// The next set, from what was done before today's workout.
Suggestion suggestionFor(
  PlanItem item, {
  required String workoutId,
  required List<WorkoutSet> sets,
  required List<WorkoutLog> workouts,
  required UnitSystem units,
}) {
  final exercise = exerciseOf(item);
  if (exercise == null || item.reps == null) return const Suggestion();
  final byWorkout = <String, List<WorkoutSet>>{};
  for (final s in sets) {
    if (s.exerciseId == item.exerciseId && s.workoutLogId != workoutId) {
      (byWorkout[s.workoutLogId] ??= []).add(s);
    }
  }
  return suggestNext(
    exercise: exercise,
    targetSets: item.sets,
    targetReps: item.reps!,
    units: units,
    newestFirst: [
      for (final w in workouts)
        if (byWorkout[w.id] case final done?)
          PastSets(
            rating: w.rating,
            sets: [
              for (final s in done)
                SetResult(weightKg: s.weightKg, reps: s.reps),
            ],
          ),
    ],
  );
}

/// Puts [next] in the place of the exercise in [item]. The plan remembers what
/// was there first, and later weeks use the replacement too.
Future<void> swapExercise(
  LocalStore store,
  PlanItem item,
  Exercise next,
) async {
  final fields = await store.fieldsOf(planItemsTable, item.id);
  final wasTimed = item.seconds != null;
  await store.save(planItemsTable, {
    ...fields,
    'exercise_id': next.id,
    'swapped_from': item.swappedFrom ?? item.exerciseId,
    if (wasTimed != next.timed) ...{
      'reps': next.timed ? null : (next.maxReps ?? 10).clamp(1, 10),
      'seconds': next.seconds,
    },
  }, id: item.id);
}

int workoutMinutes(WorkoutLog w) => w.endedAt == null
    ? 0
    : (DateTime.parse(w.endedAt!)
                  .difference(DateTime.parse(w.startedAt))
                  .inSeconds /
              60)
          .round()
          .clamp(1, 600);

DateTime timerNow() => clock.now();
