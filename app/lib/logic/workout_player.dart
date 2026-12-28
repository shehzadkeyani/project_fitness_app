import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import 'training.dart';

enum StageKind { ready, work, rest }

/// One countdown.
class Stage {
  const Stage(this.kind, this.length, this.label);
  final StageKind kind;
  final Duration length;
  final String label;
}

const _readyTime = Duration(seconds: 5);

/// Runs one workout. Every finished set is saved at once, so closing the app
/// or losing the connection never loses more than the set under way.
class WorkoutPlayer extends ChangeNotifier {
  WorkoutPlayer({
    required this._store,
    required this.workoutId,
    required this._items,
    required List<WorkoutSet> done,
  }) {
    for (final s in done) {
      if (s.planItemId != null) _done[(s.planItemId!, s.setNo)] = s;
    }
    // Pick up after the last thing that was done.
    final last = _items.lastIndexWhere((i) => doneSets(i) > 0);
    _index = last < 0
        ? 0
        : isDone(_items[last])
        ? last + 1
        : last;
  }

  final LocalStore _store;
  final String workoutId;

  List<PlanItem> _items;
  List<PlanItem> get items => _items;
  final _done = <(String, int), WorkoutSet>{};
  int _index = 0;

  /// Called when a countdown runs out, for a sound.
  void Function(StageKind kind)? onStageEnd;

  final _queue = <Stage>[];
  DateTime? _endsAt;
  Duration? _pausedWith;
  Timer? _ticker;
  bool _saving = false;
  bool _disposed = false;

  int get index => _index;

  /// Null when everything has been done or skipped.
  PlanItem? get item => _index < _items.length ? _items[_index] : null;
  PlanItem? get nextItem =>
      _index + 1 < _items.length ? _items[_index + 1] : null;

  WorkoutSet? setDone(PlanItem item, int setNo) => _done[(item.id, setNo)];
  int doneSets(PlanItem item) =>
      [for (var n = 1; n <= item.sets; n++) ?setDone(item, n)].length;
  bool isDone(PlanItem item) => doneSets(item) == item.sets;
  bool get hasAnySet => _done.isNotEmpty;

  /// The first set of the current exercise that is still to do.
  int? get nextSet {
    final item = this.item;
    if (item == null) return null;
    for (var n = 1; n <= item.sets; n++) {
      if (setDone(item, n) == null) return n;
    }
    return null;
  }

  Stage? get stage => _queue.firstOrNull;
  bool get paused => _pausedWith != null;
  Duration get left {
    if (stage == null) return Duration.zero;
    final left = _pausedWith ?? _endsAt!.difference(timerNow());
    return left.isNegative ? Duration.zero : left;
  }

  /// Takes over swaps made while the workout is open.
  void updateItems(List<PlanItem> items) {
    if (items.isEmpty || listEquals(items, _items)) return;
    final before = item;
    _items = items;
    final at = items.indexWhere((i) => i.id == before?.id);
    if (at >= 0) {
      _index = at;
      if (items[at].exerciseId != before!.exerciseId) _stop();
    } else if (_index > items.length) {
      _index = items.length;
    }
  }

  // Moving around

  void goTo(int index) {
    _stop();
    _index = index.clamp(0, _items.length);
    notifyListeners();
  }

  void skipExercise() => goTo(_index + 1);

  /// Leaves the rest of the warm-up or cool-down out.
  void skipBlock() {
    final block = item?.block;
    var next = _index;
    while (next < _items.length && _items[next].block == block) {
      next++;
    }
    goTo(next);
  }

  // Countdowns

  void startHold() => _run(_holdStages(withReady: true));

  List<Stage> _holdStages({required bool withReady}) {
    final item = this.item!;
    final length = Duration(seconds: item.seconds!);
    final sides = exerciseOf(item)?.eachSide ?? false;
    return [
      if (withReady) const Stage(StageKind.ready, _readyTime, 'Get ready'),
      Stage(StageKind.work, length, sides ? 'First side' : ''),
      if (sides) ...[
        const Stage(StageKind.ready, _readyTime, 'Switch sides'),
        Stage(StageKind.work, length, 'Second side'),
      ],
    ];
  }

  void _run(List<Stage> stages) {
    _queue
      ..clear()
      ..addAll(stages);
    _pausedWith = null;
    _begin();
  }

  void _begin() {
    if (_queue.isEmpty) {
      _stop();
    } else {
      // The end is a time of day, so a locked phone or a hidden window does
      // not slow the countdown.
      _endsAt = timerNow().add(_queue.first.length);
      _ticker ??= Timer.periodic(
        const Duration(milliseconds: 200),
        (_) => _tick(),
      );
    }
    notifyListeners();
  }

  void _tick() {
    if (stage == null || paused) return;
    if (left > Duration.zero) {
      notifyListeners();
      return;
    }
    onStageEnd?.call(stage!.kind);
    unawaited(_endStage(item?.seconds));
  }

  void pause() {
    if (stage == null || paused) return;
    _pausedWith = left;
    notifyListeners();
  }

  void resume() {
    if (!paused) return;
    _endsAt = timerNow().add(_pausedWith!);
    _pausedWith = null;
    notifyListeners();
  }

  void addRest() {
    if (stage?.kind != StageKind.rest) return;
    if (paused) {
      _pausedWith = _pausedWith! + const Duration(seconds: 15);
    } else {
      _endsAt = _endsAt!.add(const Duration(seconds: 15));
    }
    notifyListeners();
  }

  /// Ends the countdown now. A hold counts for as long as it lasted.
  Future<void> endStageEarly() async {
    if (stage == null) return;
    final held = stage!.length - left;
    await _endStage(held.inSeconds);
  }

  int _firstSide = 0;

  Future<void> _endStage(int? held) async {
    final ended = _queue.removeAt(0);
    _pausedWith = null;
    if (ended.kind != StageKind.work) return _begin();
    if (_queue.isNotEmpty) {
      _firstSide = held ?? 0;
      return _begin();
    }
    // With two sides, what counts is the time for each.
    final both = ended.label == 'Second side';
    final seconds = both ? (_firstSide + (held ?? 0)) ~/ 2 : held;
    _stop();
    if ((seconds ?? 0) > 0) await completeSet(seconds: seconds);
  }

  void _stop() {
    _queue.clear();
    _endsAt = null;
    _pausedWith = null;
    _ticker?.cancel();
    _ticker = null;
  }

  // Sets

  /// Saves the next set and moves on: a rest, the next set or the next
  /// exercise.
  Future<void> completeSet({double? weightKg, int? reps, int? seconds}) async {
    final item = this.item, setNo = nextSet;
    if (item == null || setNo == null || _saving) return;
    _saving = true;
    try {
      final doneAt = formatInstant(_store.now());
      final id = await _store.save(workoutSetsTable, {
        'workout_log_id': workoutId,
        'plan_item_id': item.id,
        'exercise_id': item.exerciseId,
        'set_no': setNo,
        'weight_kg': weightKg,
        'reps': reps,
        'seconds': seconds,
        'done_at': doneAt,
      });
      _done[(item.id, setNo)] = WorkoutSet(
        id: id,
        editedAt: doneAt,
        rev: 0,
        workoutLogId: workoutId,
        planItemId: item.id,
        exerciseId: item.exerciseId,
        setNo: setNo,
        weightKg: weightKg,
        reps: reps,
        seconds: seconds,
        doneAt: doneAt,
      );
    } finally {
      _saving = false;
    }
    if (_disposed || this.item?.id != item.id) return;
    _advance(item);
  }

  void _advance(PlanItem item) {
    final more = nextSet != null;
    final last = _index == _items.length - 1;
    if (!more) _index++;
    final next = this.item;
    final rest = item.restSeconds > 0 && !last
        ? Stage(
            StageKind.rest,
            Duration(seconds: item.restSeconds),
            more ? 'Rest' : 'Rest, then ${exerciseName(next!.exerciseId)}',
          )
        : null;
    // Holds follow each other by themselves. After lifting, the person says
    // when they are ready.
    final flows = item.seconds != null && next?.seconds != null;
    _run([
      ?rest,
      if (flows && nextSet != null) ..._holdStages(withReady: rest == null),
    ]);
  }

  /// Takes back a set that was marked done by mistake.
  Future<void> undoSet(PlanItem item, int setNo) async {
    final set = _done.remove((item.id, setNo));
    if (set == null) return;
    _stop();
    _index = _items.indexWhere((i) => i.id == item.id);
    notifyListeners();
    await _store.delete(workoutSetsTable, set.id);
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stop();
    super.dispose();
  }
}
