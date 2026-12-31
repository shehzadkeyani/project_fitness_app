import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import 'sync_api.dart';
import 'sync_engine.dart';

enum PlanPhase { idle, building, needsSubscription, failed }

/// Makes sure this week's workouts and meals, and from Friday the next ones,
/// are on the device before they are needed.
class PlanSync {
  PlanSync(this._store, this._api, this._sync) {
    _sync.phase.addListener(_synced);
  }

  final LocalStore _store;
  final SyncApi _api;
  final SyncEngine _sync;
  final _phases = {
    for (final k in PlanKind.values) k: ValueNotifier(PlanPhase.idle),
  };

  ValueNotifier<PlanPhase> phaseOf(PlanKind kind) => _phases[kind]!;

  bool _busy = false;

  /// A sync finished during a check, so there may be more to plan.
  bool _again = false;
  bool _stopped = false;

  /// Counts requests to plan again, to notice one made during another.
  final _requests = {for (final k in PlanKind.values) k: 0};

  /// When each week was last asked for, so a problem cannot cause a loop.
  final _asked = <(PlanKind, DateTime), DateTime>{};

  void _synced() {
    if (_sync.phase.value == SyncPhase.idle) unawaited(_check());
  }

  /// Plans the days ahead again, now or as soon as there is a connection.
  Future<void> replan(PlanKind kind) async {
    _requests[kind] = _requests[kind]! + 1;
    await _store.setReplan(kind, true);
    await retry();
  }

  Future<void> retry() async {
    _asked.clear();
    // Sends the latest answers and workouts first. [_check] runs after it.
    await _sync.syncNow();
  }

  Future<void> _check() async {
    if (_stopped) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    _again = false;
    try {
      // The server plans from what it has, so unsent edits go first.
      final outbox = await _store.watchOutbox().first;
      if (outbox.any((e) => e.error == null)) return;
      // Workouts first, because training days get more to eat.
      var made = false;
      for (final kind in PlanKind.values) {
        if (await _plan(kind)) made = true;
      }
      if (made && !_stopped) unawaited(_sync.syncNow());
    } catch (_) {
      // The account was closed while this was running.
    } finally {
      _busy = false;
      if (_again) unawaited(_check());
    }
  }

  /// Asks the server for the weeks that are missing. Returns whether it did.
  Future<bool> _plan(PlanKind kind) async {
    final phase = phaseOf(kind);
    try {
      final ask = await _requestFor(kind);
      if (ask == null) {
        phase.value = PlanPhase.idle;
        return false;
      }
      final replan = await _store.watchReplan(kind).first;
      final have = switch (kind) {
        PlanKind.workouts => {
          for (final p in await _store.watchPlans().first) p.weekStart,
        },
        PlanKind.meals => {
          for (final p in await _store.watchMealPlans().first) p.weekStart,
        },
      };
      final request = _requests[kind];
      final now = _store.now();
      final wanted = [
        for (final week in weeksToPlan(now))
          if ((replan || !have.contains(formatDate(week))) &&
              now
                      .difference(_asked[(kind, week)] ?? DateTime(2000))
                      .inMinutes
                      .abs() >=
                  1)
            week,
      ];
      if (wanted.isEmpty) {
        // Asked a moment ago and refused: that answer still stands.
        final done = weeksToPlan(now)
            .every((w) => have.contains(formatDate(w)));
        if (!replan && done) {
          phase.value = PlanPhase.idle;
        }
        return false;
      }
      phase.value = PlanPhase.building;
      for (final week in wanted) {
        _asked[(kind, week)] = now;
        await ask(week, now, replan && have.contains(formatDate(week)));
      }
      if (replan && request == _requests[kind]) {
        await _store.setReplan(kind, false);
      }
      phase.value = PlanPhase.idle;
      return true;
    } on PlanRefused catch (e) {
      phase.value = e.needsSubscription
          ? PlanPhase.needsSubscription
          : PlanPhase.failed;
    } catch (_) {
      // No connection, or something unexpected. The next sync tries again.
      phase.value = PlanPhase.failed;
    }
    return false;
  }

  /// How to ask for a week, or null while the person still has to answer
  /// something first.
  Future<Future<void> Function(DateTime week, DateTime today, bool rebuild)?>
  _requestFor(PlanKind kind) async {
    final profile = await _store.fieldsOf(profilesTable, _store.userId);
    if (profile.isEmpty) return null;
    // On a new device the profile may have arrived a moment ago.
    _store.useTimeZone(profile['time_zone'] as String?);
    final health = await _store.watchLimits().first;
    switch (kind) {
      case PlanKind.workouts:
        if (health == null || trainingSettingsOf(profile, null) == null) {
          return null;
        }
        return (week, today, rebuild) => _api.planWeek(
          week: week,
          today: today,
          limits: health,
          rebuild: rebuild,
        );
      case PlanKind.meals:
        final food = await _store.watchFoodLimits().first;
        final weighed = (await _store.watchMeasurements().first).any(
          (m) => m.kind == MeasurementKind.weight.wire,
        );
        // Pregnancy changes what a safe plan is, so that answer comes first.
        if (food == null ||
            !weighed ||
            (health == null && profile['sex'] == 'female')) {
          return null;
        }
        return (week, today, rebuild) => _api.planMeals(
          week: week,
          today: today,
          limits: food,
          pregnant: health?.pregnant ?? false,
          rebuild: rebuild,
        );
    }
  }

  void stop() {
    _stopped = true;
    _sync.phase.removeListener(_synced);
  }
}
