import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/custom_plans.dart';
import '../logic/training.dart';
import '../sync/plan_sync.dart';
import '../sync/sync_engine.dart';
import 'account_data.dart';
import 'exercise_picture.dart';
import 'health_form.dart';
import 'home.dart';
import 'labels.dart';
import 'meals.dart';
import 'my_plans.dart';
import 'player.dart';
import 'profile_forms.dart';
import 'share.dart';
import 'subscription.dart';
import 'watch_video.dart';
import 'widgets.dart';

const _dayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String dayName(String date) => _dayNames[DateTime.parse(date).weekday - 1];

/// The plan for the week starting on [monday], if it is on this device.
///
/// Weeks of the person's own plan stand in for the suggested ones.
Plan? planFor(AccountData data, DateTime monday) {
  final sunday = formatDate(monday.add(const Duration(days: 6)));
  if (data.ownWorkoutsOn(sunday)) {
    final own = data.ownPlan!;
    return Plan(
      id: ownWeekId(own.id, monday),
      editedAt: own.editedAt,
      rev: 0,
      source: 'custom',
      weekStart: formatDate(monday),
      settings: '',
      rulesVersion: 0,
    );
  }
  return data.plans.where((p) => p.weekStart == formatDate(monday)).firstOrNull;
}

/// What the Plan tab shows.
enum _Show { workouts, meals, own }

class PlanTab extends StatefulWidget {
  const PlanTab({super.key});
  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  bool _next = false;
  _Show _show = _Show.workouts;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final now = data.store.now();
    final thisWeek = weekStart(now);
    final nextWeek = thisWeek.add(const Duration(days: 7));
    final meals = _show == _Show.meals;
    final hasNext = meals
        ? data.mealPlans.any((p) => p.weekStart == formatDate(nextWeek)) ||
              data.ownFoodOn(formatDate(nextWeek))
        : planFor(data, nextWeek) != null;
    final week = _next && hasNext ? nextWeek : thisWeek;
    final plan = planFor(data, week);
    final sessions = [
      for (final s in data.sessions)
        if (s.planId == plan?.id) s,
    ];
    return PageBody(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Your plan', style: theme.textTheme.headlineMedium),
            ),
            if (_show == _Show.workouts && sessions.isNotEmpty)
              IconButton(
                tooltip: 'Share this week',
                icon: const Icon(Icons.share),
                onPressed: () =>
                    openShare(context, weekToShare(data, sessions)),
              ),
          ],
        ),
        SegmentedButton<_Show>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _Show.workouts, label: Text('Workouts')),
            ButtonSegment(value: _Show.meals, label: Text('Meals')),
            ButtonSegment(value: _Show.own, label: Text('My plans')),
          ],
          selected: {_show},
          onSelectionChanged: (v) => setState(() => _show = v.first),
        ),
        if (_show != _Show.own && data.ownPlan != null)
          Text(
            'You follow your own plan, ${data.ownPlan!.name}.',
            style: theme.textTheme.bodyMedium,
          ),
        if (hasNext && _show != _Show.own)
          Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('This week')),
                ButtonSegment(value: true, label: Text('Next week')),
              ],
              selected: {week == nextWeek},
              onSelectionChanged: (v) => setState(() => _next = v.first),
            ),
          ),
        if (_show == _Show.own)
          const MyPlans()
        else if (meals)
          MealWeek(key: ValueKey(week), week: week)
        else ...[
          const PlanNotice(),
          if (plan != null) _Week(plan: plan, week: week),
        ],
        Text(disclaimer, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// Says what is needed before there is a plan, or that it is out of date.
/// Shows nothing when all is well.
class PlanNotice extends StatelessWidget {
  const PlanNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final settings = data.training;
    final plan = planFor(data, weekStart(data.store.now()));
    final plans = data.account.plans;
    final phase = plans.phaseOf(PlanKind.workouts).value;
    // The rules version comes first and is not something a person changed.
    String answers(String fingerprint) =>
        fingerprint.substring(fingerprint.indexOf('/') + 1);

    if (data.ownWorkoutsOn(formatDate(data.store.now()))) {
      return const SizedBox.shrink();
    }
    final offline = data.sync.phase.value == SyncPhase.offline;
    if (settings == null) {
      return NoticePanel(
        title: 'Tell us how you like to train',
        text: 'Choose your training and how many days a week. Your plan is built from that.',
        action: 'Add training details',
        onAction: () => openForm(
          context,
          'Your training',
          (close) => TrainingForm(onSaved: close),
        ),
      );
    }
    if (data.limits == null) {
      return NoticePanel(
        title: 'A quick health check',
        text: plan == null
            ? 'Two or three questions, so your plan leaves out what does not suit you.'
            : 'Your health answers are kept on each device. Answer them here too, so new plans can be made on this one.',
        action: 'Answer now',
        onAction: () => openHealthCheck(context),
      );
    }
    if (phase == PlanPhase.needsSubscription &&
        (plan == null || data.replanDue)) {
      return const ClosedNotice(
        title: 'New plans have stopped',
        text: 'Everything you logged is still here.',
      );
    }
    if (plan == null) {
      if (offline) {
        return const NoticePanel(
          title: 'Connect once to get this week’s plan',
          text: 'After that, the whole week works without a connection.',
        );
      }
      if (phase == PlanPhase.failed) {
        return NoticePanel(
          title: 'Your plan is not ready',
          text: 'Something went wrong while making it.',
          action: 'Try again',
          onAction: () => unawaited(plans.retry()),
        );
      }
      return const Panel(
        child: Row(
          spacing: 16,
          children: [
            SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            Expanded(child: Text('Building your week…')),
          ],
        ),
      );
    }
    if (data.replanDue) {
      return NoticePanel(
        title: 'Your plan is being updated',
        text: offline
            ? 'This happens by itself when you are online again.'
            : 'The days to come will change in a moment.',
      );
    }
    if (answers(plan.settings) != answers(settings.fingerprint)) {
      return NoticePanel(
        title: 'Your answers have changed',
        text: 'Update the days still to come? Workouts you have done stay as they are.',
        action: 'Update plan',
        onAction: () => unawaited(plans.replan(PlanKind.workouts)),
      );
    }
    return const SizedBox.shrink();
  }
}

class NoticePanel extends StatelessWidget {
  const NoticePanel({
    super.key,
    required this.title,
    required this.text,
    this.action,
    this.onAction,
  });
  final String title;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Text(text),
        if (action != null)
          FilledButton.tonal(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class _Week extends StatelessWidget {
  const _Week({required this.plan, required this.week});
  final Plan plan;
  final DateTime week;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = formatDate(data.store.now());
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          for (var d = 0; d < 7; d++)
            ...() {
              final day = formatDate(week.add(Duration(days: d)));
              final sessions = data.sessions
                  .where((s) => s.planId == plan.id && s.day == day)
                  .toList();
              final label = day == today
                  ? '${dayName(day)}, today'
                  : dayName(day);
              if (sessions.isEmpty) {
                return [
                  ListTile(
                    leading: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        Icons.bedtime_outlined,
                        color: scheme.outline,
                      ),
                    ),
                    title: Text(
                      'Rest',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    subtitle: Text(label),
                  ),
                ];
              }
              return [
                for (final s in sessions)
                  ListTile(
                    selected: day == today,
                    leading: CircleAvatar(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: Icon(kindIcon(TrainingKind.fromWire(s.kind))),
                    ),
                    title: Text(s.title),
                    subtitle: Text('$label, about ${s.minutes} min'),
                    trailing: switch (workoutFor(s, data.workouts)) {
                      null => const Icon(Icons.chevron_right),
                      final w when w.endedAt == null => const Text('Started'),
                      _ => Icon(
                        Icons.check_circle,
                        color: scheme.primary,
                        semanticLabel: 'Done',
                      ),
                    },
                    onTap: () => openSession(context, s.id),
                  ),
              ];
            }(),
        ],
      ),
    );
  }
}

void openSession(BuildContext context, String sessionId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionPage(sessionId: sessionId),
      ),
    );

/// What is in one session, with the button to start it.
class SessionPage extends StatelessWidget {
  const SessionPage({super.key, required this.sessionId});
  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final session = data.sessions.where((s) => s.id == sessionId).firstOrNull;
    if (session == null) {
      return const FormPage(
        title: 'Workout',
        child: Text('Your plan has changed. Go back to see the new week.'),
      );
    }
    final items = data.items[sessionId] ?? const <PlanItem>[];
    final workout = workoutFor(session, data.workouts);
    return Scaffold(
      appBar: AppBar(title: Text(session.title)),
      body: PageBody(
        children: [
          Text(
            '${dayName(session.day)}, about ${session.minutes} min',
            style: theme.textTheme.bodyLarge,
          ),
          WorkoutButton(session: session),
          for (final MapEntry(key: block, value: label) in blockLabels.entries)
            if (items.any((i) => i.block == block))
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(label, style: theme.textTheme.titleMedium),
                    ),
                    for (final i in items.where((i) => i.block == block))
                      ItemTile(
                        item: i,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExercisePage(
                              sessionId: sessionId,
                              itemId: i.id,
                              canSwap: workout == null,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Starts, continues, or says that a session is done.
class WorkoutButton extends StatelessWidget {
  const WorkoutButton({super.key, required this.session});
  final PlanSession session;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final workout = workoutFor(session, data.workouts);
    if (workout?.endedAt != null) {
      return Row(
        spacing: 8,
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
          ),
          Expanded(child: Text('Done on ${showDate(workout!.performedOn)}')),
        ],
      );
    }
    final ready = data.items[session.id]?.isNotEmpty ?? false;
    if (!ready && data.ownWorkoutsOn(session.day)) {
      // An activity without exercises, so there is nothing to play.
      return FilledButton.icon(
        onPressed: () => unawaited(logActivity(data.store, session)),
        icon: const Icon(Icons.check),
        label: const Text('Mark as done'),
      );
    }
    return FilledButton.icon(
      onPressed: ready ? () => openPlayer(context, session) : null,
      icon: const Icon(Icons.play_arrow),
      label: Text(workout == null ? 'Start workout' : 'Continue workout'),
    );
  }
}

class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    this.onTap,
    this.done = false,
    this.selected = false,
  });
  final PlanItem item;
  final VoidCallback? onTap;
  final bool done;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: selected,
    leading: ExercisePicture(
      exercise: exerciseOf(item),
      size: 48,
      moving: false,
    ),
    title: Text(exerciseName(item.exerciseId)),
    subtitle: Text(describeDose(item)),
    trailing: done ? const Icon(Icons.check, semanticLabel: 'Done') : null,
    onTap: onTap,
  );
}

/// How to do one exercise, and what could replace it.
class ExercisePage extends StatelessWidget {
  const ExercisePage({
    super.key,
    required this.sessionId,
    required this.itemId,
    required this.canSwap,
  });
  final String sessionId;
  final String itemId;
  final bool canSwap;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final item = data.items[sessionId]
        ?.where((i) => i.id == itemId)
        .firstOrNull;
    if (item == null) {
      return const FormPage(
        title: 'Exercise',
        child: Text('Your plan has changed. Go back to see the new week.'),
      );
    }
    final exercise = exerciseOf(item);
    return Scaffold(
      appBar: AppBar(title: Text(exerciseName(item.exerciseId))),
      body: PageBody(
        children: [
          Center(child: ExercisePicture(exercise: exercise, size: 260)),
          Text(
            describeDose(item),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (exercise?.webVideo != null) WatchButton(exercise: exercise),
          if (exercise != null) Cues(exercise: exercise),
          if (canSwap) SwapButton(item: item),
        ],
      ),
    );
  }
}

class Cues extends StatelessWidget {
  const Cues({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final (i, cue) in exercise.cues.indexed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text('${i + 1}.'),
            Expanded(child: Text(cue)),
          ],
        ),
      if (exercise.easier != null) Text('Easier: ${exercise.easier}'),
    ],
  );
}

/// Offers exercises that do the same job. Hidden when there are none.
class SwapButton extends StatelessWidget {
  const SwapButton({super.key, required this.item});
  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final exercise = exerciseOf(item);
    // Exercises of the person's own plan are changed in that plan.
    if (exercise == null || !data.isSuggested(item)) {
      return const SizedBox.shrink();
    }
    final options = alternativesTo(exercise, data.suits);
    if (options.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Swap for another exercise'),
        onPressed: () async {
          final next = await showModalBottomSheet<Exercise>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            constraints: BoxConstraints(
              maxWidth: 640,
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            builder: (context) => ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final e in options)
                  ListTile(
                    leading: ExercisePicture(
                      exercise: e,
                      size: 48,
                      moving: false,
                    ),
                    title: Text(e.name),
                    subtitle: e.id == item.swappedFrom
                        ? const Text('Planned first')
                        : null,
                    onTap: () => Navigator.pop(context, e),
                  ),
              ],
            ),
          );
          if (next != null) await swapExercise(data.store, item, next);
        },
      ),
    );
  }
}
