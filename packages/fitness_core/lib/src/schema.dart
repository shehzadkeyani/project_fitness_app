import 'body.dart';
import 'countries.dart';
import 'food/food.dart';
import 'food/nutrients.dart';
import 'ids.dart';
import 'measurement_kinds.dart';
import 'predict/custom_plan.dart';
import 'predict/prediction.dart';
import 'time.dart';
import 'training/exercise.dart';
import 'training/gym_program.dart';

enum FieldType {
  text,
  integer,
  real,
  date,
  instant,
  textList,
  uuid,
  amounts,
  numbers,
}

/// One field of a synced record, with the rules both sides check.
class Field {
  const Field(
    this.name,
    this.type, {
    this.required = false,
    this.min,
    this.max,
    this.oneOf,
    this.maxLength = 100,
  });

  final String name;
  final FieldType type;
  final bool required;
  final num? min;
  final num? max;
  final List<String>? oneOf;
  final int maxLength;

  /// Returns the value in its one standard form, or throws [InvalidRecord].
  Object? normalize(Object? value) {
    if (value == null) {
      if (required) throw InvalidRecord(name, 'is required');
      return null;
    }
    switch (type) {
      case FieldType.text:
        return _text(value);
      case FieldType.integer:
        if (value is! num || !value.isFinite || value != value.truncate()) {
          throw InvalidRecord(name, 'must be a whole number');
        }
        _range(value);
        return value.toInt();
      case FieldType.real:
        if (value is! num || !value.isFinite) {
          throw InvalidRecord(name, 'must be a number');
        }
        _range(value);
        return value.toDouble();
      case FieldType.date:
        final date = parseDate(value);
        if (date == null || date.year < 1900 || date.year > 2200) {
          throw InvalidRecord(name, 'must be a date');
        }
        return value;
      case FieldType.instant:
        final time = parseInstant(value);
        if (time == null) throw InvalidRecord(name, 'must be a UTC time');
        return formatInstant(time);
      case FieldType.textList:
        if (value is! List || value.length > 50) {
          throw InvalidRecord(name, 'must be a short list');
        }
        // Sorted without repeats, so the same choices always compare equal.
        return value.map(_text).toSet().toList()..sort();
      case FieldType.uuid:
        if (!isUuid(value)) throw InvalidRecord(name, 'must be a record id');
        return value;
      case FieldType.amounts:
        return amountsFrom(value) ??
            (throw InvalidRecord(name, 'must be nutrient amounts'));
      case FieldType.numbers:
        if (value is! List || value.isEmpty || value.length > 300) {
          throw InvalidRecord(name, 'must be a list of up to 300 numbers');
        }
        return [
          for (final v in value)
            if (v is num && v.isFinite && v >= 0 && v <= 10000)
              tidy(v.toDouble())
            else
              throw InvalidRecord(name, 'must be a list of numbers'),
        ];
    }
  }

  String _text(Object? value) {
    if (value is! String) throw InvalidRecord(name, 'must be text');
    final text = value.trim();
    if (text.isEmpty || text.length > maxLength || text.contains('\u0000')) {
      throw InvalidRecord(name, 'must be 1 to $maxLength characters');
    }
    if (oneOf != null && !oneOf!.contains(text)) {
      throw InvalidRecord(name, 'has an unknown choice');
    }
    return text;
  }

  void _range(num value) {
    if ((min != null && value < min!) || (max != null && value > max!)) {
      throw InvalidRecord(name, 'must be between $min and $max');
    }
  }
}

class InvalidRecord implements Exception {
  const InvalidRecord(this.field, this.problem);
  final String field;
  final String problem;

  /// Names the field but never repeats the value, so it is safe to log.
  String get message => '$field $problem';

  @override
  String toString() => 'InvalidRecord: $message';
}

class SyncTable {
  const SyncTable(
    this.name,
    this.fields, {
    this.serverOnly = false,
    this.editOnly = false,
    this.paid = false,
    this.check,
  });

  final String name;
  final List<Field> fields;

  /// Written by the server and read-only on devices.
  final bool serverOnly;

  /// Made and removed by the server. Devices may change them.
  final bool editOnly;

  /// Needs a trial or subscription to add or change. Removing never does.
  final bool paid;

  /// Rules that involve more than one field, run after each field passed.
  final void Function(
    String id,
    String userId,
    Map<String, Object?> data,
    DateTime now,
  )?
  check;

  /// Checks [data] and returns it with every field present in standard form.
  /// Unknown fields are ignored so an older server accepts a newer app.
  Map<String, Object?> normalize({
    required String id,
    required String userId,
    required Map<String, Object?> data,
    required DateTime now,
  }) {
    final clean = {for (final f in fields) f.name: f.normalize(data[f.name])};
    check?.call(id, userId, clean, now);
    return clean;
  }
}

const trainingStyles = [
  'gym',
  'yoga',
  'tai_chi',
  'pilates',
  'home',
  'cardio',
  'other',
];
const equipmentChoices = [
  'full_gym',
  'dumbbells',
  'barbell',
  'bands',
  'kettlebell',
  'pull_up_bar',
  'mat',
  'none',
];

final profilesTable = SyncTable(
  'profiles',
  [
    const Field('name', FieldType.text, required: true, maxLength: 80),
    const Field(
      'birth_year',
      FieldType.integer,
      required: true,
      min: 1900,
      max: 2200,
    ),
    const Field(
      'birth_month',
      FieldType.integer,
      required: true,
      min: 1,
      max: 12,
    ),
    const Field(
      'sex',
      FieldType.text,
      required: true,
      oneOf: ['female', 'male'],
    ),
    const Field('height_cm', FieldType.real, required: true, min: 90, max: 260),
    const Field(
      'units',
      FieldType.text,
      required: true,
      oneOf: ['us', 'metric'],
    ),
    const Field(
      'daily_activity',
      FieldType.text,
      oneOf: ['sitting', 'some_standing', 'mostly_standing', 'physical_job'],
    ),
    const Field('current_workout_days', FieldType.integer, min: 0, max: 7),
    const Field('styles', FieldType.textList, oneOf: trainingStyles),
    const Field('plan_days', FieldType.integer, min: 1, max: 7),
    const Field('session_minutes', FieldType.integer, min: 5, max: 240),
    const Field(
      'level',
      FieldType.text,
      oneOf: ['beginner', 'intermediate', 'advanced'],
    ),
    const Field('equipment', FieldType.textList, oneOf: equipmentChoices),
    const Field(
      'diet_type',
      FieldType.text,
      oneOf: ['any', 'vegetarian', 'vegan', 'halal', 'other'],
    ),
    const Field('meals_per_day', FieldType.integer, min: 1, max: 8),

    /// Empty lets the app pick what fits the number of days.
    Field(
      'gym_program',
      FieldType.text,
      oneOf: [for (final p in GymProgram.values) p.wire],
    ),

    /// Where the person is, which decides what day it is for them. Without it,
    /// each device uses its own clock.
    Field(
      'country',
      FieldType.text,
      oneOf: [for (final c in countries) c.code],
    ),

    /// The clock of the place in [Country.places] they chose.
    const Field('time_zone', FieldType.text, maxLength: 40),
  ],
  check: (id, userId, data, now) {
    // One profile per person: two devices set up offline edit the same record.
    if (id != userId) throw const InvalidRecord('id', 'must be the user id');
    if (!isAdult(
      birthYear: data['birth_year']! as int,
      birthMonth: data['birth_month']! as int,
      now: now,
    )) {
      throw const InvalidRecord('birth_year', 'must make you 18 or older');
    }
  },
);

/// The goal in use is the one with the latest `activated_at`, so two devices
/// that pick different goals always agree on the later choice. The target
/// fields are from the first version, which allowed one target. They are moved
/// to [targetsTable] and left empty.
const goalsTable = SyncTable('goals', [
  Field(
    'type',
    FieldType.text,
    required: true,
    oneOf: [
      'lose_fat',
      'build_muscle',
      'tone_up',
      'get_stronger',
      'flexibility',
      'stay_fit',
    ],
  ),
  Field(
    'target_kind',
    FieldType.text,
    oneOf: ['weight', 'belly', 'waist', 'body_fat'],
  ),
  Field('target_value', FieldType.real, min: 2, max: 400),
  Field('start_value', FieldType.real, min: 2, max: 400),
  Field('target_date', FieldType.date),
  Field('activated_at', FieldType.instant, required: true),
], check: _checkGoal);

void _checkGoal(
  String id,
  String userId,
  Map<String, Object?> data,
  DateTime now,
) {
  final kind = MeasurementKind.fromWire(data['target_kind']);
  final target = data['target_value'] as double?;
  if ((kind == null) != (target == null)) {
    throw const InvalidRecord('target_value', 'needs a matching target kind');
  }
  if (kind != null && (target! < kind.min || target > kind.max)) {
    throw InvalidRecord(
      'target_value',
      'must be between ${kind.min} and ${kind.max}',
    );
  }
}

final _kindField = Field(
  'kind',
  FieldType.text,
  required: true,
  oneOf: [for (final k in MeasurementKind.values) k.wire],
);
const _labelField = Field('label', FieldType.text, maxLength: 40);

final measurementsTable = SyncTable(
  'measurements',
  [
    _kindField,
    _labelField,
    const Field('value', FieldType.real, required: true),
    const Field('measured_on', FieldType.date, required: true),
    const Field('measured_at', FieldType.instant, required: true),
  ],
  check: (id, userId, data, now) {
    _checkLabel(data);
    _checkReading(data, 'value');
  },
);

/// A reading the person wants to reach. They can have several at once, one for
/// each thing they measure. If two devices set one for the same thing, the
/// latest `set_at` counts. Whether it goes up or down follows from the values.
final targetsTable = SyncTable(
  'targets',
  [
    _kindField,
    _labelField,
    const Field('start_value', FieldType.real, required: true),
    const Field('target_value', FieldType.real, required: true),
    const Field('target_date', FieldType.date),
    const Field('set_at', FieldType.instant, required: true),
  ],
  check: (id, userId, data, now) {
    _checkLabel(data);
    _checkReading(data, 'start_value');
    _checkReading(data, 'target_value');
  },
);

void _checkLabel(Map<String, Object?> data) {
  final custom = data['kind'] == MeasurementKind.custom.wire;
  if (custom != (data['label'] != null)) {
    throw const InvalidRecord(
      'label',
      'is needed for custom measurements only',
    );
  }
}

void _checkReading(Map<String, Object?> data, String field) {
  final kind = MeasurementKind.fromWire(data['kind'])!;
  final value = data[field]! as double;
  if (value < kind.min || value > kind.max) {
    throw InvalidRecord(field, 'must be between ${kind.min} and ${kind.max}');
  }
}

const consentsTable = SyncTable('consents', [
  Field(
    'purpose',
    FieldType.text,
    required: true,
    oneOf: ['health_data', 'terms'],
  ),
  Field('wording_version', FieldType.text, required: true, maxLength: 40),
  Field('agreed_at', FieldType.instant, required: true),
  Field('withdrawn_at', FieldType.instant),
]);

const entitlementsTable = SyncTable('entitlements', [
  Field('trial_ends_at', FieldType.instant, required: true),
  Field(
    'status',
    FieldType.text,
    required: true,
    oneOf: ['trial', 'active', 'grace', 'none'],
  ),

  /// When the paid period ends. After that it renews, if [will_renew] is 1.
  Field('renews_at', FieldType.instant),
  Field('source', FieldType.text, oneOf: ['apple', 'google', 'stripe']),
  Field('will_renew', FieldType.integer, min: 0, max: 1),
  Field('period', FieldType.text, oneOf: ['month', 'year']),
], serverOnly: true);

/// How long a paid period counts after its end while nobody has said whether
/// it renewed. News of a renewal can be late, or the device can be offline.
const _renewalWait = Duration(days: 7);

/// Stores keep trying a failed payment for up to 28 days.
const _paymentWait = Duration(days: 30);

/// Whether paid parts are open at [time]. [entitlement] is a record of
/// [entitlementsTable].
bool hasPaidAccess(Map<String, Object?> entitlement, DateTime time) =>
    switch (entitlement['status']) {
      'active' => _paidUntil(entitlement, _renewalWait, time),
      'grace' => _paidUntil(entitlement, _paymentWait, time),
      'trial' => DateTime.parse(
        entitlement['trial_ends_at']! as String,
      ).isAfter(time),
      _ => false,
    };

bool _paidUntil(
  Map<String, Object?> entitlement,
  Duration wait,
  DateTime time,
) {
  final end = entitlement['renews_at'] as String?;
  return end == null || DateTime.parse(end).add(wait).isAfter(time);
}

/// Whether a change made at [editedAt] was made while paid parts were open. It
/// may arrive much later, from a device that was offline.
bool wasPaidFor(Map<String, Object?> entitlement, DateTime editedAt) {
  final ended = [
    entitlement['trial_ends_at']! as String,
    ?entitlement['renews_at'] as String?,
  ].map(DateTime.parse);
  return hasPaidAccess(entitlement, editedAt) ||
      ended.any((e) => editedAt.isBefore(e));
}

final _kindOfTraining = Field(
  'kind',
  FieldType.text,
  required: true,
  oneOf: [for (final k in TrainingKind.values) k.wire],
);
const _exerciseId = Field(
  'exercise_id',
  FieldType.text,
  required: true,
  maxLength: 60,
);

/// One week of training. Its id follows from the person and the week, so there
/// can only ever be one.
const plansTable = SyncTable('plans', [
  Field('source', FieldType.text, required: true, oneOf: ['suggested']),
  Field('week_start', FieldType.date, required: true),

  /// Which training answers it was built from. See TrainingSettings.
  Field('settings', FieldType.text, required: true, maxLength: 300),
  Field('rules_version', FieldType.integer, required: true),
], serverOnly: true);

final planSessionsTable = SyncTable('plan_sessions', [
  const Field('plan_id', FieldType.uuid, required: true),
  const Field('day', FieldType.date, required: true),
  _kindOfTraining,
  const Field('title', FieldType.text, required: true),
  const Field('minutes', FieldType.integer, required: true, min: 1, max: 600),
], serverOnly: true);

/// Editable so that a person can swap an exercise, also without a connection.
final planItemsTable = SyncTable('plan_session_items', const [
  Field('plan_session_id', FieldType.uuid, required: true),
  Field(
    'block',
    FieldType.text,
    required: true,
    oneOf: ['warm_up', 'main', 'cool_down'],
  ),
  Field('position', FieldType.integer, required: true, min: 0, max: 500),
  _exerciseId,
  Field('sets', FieldType.integer, required: true, min: 1, max: 20),
  Field('reps', FieldType.integer, min: 1, max: 200),
  Field('seconds', FieldType.integer, min: 1, max: 14400),
  Field('rest_seconds', FieldType.integer, required: true, min: 0, max: 900),
  Field('swapped_from', FieldType.text, maxLength: 60),
], editOnly: true);

/// A workout that was started. It keeps its own title and kind, so history
/// stays readable after the plan it came from is gone.
final workoutLogsTable = SyncTable('workout_logs', [
  const Field('plan_session_id', FieldType.uuid),
  _kindOfTraining,
  const Field('title', FieldType.text, required: true),
  const Field('performed_on', FieldType.date, required: true),
  const Field('started_at', FieldType.instant, required: true),
  const Field('ended_at', FieldType.instant),
  const Field('rating', FieldType.text, oneOf: ['easy', 'right', 'hard']),
]);

const workoutSetsTable = SyncTable('workout_sets', [
  Field('workout_log_id', FieldType.uuid, required: true),
  Field('plan_item_id', FieldType.uuid),
  _exerciseId,
  Field('set_no', FieldType.integer, required: true, min: 1, max: 20),
  Field('weight_kg', FieldType.real, min: 0, max: 1000),
  Field('reps', FieldType.integer, min: 0, max: 1000),
  Field('seconds', FieldType.integer, min: 0, max: 86400),
  Field('done_at', FieldType.instant, required: true),
]);

/// What was eaten, or can be logged again with one tap. It holds its own copy
/// of the nutrients for the whole amount, so a later change to the food data
/// never changes a past day.
final _foodItem = [
  Field('food_ref', FieldType.text, maxLength: 80),
  const Field('name', FieldType.text, required: true, maxLength: 200),
  const Field('brand', FieldType.text, maxLength: 120),
  const Field('amount', FieldType.real, required: true, min: 0.01, max: 10000),
  const Field('unit', FieldType.text, required: true, maxLength: 120),
  const Field('grams', FieldType.real, min: 0, max: 100000),
  const Field('nutrients', FieldType.amounts, required: true),
];

void _checkFoodItem(
  String id,
  String userId,
  Map<String, Object?> data,
  DateTime now,
) {
  final ref = data['food_ref'] as String?;
  if (ref != null && !isFoodRef(ref)) {
    throw const InvalidRecord('food_ref', 'is not a food');
  }
}

final _mealSlot = Field(
  'slot',
  FieldType.text,
  required: true,
  oneOf: [for (final s in MealSlot.values) s.wire],
);

final foodLogsTable = SyncTable('food_logs', [
  const Field('eaten_on', FieldType.date, required: true),
  _mealSlot,

  /// Set when a planned meal was ticked off.
  const Field('plan_meal_id', FieldType.uuid),
  const Field('logged_at', FieldType.instant, required: true),
  ..._foodItem,
], check: _checkFoodItem);

/// Foods saved to log again. Those with the same `set_id` belong together,
/// such as everything in a usual breakfast.
final favoritesTable = SyncTable('favorites', [
  const Field('set_id', FieldType.uuid, required: true),
  const Field('set_name', FieldType.text, required: true, maxLength: 200),
  const Field('position', FieldType.integer, required: true, min: 0, max: 100),
  ..._foodItem,
], check: _checkFoodItem);

/// A food someone added by hand, for one serving. Only they can see it.
final customFoodsTable = SyncTable(
  'custom_foods',
  const [
    Field('name', FieldType.text, required: true, maxLength: 200),
    Field('brand', FieldType.text, maxLength: 120),
    Field('barcode', FieldType.text, maxLength: 14),
    Field('serving', FieldType.text, required: true, maxLength: 60),
    Field('serving_grams', FieldType.real, min: 0.1, max: 10000),
    Field('nutrients', FieldType.amounts, required: true),
  ],
  check: (id, userId, data, now) {
    final code = data['barcode'] as String?;
    if (code != null && normalBarcode(code) != code) {
      throw const InvalidRecord('barcode', 'must be a 14-digit barcode');
    }
    final amounts = data['nutrients']! as Amounts;
    if (amounts[Nutrient.calories.key] == null) {
      throw const InvalidRecord('nutrients', 'must include calories');
    }
  },
);

const waterLogsTable = SyncTable('water_logs', [
  Field('drunk_on', FieldType.date, required: true),
  Field('ml', FieldType.real, required: true, min: 1, max: 5000),
  Field('logged_at', FieldType.instant, required: true),
]);

/// One week of meals. Its id follows from the person and the week.
const mealPlansTable = SyncTable('meal_plans', [
  Field('week_start', FieldType.date, required: true),

  /// Which answers it was built from. See mealSettingsOf.
  Field('settings', FieldType.text, required: true, maxLength: 300),
  Field('rules_version', FieldType.integer, required: true),
  Field('maintenance', FieldType.integer, required: true),
  Field('rest_calories', FieldType.integer, required: true),
  Field('training_calories', FieldType.integer, required: true),
  Field('average_calories', FieldType.integer, required: true),
  Field('protein_g', FieldType.integer, required: true),

  /// 1 when the goal asked for less than is safe to plan.
  Field('raised', FieldType.integer, required: true, min: 0, max: 1),
], serverOnly: true);

/// Editable so that a person can swap a meal, also without a connection.
final planMealsTable = SyncTable('plan_meals', [
  const Field('meal_plan_id', FieldType.uuid, required: true),
  const Field('day', FieldType.date, required: true),
  _mealSlot,
  const Field('position', FieldType.integer, required: true, min: 0, max: 20),
  const Field('recipe_id', FieldType.text, required: true, maxLength: 60),
  const Field('servings', FieldType.real, required: true, min: 0.25, max: 10),
  const Field('swapped_from', FieldType.text, maxLength: 60),
], editOnly: true);

/// A plan that a person puts together. Its workouts and foods are records of
/// their own, so two devices can work on it.
const customPlansTable = SyncTable('custom_plans', [
  Field('name', FieldType.text, required: true, maxLength: 60),
  Field('created_at', FieldType.instant, required: true),
], paid: true);

final _weekdaysField = Field(
  'days',
  FieldType.textList,
  required: true,
  oneOf: weekdays.keys.toList(),
);

/// A workout on some days of every week. It holds exercises from the library,
/// or, with an `effort`, stands for an activity the person named.
final customWorkoutsTable = SyncTable(
  'custom_plan_workouts',
  [
    const Field('custom_plan_id', FieldType.uuid, required: true),
    const Field('position', FieldType.integer, required: true, min: 0, max: 50),
    const Field('title', FieldType.text, required: true, maxLength: 60),
    _kindOfTraining,
    _weekdaysField,
    const Field('minutes', FieldType.integer, required: true, min: 1, max: 600),
    Field('effort', FieldType.text, oneOf: effortLevels.keys.toList()),

    /// 1 adds a warm-up and cool-down by itself.
    const Field('warm_up', FieldType.integer, required: true, min: 0, max: 1),
  ],
  paid: true,
  check: _checkDays,
);

const customExercisesTable = SyncTable(
  'custom_plan_exercises',
  [
    Field('custom_workout_id', FieldType.uuid, required: true),
    Field('position', FieldType.integer, required: true, min: 0, max: 100),
    _exerciseId,
    Field('sets', FieldType.integer, required: true, min: 1, max: 20),
    Field('reps', FieldType.integer, min: 1, max: 200),
    Field('seconds', FieldType.integer, min: 1, max: 14400),
    Field('rest_seconds', FieldType.integer, required: true, min: 0, max: 900),
  ],
  paid: true,
  check: _checkDose,
);

final customPlanFoodsTable = SyncTable(
  'custom_plan_foods',
  [
    const Field('custom_plan_id', FieldType.uuid, required: true),
    _weekdaysField,
    _mealSlot,
    const Field(
      'position',
      FieldType.integer,
      required: true,
      min: 0,
      max: 1000,
    ),
    ..._foodItem,
  ],
  paid: true,
  check: (id, userId, data, now) {
    _checkDays(id, userId, data, now);
    _checkFoodItem(id, userId, data, now);
  },
);

void _checkDays(
  String id,
  String userId,
  Map<String, Object?> data,
  DateTime now,
) {
  if ((data['days']! as List).isEmpty) {
    throw const InvalidRecord('days', 'needs at least one day');
  }
}

void _checkDose(
  String id,
  String userId,
  Map<String, Object?> data,
  DateTime now,
) {
  if ((data['reps'] == null) == (data['seconds'] == null)) {
    throw const InvalidRecord('reps', 'or seconds is needed, not both');
  }
}

/// Which plan a person follows. The latest `chosen_at` counts, and no plan id
/// means the suggested one. Choosing stays free, so a saved plan can still be
/// followed after the trial.
const planChoicesTable = SyncTable('plan_choices', [
  Field('custom_plan_id', FieldType.uuid),
  Field('started_on', FieldType.date, required: true),
  Field('chosen_at', FieldType.instant, required: true),
]);

/// A prediction as it was shown, one value a week, with what it was made from
/// so that it can be explained and compared with what really happened.
final predictionsTable = SyncTable(
  'predictions',
  const [
    /// Empty for the suggested plan.
    Field('custom_plan_id', FieldType.uuid),
    Field('plan_name', FieldType.text, required: true, maxLength: 60),
    Field('starts_on', FieldType.date, required: true),
    Field(
      'days',
      FieldType.integer,
      required: true,
      min: shortestPrediction,
      max: longestPrediction,
    ),
    Field('made_at', FieldType.instant, required: true),
    Field('engine_version', FieldType.integer, required: true),
    Field('female', FieldType.integer, required: true, min: 0, max: 1),
    Field('age', FieldType.integer, required: true, min: 18, max: 130),
    Field('height_cm', FieldType.real, required: true),
    Field('weight_kg', FieldType.real, required: true),
    Field('fat_percent', FieldType.real),
    Field('activity', FieldType.real, required: true),
    Field('intake_change', FieldType.real, required: true),
    Field('activity_change', FieldType.real, required: true),
    Field('muscle_per_day', FieldType.real, required: true),
    Field('carb_share', FieldType.real, required: true),
    Field('correction', FieldType.real, required: true),
    Field('low', FieldType.numbers, required: true),
    Field('middle', FieldType.numbers, required: true),
    Field('high', FieldType.numbers, required: true),
  ],
  paid: true,
  check: (id, userId, data, now) {
    final count = (data['middle']! as List).length;
    if ((data['low']! as List).length != count ||
        (data['high']! as List).length != count) {
      throw const InvalidRecord('middle', 'must be as long as low and high');
    }
  },
);

/// Every synced table. Names here are the only ones ever put into SQL.
final syncTables = <String, SyncTable>{
  for (final t in [
    profilesTable,
    goalsTable,
    measurementsTable,
    targetsTable,
    consentsTable,
    entitlementsTable,
    plansTable,
    planSessionsTable,
    planItemsTable,
    workoutLogsTable,
    workoutSetsTable,
    foodLogsTable,
    favoritesTable,
    customFoodsTable,
    waterLogsTable,
    mealPlansTable,
    planMealsTable,
    customPlansTable,
    customWorkoutsTable,
    customExercisesTable,
    customPlanFoodsTable,
    planChoicesTable,
    predictionsTable,
  ])
    t.name: t,
};
