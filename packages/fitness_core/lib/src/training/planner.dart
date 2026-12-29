import 'dart:math';

import 'exercise.dart';
import 'gym_program.dart';
import 'library.dart';
import 'limits.dart';

/// Raise when the rules change, so an old plan can always be explained.
const planRulesVersion = 2;

/// The training answers from a profile, with sensible values for anything
/// that was skipped.
class TrainingSettings {
  TrainingSettings({
    required this.goal,
    required Iterable<String> styles,
    required this.days,
    required this.minutes,
    required this.level,
    required Iterable<String> gear,
    GymProgram? program,
  }) : styles = styles.toSet(),
       gear = gear.toSet(),
       // Only gym training follows a program.
       program = styles.contains('gym') ? program : null;

  /// Returns null until the person has said what they like and how often.
  static TrainingSettings? from({
    required String? goal,
    required List<String>? styles,
    required int? planDays,
    required int? minutes,
    required String? level,
    required List<String>? equipment,
    required String? gymProgram,
  }) {
    if (styles == null || styles.isEmpty || planDays == null) return null;
    return TrainingSettings(
      goal: goal ?? 'stay_fit',
      styles: styles,
      days: planDays,
      minutes: minutes ?? 30,
      level: switch (level) {
        'advanced' => 3,
        'intermediate' => 2,
        _ => 1,
      },
      // Someone who picks gym without listing equipment trains in a gym.
      gear: equipment ?? [if (styles.contains('gym')) 'full_gym'],
      program: GymProgram.fromWire(gymProgram),
    );
  }

  final String goal;
  final Set<String> styles;
  final int days;
  final int minutes;
  final int level;
  final Set<String> gear;

  /// Null lets the number of strength days decide.
  final GymProgram? program;

  /// Changes whenever an answer that shapes the plan changes.
  String get fingerprint => [
    'v$planRulesVersion',
    goal,
    (styles.toList()..sort()).join('+'),
    days,
    minutes,
    level,
    (gear.toList()..sort()).join('+'),
    // Left out when there is none, so plans from before still match.
    ?program?.wire,
  ].join('/');
}

/// Reads the settings from a profile record as it is stored and synced.
TrainingSettings? trainingSettingsOf(
  Map<String, Object?>? profile,
  String? goal,
) => profile == null
    ? null
    : TrainingSettings.from(
        goal: goal,
        styles: profile['styles'] as List<String>?,
        planDays: profile['plan_days'] as int?,
        minutes: profile['session_minutes'] as int?,
        level: profile['level'] as String?,
        equipment: profile['equipment'] as List<String>?,
        gymProgram: profile['gym_program'] as String?,
      );

/// What earlier weeks say about how to go on.
class History {
  const History({this.steps = const {}, this.swaps = const {}});

  /// How far each kind has progressed, in good weeks. See [progressSteps].
  final Map<TrainingKind, int> steps;

  /// Exercises the person replaced, and with what.
  final Map<String, String> swaps;
}

class PlannedItem {
  const PlannedItem(
    this.exercise, {
    required this.block,
    required this.sets,
    this.reps,
    this.seconds,
    this.rest = 0,
    this.swappedFrom,
  });
  final Exercise exercise;

  /// warm_up, main or cool_down.
  final String block;
  final int sets;
  final int? reps;

  /// For each side, when the exercise has sides.
  final int? seconds;

  /// Seconds between sets.
  final int rest;
  final String? swappedFrom;

  int get workSeconds =>
      sets * (seconds ?? reps! * 4) * (exercise.eachSide ? 2 : 1) +
      (sets - 1) * rest;
}

class PlannedSession {
  const PlannedSession({
    required this.day,
    required this.kind,
    required this.title,
    required this.minutes,
    required this.items,
  });
  final DateTime day;
  final TrainingKind kind;
  final String title;
  final int minutes;
  final List<PlannedItem> items;
}

/// The Monday of the week that [day] is in, as UTC midnight.
DateTime weekStart(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day - (day.weekday - 1));

/// Which week's plan is wanted on [today]: this one, and from Friday the next.
List<DateTime> weeksToPlan(DateTime today) => [
  weekStart(today),
  if (today.weekday >= DateTime.friday)
    weekStart(today).add(const Duration(days: 7)),
];

/// Builds the training sessions for the week starting on Monday [week], on
/// days from [from] onward. The same input always gives the same plan.
///
/// [done] is the kinds of session already done this week, when the rest of a
/// week is planned again. [doneTitles] is what they were called, so that a gym
/// program goes on with the parts that are left.
List<PlannedSession> planWeek({
  required DateTime week,
  required TrainingSettings settings,
  HealthLimits limits = const HealthLimits(),
  History history = const History(),
  DateTime? from,
  List<TrainingKind> done = const [],
  List<String> doneTitles = const [],
}) {
  final first = from == null || from.isBefore(week)
      ? 0
      : DateTime.utc(from.year, from.month, from.day).difference(week).inDays;
  final open = [for (var d = first; d < 7; d++) d];
  if (open.isEmpty) return const [];

  final kinds = _kindsFor(settings, limits);
  final splits = _splitsLeft(week, settings.program, kinds, doneTitles);
  for (final kind in done) {
    if (!kinds.remove(kind) && kinds.isNotEmpty) kinds.removeLast();
  }
  // In a week that is already under way, keep the same pace, not the same
  // total squeezed into fewer days.
  final count = first == 0
      ? kinds.length
      : min(kinds.length, max(1, (settings.days * open.length / 7).round()));
  if (count == 0) return const [];
  kinds.removeRange(count, kinds.length);

  final builder = _SessionBuilder(week, settings, limits, history);
  final drafts = builder.sessions(kinds, splits);
  final days = _spread(open, drafts.length);
  final order = _arrange(drafts, days, inOrder: splits != null);
  return [
    for (var i = 0; i < days.length; i++)
      drafts[order[i]].on(week.add(Duration(days: days[i]))),
  ];
}

// Which kinds of session -----------------------------------------------------

enum _Need { strength, cardio, mobility }

const _s = _Need.strength, _c = _Need.cardio, _m = _Need.mobility;

/// What each further training day adds, following the goal table in the spec.
const _needs = <String, List<_Need>>{
  'lose_fat': [_s, _c, _s, _c, _m, _c, _s],
  'build_muscle': [_s, _s, _s, _c, _s, _m, _s],
  'tone_up': [_s, _c, _s, _m, _s, _c, _m],
  'get_stronger': [_s, _s, _s, _c, _m, _s, _m],
  'flexibility': [_m, _s, _m, _c, _m, _m, _s],
  'stay_fit': [_s, _m, _c, _s, _c, _m, _m],
};

const _kindOfStyle = {
  'gym': TrainingKind.strength,
  'home': TrainingKind.strength,
  'yoga': TrainingKind.yoga,
  'tai_chi': TrainingKind.taiChi,
  'pilates': TrainingKind.pilates,
  'cardio': TrainingKind.cardio,
};

List<TrainingKind> _kindsFor(TrainingSettings settings, HealthLimits limits) {
  final needs = _needs[settings.goal] ?? _needs['stay_fit']!;
  if (limits.pregnant) {
    // Pregnancy-safe yoga and walking only.
    return [
      for (var i = 0; i < settings.days; i++)
        i.isEven ? TrainingKind.yoga : TrainingKind.cardio,
    ];
  }
  final chosen = {for (final style in settings.styles) ?_kindOfStyle[style]};
  final trainsWeights = chosen.contains(TrainingKind.strength);
  // "Other" on its own: a bit of everything.
  final open = chosen.isEmpty;
  final gentle = limits.takeItEasy;

  final calm = [
    for (final k in [
      TrainingKind.yoga,
      TrainingKind.taiChi,
      TrainingKind.pilates,
    ])
      if (chosen.contains(k) && !(gentle && k == TrainingKind.pilates)) k,
  ];
  var turn = 0;
  TrainingKind nextCalm() => calm[turn++ % calm.length];

  TrainingKind pick(_Need need) {
    switch (need) {
      case _Need.strength:
        if ((trainsWeights || open) && !gentle) return TrainingKind.strength;
        if (calm.isNotEmpty) return nextCalm();
        // Someone who only wants cardio gets cardio.
        return gentle || chosen.contains(TrainingKind.cardio)
            ? TrainingKind.cardio
            : TrainingKind.strength;
      case _Need.cardio:
        if (calm.isEmpty ||
            chosen.contains(TrainingKind.cardio) ||
            trainsWeights) {
          return TrainingKind.cardio;
        }
        return nextCalm();
      case _Need.mobility:
        if (calm.isNotEmpty) return nextCalm();
        return TrainingKind.mobility;
    }
  }

  final kinds = [for (final need in needs.take(settings.days)) pick(need)];

  // Everything the person chose gets at least one day, if there is room.
  final missing = [
    for (final k in chosen)
      if (!kinds.contains(k) &&
          !(gentle &&
              (k == TrainingKind.strength || k == TrainingKind.pilates)))
        k,
  ];
  for (final kind in missing) {
    int count(TrainingKind k) => kinds.where((x) => x == k).length;
    // Give up a kind nobody asked for first, then the most frequent one.
    var spare = kinds.lastIndexWhere(
      (k) => !chosen.contains(k) && chosen.isNotEmpty,
    );
    if (spare < 0) {
      final most = kinds.reduce((a, b) => count(b) > count(a) ? b : a);
      if (count(most) < 2) break;
      spare = kinds.lastIndexOf(most);
    }
    kinds[spare] = kind;
  }
  if (settings.program != null && !gentle) {
    _makeRoomForProgram(kinds, chosen, settings);
  }
  return kinds;
}

/// Gives a chosen gym program enough days to train the whole body in a week,
/// or twice when the goal is muscle or strength and there are days for it.
/// Everything else the person chose keeps a day.
void _makeRoomForProgram(
  List<TrainingKind> kinds,
  Set<TrainingKind> chosen,
  TrainingSettings settings,
) {
  final heavy = const {'build_muscle', 'get_stronger'}.contains(settings.goal);
  final wanted = heavy && settings.days >= GymProgram.round * 2
      ? GymProgram.round * 2
      : GymProgram.round;
  int count(TrainingKind k) => kinds.where((x) => x == k).length;
  while (count(TrainingKind.strength) < wanted) {
    var spare = kinds.lastIndexWhere((k) => !chosen.contains(k));
    if (spare < 0) {
      spare = kinds.lastIndexWhere(
        (k) => k != TrainingKind.strength && count(k) > 1,
      );
    }
    if (spare < 0) return;
    kinds[spare] = TrainingKind.strength;
  }
}

// Which days -----------------------------------------------------------------

/// Picks [count] of the [open] weekdays, as evenly spread as possible.
List<int> _spread(List<int> open, int count) {
  if (count >= open.length) return open;
  List<int>? best;
  var bestScore = double.infinity;
  for (var mask = 0; mask < 1 << open.length; mask++) {
    final days = [
      for (var i = 0; i < open.length; i++)
        if (mask & (1 << i) != 0) open[i],
    ];
    if (days.length != count) continue;
    var score = days.first * 0.001 + _longestRun(days) * 0.1;
    for (var i = 0; i < days.length; i++) {
      final gap = i + 1 < days.length
          ? days[i + 1] - days[i]
          : days.first + 7 - days.last;
      score += 1 / (gap * gap);
    }
    if (score < bestScore - 1e-9) {
      bestScore = score;
      best = days;
    }
  }
  return best!;
}

int _longestRun(List<int> days) {
  var longest = 0;
  for (final start in days) {
    var run = 1;
    while (run < days.length && days.contains((start + run) % 7)) {
      run++;
    }
    longest = max(longest, run);
  }
  return longest;
}

/// Chooses which session goes on which day so that hard sessions for the same
/// muscles are not on days next to each other. Returns session numbers.
///
/// With [inOrder], strength sessions stay in the order they were listed in,
/// because that is how a person knows their gym program.
List<int> _arrange(
  List<_Draft> drafts,
  List<int> days, {
  required bool inOrder,
}) {
  var best = <int>[];
  var bestCost = double.infinity;

  double clash(int a, int b) {
    final x = drafts[a], y = drafts[b];
    final shared = x.hard.intersection(y.hard).length;
    return shared * 10.0 + (x.kind == y.kind ? 1 : 0);
  }

  void place(List<int> order, Set<int> left, double cost) {
    if (cost >= bestCost - 1e-9) return;
    if (left.isEmpty) {
      best = [...order];
      bestCost = cost;
      return;
    }
    for (final next in left) {
      if (inOrder &&
          drafts[next].kind == TrainingKind.strength &&
          left.any(
            (l) => l < next && drafts[l].kind == TrainingKind.strength,
          )) {
        continue;
      }
      final i = order.length;
      var added = i > 0 && days[i] - days[i - 1] == 1
          ? clash(order.last, next)
          : 0.0;
      // Sunday runs into next Monday.
      if (left.length == 1 && days.last - days.first == 6 && i > 0) {
        added += clash(next, order.first);
      }
      // Otherwise keep the order they were listed in.
      added += (next - i).abs() * 0.01;
      place([...order, next], {...left}..remove(next), cost + added);
    }
  }

  place([], {for (var i = 0; i < drafts.length; i++) i}, 0);
  return best;
}

// What is in a session -------------------------------------------------------

class _Draft {
  const _Draft(this.kind, this.title, this.items, {this.hard = const {}});
  final TrainingKind kind;
  final String title;
  final List<PlannedItem> items;

  /// Muscles that need a day off afterwards.
  final Set<Muscle> hard;

  PlannedSession on(DateTime day) => PlannedSession(
    day: day,
    kind: kind,
    title: title,
    minutes: minutesOf(items),
    items: items,
  );
}

/// Puts a warm-up before [main] and a cool-down after it, chosen for the
/// muscles it uses. Yoga and Tai Chi warm up by themselves.
List<PlannedItem> aroundWorkout(
  List<PlannedItem> main, {
  required int level,
  HealthLimits limits = const HealthLimits(),
}) {
  const own = {TrainingKind.yoga, TrainingKind.taiChi, TrainingKind.mobility};
  if (main.isEmpty || main.every((i) => own.contains(i.exercise.kind))) {
    return main;
  }
  final builder = _SessionBuilder(
    DateTime.utc(2024),
    TrainingSettings(
      goal: 'stay_fit',
      styles: const [],
      days: 1,
      minutes: minutesOf(main) + 10,
      level: level,
      gear: const [],
    ),
    limits,
    const History(),
  );
  return builder._wrap(main, _SessionBuilder._musclesOf(main));
}

/// How long [items] take, with time to change from one to the next.
int minutesOf(List<PlannedItem> items) {
  var seconds = 0;
  for (final i in items) {
    seconds += i.workSeconds + _changeover(i.exercise);
  }
  return (seconds / 60).round();
}

int _changeover(Exercise e) => e.kind == TrainingKind.strength ? 45 : 5;

class _Split {
  const _Split(this.title, this.slots, {this.second = const {}});
  final String title;

  /// The most important first. Later ones are dropped when time is short.
  final List<Slot> slots;

  /// The slots of the second body part, which is trained after the first. They
  /// are listed among the others, so that a short session has both parts.
  final Set<Slot> second;
}

const _fullBody = [
  _Split('Full body A', [
    Slot.squat,
    Slot.pushFlat,
    Slot.pullFlat,
    Slot.core,
    Slot.legCurl,
    Slot.shoulder,
    Slot.biceps,
    Slot.calves,
  ]),
  _Split('Full body B', [
    Slot.hinge,
    Slot.pushUp,
    Slot.pullDown,
    Slot.lunge,
    Slot.core,
    Slot.triceps,
    Slot.rearShoulder,
    Slot.calves,
  ]),
  _Split('Full body C', [
    Slot.lunge,
    Slot.pushFlat,
    Slot.pullFlat,
    Slot.glute,
    Slot.core,
    Slot.shoulder,
    Slot.triceps,
    Slot.biceps,
  ]),
];
const _upperA = _Split('Upper body A', [
  Slot.pushFlat,
  Slot.pullFlat,
  Slot.pushUp,
  Slot.pullDown,
  Slot.triceps,
  Slot.biceps,
  Slot.rearShoulder,
  Slot.chest,
]);
const _upperB = _Split('Upper body B', [
  Slot.pullDown,
  Slot.pushUp,
  Slot.pullFlat,
  Slot.pushFlat,
  Slot.shoulder,
  Slot.biceps,
  Slot.triceps,
  Slot.rearShoulder,
]);
const _lowerA = _Split('Lower body A', [
  Slot.squat,
  Slot.hinge,
  Slot.lunge,
  Slot.core,
  Slot.legCurl,
  Slot.calves,
  Slot.glute,
]);
const _lowerB = _Split('Lower body B', [
  Slot.hinge,
  Slot.squat,
  Slot.glute,
  Slot.core,
  Slot.legExtension,
  Slot.calves,
  Slot.lunge,
]);
const _push = _Split('Push', [
  Slot.pushFlat,
  Slot.pushUp,
  Slot.chest,
  Slot.shoulder,
  Slot.triceps,
  Slot.core,
]);
const _pull = _Split('Pull', [
  Slot.pullDown,
  Slot.pullFlat,
  Slot.rearShoulder,
  Slot.biceps,
  Slot.core,
]);
const _legs = _Split('Legs', [
  Slot.squat,
  Slot.hinge,
  Slot.lunge,
  Slot.legCurl,
  Slot.calves,
  Slot.core,
]);

const _chestTriceps = _Split(
  'Chest and triceps',
  [
    Slot.pushFlat,
    Slot.triceps,
    Slot.chest,
    Slot.pushFlat,
    Slot.triceps,
    Slot.chest,
    Slot.core,
  ],
  second: {Slot.triceps},
);
const _backBiceps = _Split(
  'Back and biceps',
  [
    Slot.pullDown,
    Slot.biceps,
    Slot.pullFlat,
    Slot.pullDown,
    Slot.biceps,
    Slot.pullFlat,
    Slot.core,
  ],
  second: {Slot.biceps},
);
const _legsShoulders = _Split(
  'Legs and shoulders',
  [
    Slot.squat,
    Slot.pushUp,
    Slot.hinge,
    Slot.shoulder,
    Slot.lunge,
    Slot.rearShoulder,
    Slot.legCurl,
    Slot.calves,
  ],
  second: {Slot.pushUp, Slot.shoulder, Slot.rearShoulder},
);

const _programs = {
  GymProgram.doubleBodyPart: [_chestTriceps, _backBiceps, _legsShoulders],
  GymProgram.pushPullLegs: [_push, _pull, _legs],
};

/// The parts of [program] still to train this week, or null without one.
///
/// When a week has no room for whole rounds, the next week goes on where this
/// one ends, so no part is always left out.
List<_Split>? _splitsLeft(
  DateTime week,
  GymProgram? program,
  List<TrainingKind> kinds,
  List<String> doneTitles,
) {
  if (program == null) return null;
  final round = _programs[program]!;
  final count = kinds.where((k) => k == TrainingKind.strength).length;
  final weeks = week.difference(DateTime.utc(2024)).inDays ~/ 7;
  final left = [
    for (var i = 0; i < count; i++) round[(weeks * count + i) % round.length],
  ];
  for (final title in doneTitles) {
    final at = left.indexWhere((s) => s.title == title);
    if (at >= 0) left.removeAt(at);
  }
  return left;
}

List<_Split> _splitsFor(int days) => switch (days) {
  <= 3 => _fullBody.take(days).toList(),
  4 => const [_upperA, _lowerA, _upperB, _lowerB],
  5 => const [_push, _pull, _legs, _upperB, _lowerB],
  6 => const [_push, _pull, _legs, _push, _pull, _legs],
  _ => const [_push, _pull, _legs, _push, _pull, _legs, _upperA],
};

const _mainLifts = {
  Slot.squat,
  Slot.hinge,
  Slot.pushFlat,
  Slot.pushUp,
  Slot.pullFlat,
  Slot.pullDown,
};

class _SessionBuilder {
  _SessionBuilder(this.week, this.settings, this.limits, this.history)
    : suits = Suitability(
        level: settings.level,
        gear: settings.gear,
        limits: limits,
      );

  final DateTime week;
  final TrainingSettings settings;
  final HealthLimits limits;
  final History history;
  final Suitability suits;

  /// The same exercises stay for 4 weeks, so there is time to get better at
  /// them, and then some change.
  late final int block = week.difference(DateTime.utc(2024)).inDays ~/ 28;

  int get _warmUpSeconds => settings.minutes <= 20 ? 180 : 300;
  int get _coolDownSeconds => settings.minutes <= 20 ? 120 : 240;
  int get _mainSeconds =>
      settings.minutes * 60 - _warmUpSeconds - _coolDownSeconds;

  int _step(TrainingKind kind) => history.steps[kind] ?? 0;

  /// [program] is the parts of the chosen gym program to train, if there is one.
  List<_Draft> sessions(List<TrainingKind> kinds, List<_Split>? program) {
    int total(TrainingKind k) => kinds.where((x) => x == k).length;
    final splits = program ?? _splitsFor(total(TrainingKind.strength));
    final seen = <TrainingKind, int>{};
    final usedThisWeek = <String>{};
    final drafts = <_Draft>[];
    for (final kind in kinds) {
      final n = seen.update(kind, (v) => v + 1, ifAbsent: () => 0);
      final draft = switch (kind) {
        TrainingKind.strength => _strength(splits[n], usedThisWeek),
        TrainingKind.cardio => _cardio(n),
        TrainingKind.yoga => _yoga(n),
        TrainingKind.taiChi => _taiChi(),
        TrainingKind.pilates => _pilates(),
        TrainingKind.mobility => _mobility(),
      };
      // When injuries rule out nearly everything, an easier kind steps in.
      drafts.add(draft ?? _yogaOrMobility(n));
    }
    return drafts;
  }

  _Draft _yogaOrMobility(int n) =>
      settings.styles.contains('yoga') || limits.pregnant
      ? _yoga(n)
      : _mobility();

  /// Applies a swap the person made before, if it still suits them.
  (Exercise, String?) _swapped(Exercise e) {
    final other = exerciseLibrary[history.swaps[e.id]];
    return other != null && other.slot == e.slot && suits.allows(other)
        ? (other, e.id)
        : (e, null);
  }

  // Strength

  _Draft? _strength(_Split split, Set<String> usedThisWeek) {
    final items = <PlannedItem>[];
    final used = <String>{};
    var left = _mainSeconds;
    for (final slot in split.slots) {
      final picked = _pickStrength(slot, used, usedThisWeek);
      if (picked == null) continue;
      final (exercise, from) = _swapped(picked);
      if (!used.add(exercise.id)) continue;
      var item = _dose(exercise, from);
      int time() => item.workSeconds + _changeover(exercise);
      // The first two exercises share a short session between them.
      final room = items.isEmpty ? left / 2 : left;
      while (time() > room && item.sets > 2) {
        item = _dose(exercise, from, sets: item.sets - 1);
      }
      if (time() > left && items.length >= 2) break;
      items.add(item);
      usedThisWeek.add(exercise.id);
      left -= time();
    }
    if (items.length < 2) return null;
    // Time to spare goes into another set, for the main lifts first.
    final most = min(settings.level + 2, 5);
    for (var i = 0; i < items.length; i++) {
      final more = _dose(
        items[i].exercise,
        items[i].swappedFrom,
        sets: items[i].sets + 1,
      );
      final extra = more.workSeconds - items[i].workSeconds;
      if (more.sets > most || extra > left) continue;
      items[i] = more;
      left -= extra;
    }
    if (split.second.isNotEmpty) {
      int part(PlannedItem i) => switch (i.exercise.slot) {
        Slot.core => 2,
        final slot when split.second.contains(slot) => 1,
        _ => 0,
      };
      final parts = [
        for (var p = 0; p < 3; p++) ...items.where((i) => part(i) == p),
      ];
      items.setAll(0, parts);
    }
    final muscles = _musclesOf(items);
    return _Draft(
      TrainingKind.strength,
      split.title,
      _wrap(items, muscles),
      hard: {
        for (final i in items)
          if (i.exercise.slot != Slot.core) i.exercise.muscles.first,
      },
    );
  }

  Exercise? _pickStrength(Slot slot, Set<String> used, Set<String> week) {
    final options = exercisesIn(slot)
        .where((e) => suits.allows(e) && !used.contains(e.id))
        .toList();
    if (options.isEmpty) return null;
    // Something that can get heavier beats a band, which beats body weight.
    int tier(Exercise e) => switch (e.load) {
      Load.band => 1,
      Load.none when e.gear.isEmpty => 2,
      Load.none when e.level == 1 => 1,
      _ => 0,
    };
    var best = options.map(tier).reduce(min);
    if (slot == Slot.core) best = 2;
    var pool = options.where((e) => tier(e) <= best).toList();
    if (settings.goal == 'get_stronger' && _mainLifts.contains(slot)) {
      final bars = pool.where((e) => e.load == Load.barbell).toList();
      if (bars.isNotEmpty) pool = bars;
    }
    final fresh = pool.where((e) => !week.contains(e.id)).toList();
    if (fresh.isNotEmpty) pool = fresh;
    return pool[block % min(pool.length, 3)];
  }

  PlannedItem _dose(Exercise e, String? from, {int? sets}) {
    final main = _mainLifts.contains(e.slot);
    final goal = settings.goal;
    final beginner = settings.level == 1;
    final (reps, rest) = switch (goal) {
      'get_stronger' when main && e.load == Load.barbell => (
        beginner ? 6 : 5,
        150,
      ),
      'get_stronger' => (main ? 6 : 10, main ? 120 : 75),
      'build_muscle' => (main ? 8 : 12, main ? 90 : 60),
      _ => (main ? 10 : 12, 60),
    };
    return PlannedItem(
      e,
      block: 'main',
      sets: sets ?? (settings.level + 1).clamp(2, 4),
      reps: e.timed
          ? null
          : min(
              e.load == Load.none ? max(reps, 8) : reps,
              e.maxReps ?? reps + 8,
            ),
      seconds: e.timed ? _hold(e, _step(TrainingKind.strength), 5, 2.0) : null,
      rest: e.timed ? 45 : rest,
      swappedFrom: from,
    );
  }

  /// A hold that grows by [add] seconds a step, up to [most] times its start.
  static int _hold(Exercise e, int steps, int add, double most) =>
      min(e.seconds! + steps * add, (e.seconds! * most).round());

  // Cardio

  _Draft? _cardio(int n) {
    // Next to heavy training, cardio stays light and short.
    final light = const {
      'build_muscle',
      'get_stronger',
    }.contains(settings.goal);
    final full = light ? min(_mainSeconds, 1800) : _mainSeconds;
    final options = exercisesOf(LibraryPart.cardio)
        .where(suits.allows)
        .where((e) => e.id != 'rowing-machine' || full <= 1500)
        .toList();
    if (options.isEmpty) return null;
    // Runners run. Others alternate between what is available.
    final run = options.where((e) => e.id == 'easy-run').firstOrNull;
    final base = settings.styles.contains('cardio') && run != null && n.isEven
        ? run
        : options[(block + n) % options.length];
    final (exercise, from) = _swapped(base);

    // Longer by a tenth for each good week, until the session is full.
    final share = const [0.6, 0.8, 1.0][settings.level - 1];
    final steps = _step(TrainingKind.cardio);
    final seconds = min(
      full * share * pow(1.1, min(steps, 12)),
      full.toDouble(),
    );
    final intervals =
        n == 1 &&
        settings.level > 1 &&
        !limits.takeItEasy &&
        !limits.pregnant &&
        settings.minutes >= 20 &&
        const {'lose_fat', 'tone_up'}.contains(settings.goal);
    final items = [
      if (intervals)
        PlannedItem(
          exercise,
          block: 'main',
          // One minute faster, then 90 seconds easy.
          sets: (seconds / 150).round().clamp(4, 12),
          seconds: 60,
          rest: 90,
          swappedFrom: from,
        )
      else
        PlannedItem(
          exercise,
          block: 'main',
          sets: 1,
          seconds: (seconds / 60).round() * 60,
          swappedFrom: from,
        ),
    ];
    return _Draft(
      TrainingKind.cardio,
      intervals ? 'Intervals' : 'Steady cardio',
      _wrap(items, _musclesOf(items)),
    );
  }

  // Yoga

  static const _yogaMix = {
    YogaFocus.strength: [
      Slot.standing,
      Slot.standing,
      Slot.floor,
      Slot.balance,
      Slot.backbend,
      Slot.standing,
      Slot.floor,
    ],
    YogaFocus.flexibility: [
      Slot.standing,
      Slot.floor,
      Slot.standing,
      Slot.backbend,
      Slot.floor,
      Slot.balance,
      Slot.fold,
    ],
    YogaFocus.relaxation: [
      Slot.floor,
      Slot.fold,
      Slot.wake,
      Slot.floor,
      Slot.backbend,
      Slot.standing,
    ],
  };

  _Draft _yoga(int n) {
    final focuses = switch (settings.goal) {
      _ when limits.takeItEasy || limits.pregnant => const [
        YogaFocus.relaxation,
        YogaFocus.flexibility,
      ],
      'flexibility' => const [
        YogaFocus.flexibility,
        YogaFocus.strength,
        YogaFocus.relaxation,
      ],
      // After heavy training, yoga is for recovery.
      'build_muscle' || 'get_stronger'
          when settings.styles.contains('gym') ||
              settings.styles.contains('home') =>
        const [YogaFocus.flexibility, YogaFocus.relaxation],
      _ => const [
        YogaFocus.strength,
        YogaFocus.flexibility,
        YogaFocus.relaxation,
      ],
    };
    final focus = focuses[n % focuses.length];
    final steps = _step(TrainingKind.yoga);
    final poses = exercisesOf(LibraryPart.yoga)
        .where(
          (e) =>
              suits.allows(e) && (e.focus.isEmpty || e.focus.contains(focus)),
        )
        .toList();
    List<Exercise> stage(Slot slot) =>
        _turned(poses.where((e) => e.slot == slot).toList(), block + n);
    PlannedItem hold(Exercise e, String part, {double scale = 1}) =>
        PlannedItem(
          e,
          block: part,
          sets: 1,
          seconds:
              ((e.slot == Slot.rest ? e.seconds! : _hold(e, steps, 5, 2.0)) *
                      scale)
                  .round() ~/
              5 *
              5,
        );

    // The opening and closing poses are this session's warm-up and cool-down.
    final opening = _fill([
      for (final e in stage(Slot.settle).take(1)) hold(e, 'warm_up'),
      for (final e in stage(Slot.wake)) hold(e, 'warm_up'),
    ], _warmUpSeconds)..sort(_byLibrary);
    final rest = poses
        .where((e) => e.slot == Slot.rest)
        .take(1)
        .map((e) => hold(e, 'cool_down'));
    final closing = [
      ..._fill([
        for (final e in stage(Slot.twist).take(1)) hold(e, 'cool_down'),
        for (final e in stage(Slot.fold).take(1)) hold(e, 'cool_down'),
      ], max(60, _coolDownSeconds - 120)),
      ...rest,
    ];

    final usedAlready = {
      for (final i in [...opening, ...closing]) i.exercise.id,
    };
    final queues = {
      for (final slot in _yogaMix[focus]!.toSet())
        slot: stage(slot).where((e) => !usedAlready.contains(e.id)).toList(),
    };
    final scale = focus == YogaFocus.strength ? 1.0 : 1.3;
    final chosen = <PlannedItem>[];
    var left = _mainSeconds;
    var added = true;
    while (added) {
      added = false;
      for (final slot in _yogaMix[focus]!) {
        final queue = queues[slot]!;
        if (queue.isEmpty) continue;
        final item = hold(queue.first, 'main', scale: scale);
        final time = item.workSeconds + _changeover(item.exercise);
        queue.removeAt(0);
        if (time > left) continue;
        chosen.add(item);
        left -= time;
        added = true;
      }
    }
    chosen.sort(_byLibrary);
    return _Draft(
      TrainingKind.yoga,
      switch (focus) {
        YogaFocus.strength => 'Yoga for strength',
        YogaFocus.flexibility => 'Yoga for flexibility',
        YogaFocus.relaxation => 'Relaxing yoga',
      },
      [...opening, ..._fillOut(chosen, _mainSeconds), ...closing],
    );
  }

  /// The library lists poses in the order a session uses them.
  static int _byLibrary(PlannedItem a, PlannedItem b) =>
      _place(a.exercise) - _place(b.exercise);

  static int _place(Exercise e) => exerciseLibrary.keys.toList().indexOf(e.id);

  /// With time to spare, holds are up to half as long again, and then the
  /// sequence is done twice.
  static List<PlannedItem> _fillOut(List<PlannedItem> items, int limit) {
    if (items.isEmpty) return items;
    int total(List<PlannedItem> list) =>
        list.fold(0, (sum, i) => sum + i.workSeconds + _changeover(i.exercise));
    final rounds = total(items) * 2 <= limit ? 2 : 1;
    final scale = (limit / rounds / total(items)).clamp(1.0, 1.5);
    final longer = [
      for (final i in items)
        PlannedItem(
          i.exercise,
          block: i.block,
          sets: i.sets,
          seconds: i.seconds! * scale ~/ 5 * 5,
        ),
    ];
    return [for (var i = 0; i < rounds; i++) ...longer];
  }

  // Tai Chi

  _Draft? _taiChi() {
    final sections = exercisesOf(LibraryPart.taiChi)
        .where(suits.allows)
        .toList();
    if (sections.isEmpty) return null;
    // One new section a week until the whole form is learned.
    final known = min(sections.length, 1 + _step(TrainingKind.taiChi));
    final learning = _step(TrainingKind.taiChi) < sections.length;
    final newest = sections[known - 1];
    final time = _mainSeconds.clamp(300, 1500);
    final items = <PlannedItem>[];
    if (learning && known > 1) {
      items.add(_minutes(newest, time * 2 ~/ 5));
      final review = sections.take(known - 1).toList().reversed.take(3);
      for (final e in review) {
        items.add(_minutes(e, time ~/ 5 ~/ review.length));
      }
    }
    items.add(
      _minutes(
        known == 1 ? newest : exerciseLibrary['tai-chi-flow']!,
        time - items.fold<int>(0, (sum, i) => sum + i.workSeconds),
      ),
    );
    return _Draft(
      TrainingKind.taiChi,
      learning ? 'Tai Chi: ${newest.name}' : 'Tai Chi: the whole form',
      _wrap(items, {Muscle.hips, Muscle.shoulders, Muscle.quads}),
    );
  }

  static PlannedItem _minutes(Exercise e, int seconds) => PlannedItem(
    e,
    block: 'main',
    sets: 1,
    seconds: max(30, (seconds / 30).round() * 30),
  );

  // Pilates and mobility

  _Draft? _pilates() {
    final moves = exercisesOf(LibraryPart.pilates).where(suits.allows).toList();
    if (moves.length < 3) return null;
    final steps = _step(TrainingKind.pilates);
    final items = _fill([
      for (final e in moves)
        PlannedItem(
          e,
          block: 'main',
          sets: 1,
          seconds: _hold(e, steps, 5, 1.5),
        ),
    ], _mainSeconds);
    return _Draft(
      TrainingKind.pilates,
      'Mat Pilates',
      _wrap(_fillOut(items, _mainSeconds), {
        Muscle.core,
        Muscle.back,
        Muscle.hips,
      }),
    );
  }

  _Draft _mobility() {
    final moves = exercisesOf(LibraryPart.stretch).where(suits.allows).toList();
    final rest = exerciseLibrary['standing-breathing']!;
    final items = _fill([
      for (final e in _turned(moves, block).where((e) => e.id != rest.id))
        PlannedItem(e, block: 'main', sets: 1, seconds: e.seconds),
    ], _mainSeconds);
    return _Draft(TrainingKind.mobility, 'Stretch and mobility', [
      ..._warmUp({Muscle.hips, Muscle.shoulders, Muscle.back}),
      ..._fillOut(items, _mainSeconds),
      PlannedItem(rest, block: 'cool_down', sets: 1, seconds: 120),
    ]);
  }

  // Warm-up and cool-down

  static Set<Muscle> _musclesOf(List<PlannedItem> items) => {
    for (final i in items) ...i.exercise.muscles,
  };

  List<PlannedItem> _wrap(List<PlannedItem> main, Set<Muscle> muscles) => [
    ..._warmUp(muscles),
    ...main,
    ..._coolDown(muscles),
  ];

  /// First something to get warm, then the joints this session uses.
  List<PlannedItem> _warmUp(Set<Muscle> muscles) {
    final moves = exercisesOf(LibraryPart.warmUp).where(suits.allows).toList();
    final raise = moves.where((e) => e.slot == Slot.raise);
    final loosen = _matching(
      moves.where((e) => e.slot == Slot.loosen),
      muscles,
    );
    return _fit([...raise, ...loosen], 'warm_up', _warmUpSeconds);
  }

  List<PlannedItem> _coolDown(Set<Muscle> muscles) => _fit(
    _matching(exercisesOf(LibraryPart.stretch).where(suits.allows), muscles),
    'cool_down',
    _coolDownSeconds,
  );

  /// Orders [moves] so that each next one covers the most [muscles] that are
  /// not covered yet. Those that cover none come last.
  static List<Exercise> _matching(
    Iterable<Exercise> moves,
    Set<Muscle> muscles,
  ) {
    final left = moves.toList();
    final open = {...muscles};
    final ordered = <Exercise>[];
    while (left.isNotEmpty) {
      int covers(Exercise e) => e.muscles.where(open.contains).length;
      var next = left.first;
      for (final e in left) {
        if (covers(e) > covers(next)) next = e;
      }
      if (covers(next) == 0) {
        left.sort(
          (a, b) =>
              b.muscles.where(muscles.contains).length -
              a.muscles.where(muscles.contains).length,
        );
        return [...ordered, ...left];
      }
      ordered.add(next);
      left.remove(next);
      open.removeAll(next.muscles);
    }
    return ordered;
  }

  static List<PlannedItem> _fit(List<Exercise> moves, String part, int limit) =>
      _fill([
        for (final e in moves)
          PlannedItem(e, block: part, sets: 1, seconds: e.seconds),
      ], limit);

  /// Takes items in order while they fit within [limit] seconds.
  static List<PlannedItem> _fill(List<PlannedItem> items, int limit) {
    final chosen = <PlannedItem>[];
    var left = limit;
    for (final item in items) {
      final time = item.workSeconds + _changeover(item.exercise);
      if (time > left) continue;
      chosen.add(item);
      left -= time;
    }
    return chosen;
  }

  static List<T> _turned<T>(List<T> list, int by) => list.isEmpty
      ? list
      : [...list.skip(by % list.length), ...list.take(by % list.length)];
}

/// Exercises that can replace [current], the most similar first.
List<Exercise> alternativesTo(Exercise current, Suitability suits) {
  final options = exercisesIn(current.slot)
      .where((e) => e.id != current.id && suits.allows(e))
      .toList();
  int distance(Exercise e) =>
      (e.level - current.level).abs() +
      (e.load == current.load ? 0 : 1) +
      (e.timed == current.timed ? 0 : 2) +
      (e.muscles.firstOrNull == current.muscles.firstOrNull ? 0 : 2);
  final order = {for (final (i, e) in options.indexed) e: i};
  return options..sort((a, b) {
    final d = distance(a) - distance(b);
    return d != 0 ? d : order[a]! - order[b]!;
  });
}

/// A week of one kind of training, as [progressSteps] sees it.
class PastWeek {
  const PastWeek({required this.planned, required this.ratings});
  final int planned;

  /// One for each finished session: easy, right, hard, or null if not rated.
  final List<String?> ratings;
}

/// How many steps forward the finished [weeks] of [kind] are worth. A missed
/// or hard week adds nothing, and an all-easy week counts double.
int progressSteps(TrainingKind kind, Iterable<PastWeek> weeks) {
  var steps = 0;
  for (final w in weeks) {
    final done = w.ratings.length;
    if (done == 0 || done * 2 < w.planned) continue;
    final hard = w.ratings.where((r) => r == 'hard').length;
    if (hard * 2 > done) continue;
    // Tai Chi adds one section a week however easy it felt.
    final easy =
        kind != TrainingKind.taiChi && w.ratings.every((r) => r == 'easy');
    steps += easy ? 2 : 1;
  }
  return steps;
}
