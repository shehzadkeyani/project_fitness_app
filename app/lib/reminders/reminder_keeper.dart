import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';

import '../logic/insights.dart';
import '../ui/account_data.dart';
import 'notifier.dart';
import 'reminders.dart';

/// Sets the reminders again whenever something they depend on has changed.
class ReminderKeeper {
  ReminderKeeper(this._data, this._notifier) {
    _data.addListener(_changed);
  }
  final AccountData _data;
  final Notifier _notifier;
  Timer? _timer;
  List<Reminder>? _set;

  void _changed() {
    if (!_data.isReady) return;
    _timer?.cancel();
    // Records arrive many at a time during a sync.
    _timer = Timer(const Duration(seconds: 2), () => unawaited(_apply()));
  }

  Future<void> _apply() async {
    final ahead = remindersAhead(
      _data.reminders,
      now: _data.store.now(),
      sessions: _data.sessions,
      workouts: _data.workouts,
      foodLogs: _data.foodLogs,
      weighed: latestOf(_data.measurements, MeasurementKind.weight),
      measured: latestTape(_data.measurements),
    );
    if (listEquals(ahead, _set)) return;
    try {
      await _notifier.replaceAll(ahead);
      _set = ahead;
    } catch (_) {
      // Tried again at the next change.
    }
  }

  void stop() {
    _timer?.cancel();
    _data.removeListener(_changed);
  }
}
