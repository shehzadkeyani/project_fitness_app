import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/training.dart';
import 'account_data.dart';
import 'exercise_picture.dart';
import 'labels.dart';
import 'plan.dart';
import 'share.dart';
import 'widgets.dart';

/// Today's workout, or what comes next.
class TodayWorkout extends StatelessWidget {
  const TodayWorkout({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final now = data.store.now();
    final today = formatDate(now);
    final plan = planFor(data, weekStart(now));
    if (plan == null ||
        (!data.ownWorkoutsOn(today) &&
            (data.limits == null || data.training == null))) {
      return const PlanNotice();
    }
    bool started(PlanSession s) => workoutFor(s, data.workouts) != null;

    // A workout under way comes first, whichever day it was planned for.
    final open = openWorkout(data.workouts, now);
    final underWay = open == null
        ? null
        : data.sessions.where((s) => s.id == open.planSessionId).firstOrNull;
    final planned = data.sessions.where((s) => s.day == today).toList();
    final shown = underWay != null
        ? [underWay]
        : planned.where((s) => !started(s)).toList();
    final doneToday = data.workouts
        .where((w) => w.performedOn == today && w.endedAt != null)
        .toList();
    if (shown.isNotEmpty) {
      return Column(
        spacing: 16,
        children: [for (final s in shown) _SessionCard(session: s)],
      );
    }
    final next = data.sessions
        .where((s) => s.day.compareTo(today) > 0 && !started(s))
        .firstOrNull;
    final missed = data.sessions
        .where(
          (s) =>
              s.planId == plan.id && s.day.compareTo(today) < 0 && !started(s),
        )
        .lastOrNull;
    final theme = Theme.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            doneToday.isEmpty ? 'Rest day' : 'Workout done',
            style: theme.textTheme.titleMedium,
          ),
          if (doneToday.isNotEmpty)
            Text(
              '${doneToday.first.title}, ${workoutMinutes(doneToday.first)} min',
            ),
          if (doneToday.isNotEmpty)
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openShareWorkout(context, doneToday.first),
              icon: const Icon(Icons.share),
              label: const Text('Share'),
            ),
          if (next != null) Text('Next: ${next.title} on ${dayName(next.day)}'),
          if (doneToday.isEmpty && missed != null)
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openSession(context, missed.id),
              child: Text('Do ${dayName(missed.day)}’s ${missed.title} today'),
            ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});
  final PlanSession session;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final main = [
      for (final i in data.items[session.id] ?? const <PlanItem>[])
        if (i.block == 'main') i,
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today’s workout', style: theme.textTheme.bodySmall),
                    Text(session.title, style: theme.textTheme.titleLarge),
                    Text(
                      data.items[session.id]?.any((i) => i.block != 'main') ??
                              false
                          ? 'About ${session.minutes} min with warm-up and cool-down'
                          : 'About ${session.minutes} min',
                    ),
                  ],
                ),
              ),
              if (main.isNotEmpty)
                ExercisePicture(
                  exercise: exerciseOf(main.first),
                  size: 88,
                  moving: false,
                ),
            ],
          ),
          WorkoutButton(session: session),
          if (data.items[session.id]?.isNotEmpty ?? false)
            TextButton(
              onPressed: () => openSession(context, session.id),
              child: const Text('See the exercises'),
            ),
        ],
      ),
    );
  }
}

({int done, int planned}) thisWeeksWorkouts(AccountData data) {
  final week = weekStart(data.store.now());
  final plan = planFor(data, week);
  return (
    done: data.workouts
        .where(
          (w) =>
              w.endedAt != null &&
              w.performedOn.compareTo(formatDate(week)) >= 0,
        )
        .length,
    planned: plan == null
        ? 0
        : data.sessions.where((s) => s.planId == plan.id).length,
  );
}

/// This week's count and the workouts done lately.
class TrainingPanel extends StatefulWidget {
  const TrainingPanel({super.key});
  @override
  State<TrainingPanel> createState() => _TrainingPanelState();
}

class _TrainingPanelState extends State<TrainingPanel> {
  int _shown = 5;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final plan = planFor(data, weekStart(data.store.now()));
    final done = data.workouts.where((w) => w.endedAt != null).toList();
    final (done: doneThisWeek, :planned) = thisWeeksWorkouts(data);
    if (plan == null && done.isEmpty) return const SizedBox.shrink();
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Workouts', style: theme.textTheme.titleMedium),
                Text(
                  planned == 0
                      ? '$doneThisWeek done this week'
                      : '$doneThisWeek done this week, $planned planned',
                ),
              ],
            ),
          ),
          for (final w in done.take(_shown))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(kindIcon(TrainingKind.fromWire(w.kind))),
              title: Text(w.title),
              subtitle: Text(
                '${showDate(w.performedOn)}, ${workoutMinutes(w)} min',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WorkoutPage(workout: w),
                ),
              ),
            ),
          if (done.length > _shown)
            TextButton(
              onPressed: () => setState(() => _shown += 20),
              child: const Text('Show more'),
            ),
        ],
      ),
    );
  }
}

/// One finished workout.
class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key, required this.workout});
  final WorkoutLog workout;
  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  Future<List<WorkoutSet>>? _sets;

  Future<void> _remove(AccountData data) async {
    final navigator = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this workout?'),
        content: const Text('Its sets are removed too, on all your devices.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await data.store.deleteWorkout(widget.workout.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final w = widget.workout;
    _sets ??= data.store.setsOf(w.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(w.title),
        actions: [
          IconButton(
            tooltip: 'Share workout',
            icon: const Icon(Icons.share),
            onPressed: () => openShareWorkout(context, w),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Text(
            [
              showDate(w.performedOn),
              '${workoutMinutes(w)} min',
              ?switch (w.rating) {
                'easy' => 'felt easy',
                'right' => 'felt about right',
                'hard' => 'felt too hard',
                _ => null,
              },
            ].join(', '),
          ),
          FutureBuilder(
            future: _sets,
            builder: (context, loaded) {
              final byExercise = <String, List<WorkoutSet>>{};
              for (final s in loaded.data ?? const <WorkoutSet>[]) {
                (byExercise[s.exerciseId] ??= []).add(s);
              }
              if (byExercise.isEmpty) return const SizedBox.shrink();
              return Panel(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    for (final MapEntry(key: id, value: sets)
                        in byExercise.entries)
                      ListTile(
                        leading: ExercisePicture(
                          exercise: exerciseLibrary[id],
                          size: 48,
                          moving: false,
                        ),
                        title: Text(exerciseName(id)),
                        subtitle: Text(
                          sets
                              .map((s) => describeSet(s, data.units))
                              .join(', '),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          TextButton(
            onPressed: () => _remove(data),
            child: const Text('Remove workout'),
          ),
        ],
      ),
    );
  }
}
