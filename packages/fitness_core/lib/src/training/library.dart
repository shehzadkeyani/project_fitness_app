import 'exercise.dart';
import 'library_mind_body.dart' as built_in;
import 'library_strength.dart' as built_in;

/// The part of the library a session is built from.
enum LibraryPart { strength, cardio, pilates, yoga, taiChi, warmUp, stretch }

LibraryPart partOf(Exercise e) => switch (e.slot) {
  Slot.raise || Slot.loosen => LibraryPart.warmUp,
  Slot.stretch => LibraryPart.stretch,
  _ => switch (e.kind) {
    TrainingKind.strength => LibraryPart.strength,
    TrainingKind.cardio => LibraryPart.cardio,
    TrainingKind.pilates => LibraryPart.pilates,
    TrainingKind.yoga => LibraryPart.yoga,
    TrainingKind.taiChi => LibraryPart.taiChi,
    TrainingKind.mobility => LibraryPart.stretch,
  },
};

/// What ships inside the app, so that it works before the first sync.
final builtInExercises = <String, Exercise>{
  for (final e in [
    ...built_in.strengthExercises,
    ...built_in.cardioExercises,
    ...built_in.pilatesExercises,
    ...built_in.yogaPoses,
    ...built_in.taiChiForm,
    built_in.taiChiFlow,
    ...built_in.warmUpMoves,
    ...built_in.stretches,
  ])
    e.id: e,
};

/// Plans are built around these, so they can change but never be hidden.
const essentialExercises = {'tai-chi-flow', 'standing-breathing'};

Map<String, Exercise> _library = builtInExercises;
Set<String> _hidden = const {};

/// Every known exercise, with published changes. It includes hidden ones, so
/// past workouts keep their names.
Map<String, Exercise> get exerciseLibrary => _library;

/// Puts published content in place of, or next to, what is built in. Calling
/// it again replaces the earlier call.
void publishExercises(
  Iterable<Exercise> changed, {
  Set<String> hidden = const {},
}) {
  // Changed ones keep their place, because sessions follow the library order.
  _library = {...builtInExercises, for (final e in changed) e.id: e};
  _hidden = hidden.difference(essentialExercises);
}

Iterable<Exercise> get _open =>
    _library.values.where((e) => !_hidden.contains(e.id));

/// Exercises that new plans may use from [part], in library order.
List<Exercise> exercisesOf(LibraryPart part) => [
  for (final e in _open)
    if (partOf(e) == part && e.id != built_in.taiChiFlow.id) e,
];

/// Slots with only machine or gym exercises are fine: a plan skips a slot
/// that has nothing suitable.
List<Exercise> exercisesIn(Slot slot) => [
  for (final e in _open)
    if (e.slot == slot) e,
];
