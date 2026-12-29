import '../ids.dart';
import '../schema.dart';
import 'exercise.dart';
import 'web_video.dart';

/// Equipment an exercise can ask for.
const gearOptions = [
  'full_gym',
  'dumbbells',
  'barbell',
  'bands',
  'kettlebell',
  'pull_up_bar',
];

/// Which jobs an exercise of each kind can do in a session.
const slotsOfKind = <TrainingKind, List<Slot>>{
  TrainingKind.strength: [
    Slot.squat,
    Slot.hinge,
    Slot.lunge,
    Slot.glute,
    Slot.legCurl,
    Slot.legExtension,
    Slot.calves,
    Slot.pushFlat,
    Slot.pushUp,
    Slot.pullFlat,
    Slot.pullDown,
    Slot.chest,
    Slot.shoulder,
    Slot.rearShoulder,
    Slot.biceps,
    Slot.triceps,
    Slot.core,
  ],
  TrainingKind.cardio: [Slot.steady],
  TrainingKind.yoga: [
    Slot.settle,
    Slot.wake,
    Slot.standing,
    Slot.balance,
    Slot.floor,
    Slot.backbend,
    Slot.twist,
    Slot.fold,
    Slot.rest,
  ],
  TrainingKind.taiChi: [Slot.form],
  TrainingKind.pilates: [Slot.mat],
  TrainingKind.mobility: [Slot.raise, Slot.loosen, Slot.stretch],
};

final _idPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

Map<String, Object?> exerciseToJson(Exercise e) => {
  'id': e.id,
  'name': e.name,
  'kind': e.kind.wire,
  'slot': e.slot.name,
  'level': e.level,
  'muscles': [for (final m in e.muscles) m.name],
  'strains': e.strains,
  'gear': e.gear,
  'load': e.load.name,
  'seconds': e.seconds,
  'max_reps': e.maxReps,
  'each_side': e.eachSide,
  'cues': e.cues,
  'easier': e.easier,
  'focus': [for (final f in e.focus) f.name],
  'pregnancy_safe': e.pregnancySafe,
  'gentle': e.gentle,
  'picture': e.picture,
  'video': e.video,
  'web_video': e.webVideo?.toJson(),
};

/// Reads an exercise, and throws [InvalidRecord] naming the first field that
/// is missing or makes no sense.
Exercise exerciseFromJson(Object? json) {
  if (json is! Map) throw const InvalidRecord('exercise', 'must be an object');

  Never bad(String field, String message) =>
      throw InvalidRecord(field, message);

  String? text(String field, int max) {
    final value = json[field];
    if (value == null) return null;
    if (value is! String || value.length > max) {
      bad(field, 'must be text of up to $max characters');
    }
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  int? number(String field, int min, int max) {
    final value = json[field];
    if (value == null) return null;
    if (value is! int || value < min || value > max) {
      bad(field, 'must be from $min to $max');
    }
    return value;
  }

  bool flag(String field) {
    final value = json[field];
    if (value is! bool) bad(field, 'must be answered');
    return value;
  }

  T one<T extends Object>(String field, Map<String, T> options) =>
      options[json[field]] ?? bad(field, 'must be chosen');

  List<T> some<T extends Object>(String field, Map<String, T> options) {
    final value = json[field];
    if (value is! List || value.toSet().length != value.length) {
      bad(field, 'must be a list');
    }
    return [
      for (final v in value) options[v] ?? bad(field, 'has an unknown choice'),
    ];
  }

  final id = text('id', 60);
  if (id == null || !_idPattern.hasMatch(id)) {
    bad('id', 'must be small letters, numbers and dashes');
  }
  final kind = one('kind', {for (final k in TrainingKind.values) k.wire: k});
  final slot = one('slot', {for (final s in slotsOfKind[kind]!) s.name: s});
  final cues = json['cues'];
  if (cues is! List ||
      cues.isEmpty ||
      cues.length > 6 ||
      cues.any((c) => c is! String || c.trim().isEmpty || c.length > 200)) {
    bad('cues', 'must be 1 to 6 short instructions');
  }
  final seconds = number('seconds', 5, 3600);
  if (seconds == null && kind != TrainingKind.strength) {
    bad('seconds', 'is needed, because only strength exercises count reps');
  }
  final video = json['video'];
  if (video != null && !isUuid(video)) bad('video', 'is not a video');
  final web = json['web_video'];
  WebVideo? webVideo;
  if (web != null) {
    final url = web is Map ? web['url'] : null;
    final embed = web is Map ? web['embed'] : null;
    webVideo = url is String ? WebVideo.parse(url) : null;
    if (webVideo == null || embed is! bool) {
      bad('web_video', 'needs a web address that starts with https');
    }
    if (embed && !webVideo.canEmbed) {
      bad('web_video', 'can only open as a link');
    }
    webVideo = webVideo.embedded(embed);
  }
  final picture = text('picture', 60);
  if (picture != null && !_idPattern.hasMatch(picture)) {
    bad('picture', 'is not a picture');
  }

  final muscles = some('muscles', {for (final m in Muscle.values) m.name: m});
  if (muscles.isEmpty && kind == TrainingKind.strength) {
    bad('muscles', 'must have at least one');
  }
  return Exercise(
    id,
    text('name', 60) ?? bad('name', 'is needed'),
    kind,
    slot,
    number('level', 1, 3) ?? bad('level', 'is needed'),
    muscles: muscles,
    strains: some('strains', {for (final a in bodyAreas) a: a}),
    gear: some('gear', {for (final g in gearOptions) g: g}),
    load: one('load', {for (final l in Load.values) l.name: l}),
    seconds: seconds,
    maxReps: number('max_reps', 1, 100),
    eachSide: flag('each_side'),
    cues: [for (final c in cues) (c as String).trim()],
    easier: text('easier', 200),
    focus: some('focus', {for (final f in YogaFocus.values) f.name: f}),
    pregnancySafe: flag('pregnancy_safe'),
    gentle: flag('gentle'),
    picture: picture,
    video: video as String?,
    webVideo: webVideo,
  );
}

/// The answers that decide who is offered an exercise. A trainer confirms
/// them before they change what people get.
String safetyOf(Exercise e) => [
  e.kind.wire,
  e.slot.name,
  e.level,
  (e.strains.toList()..sort()).join('+'),
  e.pregnancySafe,
  e.gentle,
].join('/');
