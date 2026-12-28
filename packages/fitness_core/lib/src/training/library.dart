import 'exercise.dart';
import 'library_mind_body.dart';
import 'library_strength.dart';

/// Everything a plan can use. It ships inside the app, so it works offline.
final exerciseLibrary = <String, Exercise>{
  for (final e in [
    ...strengthExercises,
    ...cardioExercises,
    ...pilatesExercises,
    ...yogaPoses,
    ...taiChiForm,
    taiChiFlow,
    ...warmUpMoves,
    ...stretches,
  ])
    e.id: e,
};

/// Slots with only machine or gym exercises are fine: a plan skips a slot
/// that has nothing suitable.
List<Exercise> exercisesIn(Slot slot) =>
    exerciseLibrary.values.where((e) => e.slot == slot).toList();
