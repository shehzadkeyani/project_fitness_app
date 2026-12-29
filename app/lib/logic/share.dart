import 'package:fitness_core/fitness_core.dart';

import '../config.dart';
import '../data/database.dart';
import 'custom_plans.dart';
import 'food.dart';
import 'insights.dart';
import 'training.dart';

/// One row of a shared picture.
class ShareLine {
  const ShareLine(
    this.title, {
    this.detail,
    this.note,
    this.progress,
    this.more = const [],
  });
  final String title;
  final String? detail;
  final String? note;

  /// From 0 to 1, drawn as a bar.
  final double? progress;

  /// Only in the text, because the picture has no room for it.
  final List<String> more;
}

/// What goes out, as a picture and as text.
class ShareCard {
  const ShareCard({
    required this.title,
    this.above,
    this.stats = const [],
    this.lines = const [],
  });
  final String title;

  /// Small words over the title, such as the date.
  final String? above;
  final List<({String value, String label})> stats;
  final List<ShareLine> lines;

  static const _signature = 'Shared from $appName';

  List<String> get _opening => [
    [title, ?above].join(', '),
    if (stats.isNotEmpty) stats.map((s) => '${s.value} ${s.label}').join(', '),
  ];

  String get text => [
    ..._opening,
    if (lines.isNotEmpty) '',
    for (final l in lines) ...[_describe(l), for (final m in l.more) '  $m'],
    '',
    _signature,
  ].join('\n');

  /// As many whole lines as fit in [limit] characters, for places that do not
  /// take long posts.
  String textWithin(int limit) {
    if (text.length <= limit) return text;
    final kept = [..._opening];
    String finished() => [...kept, _signature].join('\n');
    for (final l in lines) {
      kept.add(_describe(l));
      if (finished().length > limit) {
        kept.removeLast();
        break;
      }
    }
    return finished();
  }

  static String _describe(ShareLine l) => [
    l.title,
    if (l.detail != null || l.note != null)
      [?l.detail, if (l.note != null) '(${l.note})'].join(' '),
  ].join(': ');
}

/// Something a person can leave out of what they share.
class ShareOption {
  const ShareOption(this.key, this.label, {this.on = true});
  final String key;
  final String label;

  /// Whether it is in before they choose. Body numbers and names are not.
  final bool on;
}

/// Something to share, made again whenever the choices change.
class Shareable {
  const Shareable({
    required this.fileName,
    required this.options,
    required this.make,
  });
  final String fileName;
  final List<ShareOption> options;
  final ShareCard Function(Set<String> chosen) make;
}

String _count(int n, String one) => n == 1 ? one : '${one}s';

const _around = {Slot.raise, Slot.loosen, Slot.stretch};

/// A finished workout. How it felt is never part of it.
Shareable shareWorkout(
  WorkoutLog workout,
  List<WorkoutSet> sets, {
  required String date,
  required String firstName,
  required UnitSystem units,
}) {
  final byExercise = <String, List<WorkoutSet>>{};
  for (final s in sets) {
    (byExercise[s.exerciseId] ??= []).add(s);
  }
  // Warm-up moves and stretches only when there was nothing else.
  final main = {
    for (final MapEntry(:key, :value) in byExercise.entries)
      if (!_around.contains(exerciseLibrary[key]?.slot)) key: value,
  };
  final shown = main.isEmpty ? byExercise : main;
  final lifted = shown.values.any((s) => s.any((x) => x.weightKg != null));
  final minutes = workoutMinutes(workout);
  return Shareable(
    fileName: 'workout-${workout.performedOn}',
    options: [
      const ShareOption('date', 'Date'),
      const ShareOption('time', 'Time spent'),
      if (shown.isNotEmpty) const ShareOption('exercises', 'Exercises'),
      if (lifted) const ShareOption('weights', 'Weights lifted', on: false),
      const ShareOption('name', 'My first name', on: false),
    ],
    make: (on) => ShareCard(
      title: workout.title,
      above: [
        if (on.contains('name')) firstName,
        if (on.contains('date')) date,
      ].join(', ').orNull,
      stats: [
        if (on.contains('time')) (value: '$minutes', label: 'min'),
        if (on.contains('exercises')) ...[
          (value: '${shown.length}', label: _count(shown.length, 'exercise')),
          if (shown.values.fold(0, (n, s) => n + s.length) case final n)
            (value: '$n', label: _count(n, 'set')),
        ],
      ],
      lines: [
        if (on.contains('exercises'))
          for (final MapEntry(key: id, value: done) in shown.entries)
            ShareLine(
              exerciseName(id),
              detail: [
                done.length == 1 && done.single.seconds != null
                    ? describeSeconds(done.single.seconds!)
                    : '${done.length} ${_count(done.length, 'set')}',
                if (on.contains('weights'))
                  if (_heaviest(done) case final best?)
                    describeSet(best, units),
              ].join(', '),
            ),
      ],
    ),
  );
}

WorkoutSet? _heaviest(List<WorkoutSet> sets) {
  WorkoutSet? best;
  for (final s in sets) {
    if (s.weightKg == null) continue;
    final more = best == null ? 1 : s.weightKg!.compareTo(best.weightKg!);
    if (more > 0 || (more == 0 && (s.reps ?? 0) > (best!.reps ?? 0))) best = s;
  }
  return best;
}

/// How far along the targets are. The body's own numbers stay out until the
/// person adds them.
Shareable shareProgress({
  required String? goal,
  required Map<SeriesKey, Target> targets,
  required List<Measurement> measurements,
  required int done,
  required int planned,
  required String day,
  required String date,
  required String firstName,
  required UnitSystem units,
}) {
  final entries = targets.entries.toList();
  return Shareable(
    fileName: 'progress-$day',
    options: [
      if (goal != null) const ShareOption('goal', 'My goal'),
      if (done > 0) const ShareOption('workouts', 'Workouts this week'),
      for (final (i, e) in entries.indexed)
        ShareOption('target-$i', seriesName(e.key)),
      if (entries.isNotEmpty)
        const ShareOption('numbers', 'Exact measurements', on: false),
      const ShareOption('date', 'Date'),
      const ShareOption('name', 'My first name', on: false),
    ],
    make: (on) => ShareCard(
      title: 'My progress',
      above: [
        if (on.contains('name')) firstName,
        if (on.contains('goal')) ?goal,
        if (on.contains('date')) date,
      ].join(', ').orNull,
      stats: [
        if (on.contains('workouts'))
          (
            value: planned >= done ? '$done of $planned' : '$done',
            label:
                '${_count(planned >= done ? planned : done, 'workout')} this week',
          ),
      ],
      lines: [
        for (final (i, MapEntry(:key, :value)) in entries.indexed)
          if (on.contains('target-$i'))
            () {
              String show(double v) => formatValue(v, key.kind.quantity, units);
              final current =
                  latestIn(measurements, key)?.value ?? value.startValue;
              final progress = goalProgress(
                start: value.startValue,
                target: value.targetValue,
                current: current,
              )!;
              return ShareLine(
                seriesName(key),
                detail: describeProgress(progress),
                progress: progress,
                note: on.contains('numbers')
                    ? '${show(value.startValue)} to ${show(current)}, target ${show(value.targetValue)}'
                    : null,
              );
            }(),
      ],
    ),
  );
}

String describeProgress(double progress) =>
    progress == 1 ? 'Reached' : '${(progress * 100 + 1e-6).floor()}%';

/// The workouts of one week, in order.
Shareable shareWeek(
  List<PlanSession> sessions,
  Map<String, List<PlanItem>> items, {
  required String firstName,
}) => _sharePlan(
  title: 'My training week',
  fileName: 'training-week',
  firstName: firstName,
  workouts: [
    for (final s in sessions)
      (
        title:
            '${weekdays[weekdayOf(DateTime.parse(s.day))]!.substring(0, 3)}, ${s.title}',
        days: null,
        minutes: s.minutes,
        exercises: [
          for (final i in items[s.id] ?? const <PlanItem>[])
            if (i.block == 'main')
              '${exerciseName(i.exerciseId)}, ${describeDose(i)}',
        ],
      ),
  ],
);

/// A plan the person built.
Shareable shareOwnPlan(
  CustomPlan plan,
  List<CustomWorkout> workouts,
  Map<String, List<CustomExercise>> exercises, {
  required double? calories,
  required String firstName,
}) => _sharePlan(
  title: plan.name,
  fileName: 'my-plan',
  firstName: firstName,
  calories: calories,
  workouts: [
    for (final w in workouts)
      (
        title: w.title,
        days: describeDays(w.days),
        minutes: w.minutes,
        exercises: [
          for (final e in exercises[w.id] ?? const <CustomExercise>[])
            '${exerciseName(e.exerciseId)}, ${e.sets > 1 ? '${e.sets} sets of ' : ''}'
                '${e.seconds != null ? describeSeconds(e.seconds!) : '${e.reps} reps'}',
        ],
      ),
  ],
);

Shareable _sharePlan({
  required String title,
  required String fileName,
  required String firstName,
  required List<
    ({String title, String? days, int minutes, List<String> exercises})
  >
  workouts,
  double? calories,
}) => Shareable(
  fileName: fileName,
  options: [
    const ShareOption('time', 'Time for each'),
    if (workouts.any((w) => w.exercises.isNotEmpty))
      const ShareOption('exercises', 'Exercises, in the text'),
    if (calories != null)
      const ShareOption('calories', 'Calories a day', on: false),
    const ShareOption('name', 'My first name', on: false),
  ],
  make: (on) => ShareCard(
    title: title,
    above: on.contains('name') ? firstName.orNull : null,
    stats: [
      if (calories != null && on.contains('calories'))
        (value: formatThousands(calories), label: 'kcal a day'),
    ],
    lines: [
      for (final w in workouts)
        ShareLine(
          w.title,
          detail: on.contains('time') ? '${w.minutes} min' : null,
          note: w.days,
          more: on.contains('exercises') ? w.exercises : const [],
        ),
    ],
  ),
);

extension on String {
  String? get orNull => isEmpty ? null : this;
}
