import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/database.dart';
import '../logic/training.dart';
import '../logic/workout_player.dart';
import 'account_data.dart';
import 'exercise_picture.dart';
import 'plan.dart';
import 'share.dart';
import 'watch_video.dart';
import 'widgets.dart';

/// Starts the workout of [session], or picks it up where it was left.
Future<void> openPlayer(BuildContext context, PlanSession session) async {
  final data = AccountScope.of(context);
  final navigator = Navigator.of(context);
  final items = data.items[session.id] ?? const [];
  final open = workoutFor(session, data.workouts);
  final id = open?.id ?? await startWorkout(data.store, session);
  final done = await data.store.setsOf(id);
  await navigator.push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PlayerScreen(
        session: session,
        player: WorkoutPlayer(
          store: data.store,
          workoutId: id,
          items: items,
          done: done,
        ),
      ),
    ),
  );
}

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.session, required this.player});
  final PlanSession session;
  final WorkoutPlayer player;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  WorkoutPlayer get _player => widget.player;

  @override
  void initState() {
    super.initState();
    _player.onStageEnd = (_) {
      unawaited(SystemSound.play(SystemSoundType.alert));
      unawaited(HapticFeedback.heavyImpact());
    };
    unawaited(_keepAwake(true));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _player.updateItems(
      AccountScope.of(context).items[widget.session.id] ?? const [],
    );
  }

  @override
  void dispose() {
    unawaited(_keepAwake(false));
    _player.dispose();
    super.dispose();
  }

  /// The workout goes on even where the screen cannot be kept on.
  static Future<void> _keepAwake(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {}
  }

  Future<void> _leave() async {
    final data = AccountScope.of(context);
    final navigator = Navigator.of(context);
    if (!_player.hasAnySet) {
      // Opened by mistake or just to look, so it is not a workout.
      navigator.pop();
      await data.store.deleteWorkout(_player.workoutId);
      return;
    }
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave the workout?'),
        content: const Text('What you have done is saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'finish'),
            child: const Text('Finish now'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'later'),
            child: const Text('Continue later'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep going'),
          ),
        ],
      ),
    );
    if (choice == 'finish') _player.goTo(_player.items.length);
    if (choice == 'later') navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_leave());
    },
    child: ListenableBuilder(
      listenable: _player,
      builder: (context, _) {
        final item = _player.item;
        final wide = MediaQuery.sizeOf(context).width >= 900;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.session.title),
            leading: IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: _leave,
            ),
            actions: [
              if (item != null && !wide)
                IconButton(
                  tooltip: 'All exercises',
                  icon: const Icon(Icons.format_list_bulleted),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.8,
                    ),
                    builder: (context) => _UpNext(
                      player: _player,
                      onPicked: () => Navigator.pop(context),
                    ),
                  ),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: _player.items.isEmpty
                    ? 1
                    : _player.index / _player.items.length,
                semanticsLabel: 'Workout progress',
              ),
            ),
          ),
          body: item == null
              ? _FinishView(player: _player)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ItemView(
                        key: ValueKey((item.id, item.exerciseId)),
                        player: _player,
                        item: item,
                      ),
                    ),
                    if (wide) ...[
                      const VerticalDivider(width: 1),
                      SizedBox(width: 340, child: _UpNext(player: _player)),
                    ],
                  ],
                ),
        );
      },
    ),
  );
}

class _UpNext extends StatelessWidget {
  const _UpNext({required this.player, this.onPicked});
  final WorkoutPlayer player;
  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context) {
    final items = player.items;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i == 0 || items[i - 1].block != item.block)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                blockLabels[item.block] ?? '',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ItemTile(
            item: item,
            selected: i == player.index,
            done: player.isDone(item),
            onTap: () {
              player.goTo(i);
              onPicked?.call();
            },
          ),
        ],
      ],
    );
  }
}

/// The exercise under way.
class _ItemView extends StatelessWidget {
  const _ItemView({super.key, required this.player, required this.item});
  final WorkoutPlayer player;
  final PlanItem item;

  /// A countdown waits while a video covers it.
  Future<void> _paused(Future<void> Function() watch) async {
    final running = player.stage != null && !player.paused;
    if (running) player.pause();
    await watch();
    if (running && player.stage != null && player.paused) player.resume();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise = exerciseOf(item);
    final stage = player.stage;
    final block = blockLabels[item.block] ?? '';
    final inBlock = player.items.where((i) => i.block == item.block).toList();
    final next = player.nextItem;
    return Column(
      children: [
        Expanded(
          child: PageBody(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$block ${inBlock.indexOf(item) + 1} of ${inBlock.length}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (item.block != 'main')
                    TextButton(
                      onPressed: player.skipBlock,
                      child: Text('Skip ${block.toLowerCase()}'),
                    ),
                ],
              ),
              Center(
                child: ExercisePicture(
                  exercise: exercise,
                  // Leaves room for the numbers of a lift.
                  size: item.seconds == null ? 170 : 220,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    exerciseName(item.exerciseId),
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(describeDose(item), style: theme.textTheme.bodyLarge),
                ],
              ),
              if (item.seconds == null) _SetList(player: player, item: item),
              if (item.seconds != null && item.sets > 1)
                Text('${player.doneSets(item)} of ${item.sets} sets done'),
              if (exercise?.webVideo != null)
                WatchButton(exercise: exercise, around: _paused),
              if (exercise != null) Cues(exercise: exercise),
              if (player.doneSets(item) == 0 && stage?.kind != StageKind.work)
                SwapButton(item: item),
              if (next != null)
                Text(
                  'Next: ${exerciseName(next.exerciseId)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        _Controls(player: player, item: item),
      ],
    );
  }
}

/// Stays at the bottom, so the thumb always finds it.
class _Controls extends StatelessWidget {
  const _Controls({required this.player, required this.item});
  final WorkoutPlayer player;
  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = player.stage;
    final resting = stage?.kind == StageKind.rest;
    return Material(
      color: resting
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: stage != null
                  ? _Countdown(player: player, stage: stage)
                  : Row(
                      spacing: 8,
                      children: [
                        IconButton(
                          tooltip: 'Previous exercise',
                          onPressed: player.index == 0
                              ? null
                              : () => player.goTo(player.index - 1),
                          icon: const Icon(Icons.skip_previous),
                        ),
                        Expanded(
                          child: item.seconds != null && !player.isDone(item)
                              ? FilledButton.icon(
                                  onPressed: player.startHold,
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Start'),
                                )
                              : FilledButton.tonal(
                                  onPressed: player.skipExercise,
                                  child: Text(
                                    player.isDone(item)
                                        ? 'Next'
                                        : 'Skip this exercise',
                                  ),
                                ),
                        ),
                        IconButton(
                          tooltip: 'Next exercise',
                          onPressed: player.skipExercise,
                          icon: const Icon(Icons.skip_next),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.player, required this.stage});
  final WorkoutPlayer player;
  final Stage stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final left = player.left;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            Text(
              clockText(left),
              key: const Key('countdown'),
              style: theme.textTheme.displaySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Expanded(
              child: Text(stage.label, style: theme.textTheme.titleMedium),
            ),
            if (stage.kind == StageKind.rest)
              TextButton(
                onPressed: player.addRest,
                child: const Text('+15 sec'),
              ),
          ],
        ),
        LinearProgressIndicator(
          value: 1 - left.inMilliseconds / stage.length.inMilliseconds,
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: player.paused ? player.resume : player.pause,
                icon: Icon(player.paused ? Icons.play_arrow : Icons.pause),
                label: Text(player.paused ? 'Resume' : 'Pause'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: player.endStageEarly,
                child: Text(switch (stage.kind) {
                  StageKind.ready => 'Start now',
                  StageKind.work => 'Done',
                  StageKind.rest => 'Skip rest',
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The sets of a lift: done ones with their numbers, then the next one to
/// fill in.
class _SetList extends StatelessWidget {
  const _SetList({required this.player, required this.item});
  final WorkoutPlayer player;
  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final next = player.nextSet;
    final suggestion = suggestionFor(
      item,
      workoutId: player.workoutId,
      sets: data.sets,
      workouts: data.workouts,
      units: data.units,
    );
    WorkoutSet? before;
    for (var n = 1; n <= item.sets; n++) {
      before = player.setDone(item, n) ?? before;
    }
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (suggestion.reason != null && before == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                suggestion.reason!,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          for (var n = 1; n <= item.sets; n++)
            if (player.setDone(item, n) case final done?)
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                ),
                title: Text('Set $n: ${describeSet(done, data.units)}'),
                trailing: TextButton(
                  onPressed: () => player.undoSet(item, n),
                  child: const Text('Undo'),
                ),
              )
            else if (n == next)
              _SetEntry(
                key: ValueKey((item.id, n)),
                setNo: n,
                exercise: exerciseOf(item),
                units: data.units,
                weightKg: before?.weightKg ?? suggestion.weightKg,
                reps: before == null
                    ? suggestion.reps ?? item.reps!
                    : max(before.reps ?? 0, item.reps!),
                onDone: (weightKg, reps) =>
                    player.completeSet(weightKg: weightKg, reps: reps),
              )
            else
              ListTile(
                dense: true,
                leading: const Icon(Icons.circle_outlined),
                title: Text('Set $n'),
              ),
        ],
      ),
    );
  }
}

int max(int a, int b) => a > b ? a : b;

class _SetEntry extends StatefulWidget {
  const _SetEntry({
    super.key,
    required this.setNo,
    required this.exercise,
    required this.units,
    required this.weightKg,
    required this.reps,
    required this.onDone,
  });
  final int setNo;
  final Exercise? exercise;
  final UnitSystem units;
  final double? weightKg;
  final int reps;
  final Future<void> Function(double? weightKg, int reps) onDone;

  @override
  State<_SetEntry> createState() => _SetEntryState();
}

class _SetEntryState extends State<_SetEntry> {
  final _form = GlobalKey<FormState>();
  late final _weight = TextEditingController(
    text: widget.weightKg == null
        ? ''
        : formatNumber(
            toDisplay(widget.weightKg!, Quantity.mass, widget.units),
          ),
  );
  late int _reps = widget.reps;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  bool get _loaded =>
      widget.exercise != null &&
      widget.exercise!.load != Load.none &&
      widget.exercise!.load != Load.band;

  void _step(int direction) {
    final load = widget.exercise!.load;
    final step = toDisplay(
      loadStep(load, widget.units),
      Quantity.mass,
      widget.units,
    );
    final now = double.tryParse(_weight.text);
    // An empty bar already weighs something.
    final first = load != Load.barbell
        ? step
        : widget.units == UnitSystem.us
        ? 45.0
        : 20.0;
    final next = now == null ? first : now + direction * step;
    _weight.text = next <= 0 ? '' : formatNumber(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final load = widget.exercise?.load;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text('Set ${widget.setNo}', style: theme.textTheme.titleMedium),
            if (_loaded)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  _Step(
                    icon: Icons.remove,
                    label: 'Less weight',
                    onPressed: () => _step(-1),
                  ),
                  Expanded(
                    child: NumberField(
                      key: const Key('set-weight'),
                      controller: _weight,
                      label: load == Load.dumbbells ? 'Weight, each' : 'Weight',
                      unit: unitLabel(Quantity.mass, widget.units),
                      min: 0,
                      max: widget.units == UnitSystem.us ? 2200 : 1000,
                      help: widget.weightKg == null && widget.setNo == 1
                          ? 'Pick one you could lift 2 more times than asked.'
                          : null,
                    ),
                  ),
                  _Step(
                    icon: Icons.add,
                    label: 'More weight',
                    onPressed: () => _step(1),
                  ),
                ],
              ),
            Row(
              spacing: 8,
              children: [
                _Step(
                  icon: Icons.remove,
                  label: 'Fewer reps',
                  onPressed: _reps <= 1 ? null : () => setState(() => _reps--),
                ),
                Expanded(
                  child: Text(
                    '$_reps reps',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                _Step(
                  icon: Icons.add,
                  label: 'More reps',
                  onPressed: _reps >= 200
                      ? null
                      : () => setState(() => _reps++),
                ),
              ],
            ),
            FilledButton(
              onPressed: () {
                if (!_form.currentState!.validate()) return;
                final shown = _loaded ? double.tryParse(_weight.text) : null;
                unawaited(
                  widget.onDone(
                    shown == null || shown == 0
                        ? null
                        : fromDisplay(shown, Quantity.mass, widget.units),
                    _reps,
                  ),
                );
              },
              child: Text('Set ${widget.setNo} done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: label,
    style: IconButton.styleFrom(fixedSize: const Size.square(52)),
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

class _FinishView extends StatefulWidget {
  const _FinishView({required this.player});
  final WorkoutPlayer player;
  @override
  State<_FinishView> createState() => _FinishViewState();
}

class _FinishViewState extends State<_FinishView> {
  String? _rating;

  Future<void> _finish({bool share = false}) async {
    final data = AccountScope.of(context);
    final navigator = Navigator.of(context);
    final id = widget.player.workoutId;
    final log = data.workouts.where((w) => w.id == id).firstOrNull;
    if (!widget.player.hasAnySet) {
      await data.store.deleteWorkout(id);
    } else if (log != null) {
      await endWorkout(
        data.store,
        log,
        endedAt: data.store.now(),
        rating: _rating,
      );
      if (share) {
        final saved = (await data.store.watchWorkouts().first).firstWhere(
          (w) => w.id == id,
        );
        final what = workoutToShare(data, saved, await data.store.setsOf(id));
        await navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => SharePage(what: what)),
        );
        return;
      }
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.player.items;
    final done = items.where((i) => widget.player.doneSets(i) > 0).length;
    if (done == 0) {
      return PageBody(
        children: [
          Text('Nothing done yet', style: theme.textTheme.headlineMedium),
          FilledButton(
            onPressed: () => widget.player.goTo(0),
            child: const Text('Back to the start'),
          ),
          TextButton(
            onPressed: _finish,
            child: const Text('Close without saving'),
          ),
        ],
      );
    }
    return PageBody(
      children: [
        Text('Well done', style: theme.textTheme.headlineMedium),
        Text('You did $done of ${items.length} exercises.'),
        ChoiceField(
          title: 'How did it feel?',
          options: const {
            'easy': 'Easy',
            'right': 'About right',
            'hard': 'Too hard',
          },
          value: _rating,
          onChanged: (v) => setState(() => _rating = v),
        ),
        const Text('Your next weeks get harder or easier with this.'),
        FilledButton(onPressed: _finish, child: const Text('Save workout')),
        TextButton.icon(
          onPressed: () => _finish(share: true),
          icon: const Icon(Icons.share),
          label: const Text('Save and share'),
        ),
        TextButton(
          onPressed: () => widget.player.goTo(items.length - 1),
          child: const Text('Go back'),
        ),
      ],
    );
  }
}
