import 'dart:math';

import '../units.dart';
import 'exercise.dart';

/// One logged set.
class SetResult {
  const SetResult({this.weightKg, this.reps, this.seconds});
  final double? weightKg;
  final int? reps;
  final int? seconds;
}

/// All sets of one exercise in one past session.
class PastSets {
  const PastSets({required this.sets, required this.rating});
  final List<SetResult> sets;

  /// easy, right, hard, or null.
  final String? rating;
}

class Suggestion {
  const Suggestion({this.weightKg, this.reps, this.reason});
  final double? weightKg;
  final int? reps;

  /// A few words on why it differs from last time.
  final String? reason;
}

/// The smallest usual change in weight, in kilograms.
double loadStep(Load load, UnitSystem units) => switch (units) {
  UnitSystem.us => 5 * kgPerLb,
  UnitSystem.metric => load == Load.dumbbells || load == Load.single ? 2 : 2.5,
};

/// What to do next time, from the last sessions of the same exercise.
///
/// About 5% more after every set was completed. When one step on the rack
/// would be more than a tenth, an extra rep comes first. The same again after
/// missed reps or one hard session, and 5% less after two hard ones.
Suggestion suggestNext({
  required Exercise exercise,
  required int targetSets,
  required int targetReps,
  required List<PastSets> newestFirst,
  required UnitSystem units,
}) {
  final last = newestFirst.where((s) => s.sets.isNotEmpty).firstOrNull;
  if (last == null) return Suggestion(reps: targetReps);
  final hard = last.rating == 'hard', easy = last.rating == 'easy';
  final before = newestFirst.skip(newestFirst.indexOf(last) + 1).firstOrNull;
  final twiceHard = hard && before?.rating == 'hard';
  final reps = last.sets.map((s) => s.reps ?? 0).reduce(min);
  final allSets = last.sets.length >= targetSets;
  final completed = allSets && reps >= targetReps;

  final weights = [for (final s in last.sets) ?s.weightKg];
  if (exercise.load == Load.none ||
      exercise.load == Load.band ||
      weights.isEmpty) {
    // Nothing to load, so reps go up, to at most half as many again.
    final most = targetReps + targetReps ~/ 2;
    if (completed && !hard && reps < most) {
      return Suggestion(reps: reps + 1, reason: 'One more rep than last time');
    }
    return Suggestion(reps: completed ? min(reps, most) : targetReps);
  }

  final weight = weights.reduce(max);
  final step = loadStep(exercise.load, units);
  if (twiceHard) {
    final less = _round(weight * 0.95, step);
    return Suggestion(
      weightKg: max(less < weight - 1e-6 ? less : weight - step, step),
      reps: targetReps,
      reason: 'Lighter after two hard sessions',
    );
  }
  if (!completed || hard) {
    return Suggestion(weightKg: weight, reps: targetReps);
  }
  final more = max(_round(weight * 1.05, step), weight + step);
  if (more <= weight * 1.1 + 1e-6 || reps >= targetReps + 3) {
    // Easy last time: one step further, while that is still a small change.
    final further = more + step;
    return Suggestion(
      weightKg: easy && further <= weight * 1.1 + 1e-6 ? further : more,
      reps: targetReps,
      reason: 'Heavier, because you completed every set',
    );
  }
  return Suggestion(
    weightKg: weight,
    reps: reps + 1,
    reason: 'One more rep before the next weight',
  );
}

double _round(double kg, double step) => (kg / step).round() * step;
