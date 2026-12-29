import 'web_video.dart';

/// What a session, or one exercise in the library, is.
enum TrainingKind {
  strength('strength', 'Strength'),
  cardio('cardio', 'Cardio'),
  yoga('yoga', 'Yoga'),
  taiChi('tai_chi', 'Tai Chi'),
  pilates('pilates', 'Pilates'),
  mobility('mobility', 'Mobility');

  const TrainingKind(this.wire, this.label);
  final String wire;
  final String label;

  static TrainingKind? fromWire(Object? value) =>
      values.where((k) => k.wire == value).firstOrNull;
}

/// The job an exercise does in a session. Exercises in the same slot can
/// stand in for each other.
enum Slot {
  // Strength
  squat,
  hinge,
  lunge,
  glute,
  legCurl,
  legExtension,
  calves,
  pushFlat,
  pushUp,
  pullFlat,
  pullDown,
  chest,
  shoulder,
  rearShoulder,
  biceps,
  triceps,
  core,
  // Cardio
  steady,
  // Yoga, in the order a session uses them
  settle,
  wake,
  standing,
  balance,
  floor,
  backbend,
  twist,
  fold,
  rest,
  // Tai Chi
  form,
  // Pilates
  mat,
  // Warm-up and cool-down
  raise,
  loosen,
  stretch,
}

enum Muscle {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  core,
  glutes,
  quads,
  hamstrings,
  calves,
  hips,
}

/// Body areas a person can ask us to protect.
const bodyAreas = [
  'neck',
  'shoulders',
  'elbows',
  'wrists',
  'lower_back',
  'hips',
  'knees',
  'ankles',
];

/// How the weight of an exercise is counted.
enum Load { none, barbell, dumbbells, single, machine, band }

enum YogaFocus { strength, flexibility, relaxation }

class Exercise {
  const Exercise(
    this.id,
    this.name,
    this.kind,
    this.slot,
    this.level, {
    required this.cues,
    this.muscles = const [],
    this.strains = const [],
    this.gear = const [],
    this.load = Load.none,
    this.seconds,
    this.maxReps,
    this.eachSide = false,
    this.easier,
    this.focus = const [],
    this.pregnancySafe = false,
    this.gentle = false,
    this.picture,
    this.video,
    this.webVideo,
  });

  const Exercise.strength(
    this.id,
    this.name,
    this.slot,
    this.level, {
    required this.muscles,
    required this.cues,
    this.strains = const [],
    this.gear = const [],
    this.load = Load.none,
    this.seconds,
    this.maxReps,
    this.eachSide = false,
    this.picture,
  }) : kind = TrainingKind.strength,
       easier = null,
       focus = const [],
       pregnancySafe = false,
       gentle = false,
       video = null,
       webVideo = null;

  const Exercise.yoga(
    this.id,
    this.name,
    this.slot,
    this.level, {
    required int this.seconds,
    required this.cues,
    this.muscles = const [],
    this.strains = const [],
    this.eachSide = false,
    this.easier,
    this.focus = const [],
    this.pregnancySafe = false,
    this.gentle = false,
    this.picture,
  }) : kind = TrainingKind.yoga,
       gear = const [],
       load = Load.none,
       maxReps = null,
       video = null,
       webVideo = null;

  /// Stays the same for ever, because plans and logs refer to it.
  final String id;
  final String name;
  final TrainingKind kind;
  final Slot slot;

  /// 1 beginner, 2 intermediate, 3 advanced.
  final int level;
  final List<Muscle> muscles;

  /// Body areas it loads, from [bodyAreas].
  final List<String> strains;

  /// Any one of these is enough. A full gym has all of them. Empty means
  /// nothing is needed.
  final List<String> gear;
  final Load load;

  /// How long to hold or move for, on each side. Null when it counts reps.
  final int? seconds;

  /// A lower limit than usual, for very demanding movements.
  final int? maxReps;
  final bool eachSide;
  final List<String> cues;
  final String? easier;

  /// Kinds of yoga session it suits. Empty means all.
  final List<YogaFocus> focus;
  final bool pregnancySafe;

  /// Suits someone whose doctor limits hard exercise.
  final bool gentle;

  /// Folder name of its pictures, or null when it has none yet.
  final String? picture;

  /// Id of its published video, or null when it has none.
  final String? video;

  /// A video on another website, or null when it has none.
  final WebVideo? webVideo;

  bool get timed => seconds != null;
}
