import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import 'sync_api.dart';
import 'sync_engine.dart';

enum PlanPhase { idle, building, needsSubscription, failed }

/// Makes sure this week's plan, and from Friday the next one, is on the
/// device before it is needed.
class PlanSync {
  PlanSync(this._store, this._api, this._sync) {
    _sync.phase.addListener(_synced);
  }

  final LocalStore _store;
  final SyncApi _api;
  final SyncEngine _sync;
  final phase = ValueNotifier(PlanPhase.idle);

  bool _busy = false;
  bool _stopped = false;

  /// Counts requests to plan again, to notice one made during another.
  int _requests = 0;

  /// When each week was last asked for, so a problem cannot cause a loop.
  final _asked = <DateTime, DateTime>{};

  void _synced() {
    if (_sync.phase.value == SyncPhase.idle) unawaited(_check());
  }

  /// Plans the days ahead again, now or as soon as there is a connection.
  Future<void> replan() async {
    _requests++;
    await _store.setReplan(true);
    await retry();
  }

  Future<void> retry() async {
    _asked.clear();
    // Sends the latest answers and workouts first. [_check] runs after it.
    await _sync.syncNow();
  }

  Future<void> _check() async {
    if (_busy || _stopped) return;
    _busy = true;
    try {
      final limits = await _store.watchLimits().first;
      final profile = await _store.fieldsOf(profilesTable, _store.userId);
      if (limits == null ||
          profile.isEmpty ||
          trainingSettingsOf(profile, null) == null) {
        phase.value = PlanPhase.idle;
        return;
      }
      // The server plans from what it has, so unsent edits go first.
      final outbox = await _store.watchOutbox().first;
      if (outbox.any((e) => e.error == null)) return;

      final replan = await _store.watchReplan().first;
      final have = {
        for (final p in await _store.watchPlans().first) p.weekStart,
      };
      final request = _requests;
      final now = _store.now();
      final wanted = [
        for (final week in weeksToPlan(now))
          if ((replan || !have.contains(formatDate(week))) &&
              now.difference(_asked[week] ?? DateTime(2000)).inMinutes.abs() >=
                  1)
            week,
      ];
      if (wanted.isEmpty) {
        if (!replan && phase.value != PlanPhase.failed) {
          phase.value = PlanPhase.idle;
        }
        return;
      }
      phase.value = PlanPhase.building;
      for (final week in wanted) {
        _asked[week] = now;
        await _api.planWeek(
          week: week,
          today: now,
          limits: limits,
          rebuild: replan && have.contains(formatDate(week)),
        );
      }
      if (replan && request == _requests) await _store.setReplan(false);
      phase.value = PlanPhase.idle;
      if (!_stopped) unawaited(_sync.syncNow());
    } on PlanRefused catch (e) {
      phase.value = e.needsSubscription
          ? PlanPhase.needsSubscription
          : PlanPhase.failed;
    } on SyncFailure {
      phase.value = PlanPhase.failed;
    } catch (_) {
      // The account was closed while this was running, or something else
      // unexpected. The next sync tries again.
      phase.value = PlanPhase.failed;
    } finally {
      _busy = false;
    }
  }

  void stop() {
    _stopped = true;
    _sync.phase.removeListener(_synced);
  }
}
