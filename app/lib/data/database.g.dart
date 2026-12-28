// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthMonthMeta = const VerificationMeta(
    'birthMonth',
  );
  @override
  late final GeneratedColumn<int> birthMonth = GeneratedColumn<int>(
    'birth_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyActivityMeta = const VerificationMeta(
    'dailyActivity',
  );
  @override
  late final GeneratedColumn<String> dailyActivity = GeneratedColumn<String>(
    'daily_activity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentWorkoutDaysMeta =
      const VerificationMeta('currentWorkoutDays');
  @override
  late final GeneratedColumn<int> currentWorkoutDays = GeneratedColumn<int>(
    'current_workout_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> styles =
      GeneratedColumn<String>(
        'styles',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($ProfilesTable.$converterstylesn);
  static const VerificationMeta _planDaysMeta = const VerificationMeta(
    'planDays',
  );
  @override
  late final GeneratedColumn<int> planDays = GeneratedColumn<int>(
    'plan_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionMinutesMeta = const VerificationMeta(
    'sessionMinutes',
  );
  @override
  late final GeneratedColumn<int> sessionMinutes = GeneratedColumn<int>(
    'session_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> equipment =
      GeneratedColumn<String>(
        'equipment',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($ProfilesTable.$converterequipmentn);
  static const VerificationMeta _dietTypeMeta = const VerificationMeta(
    'dietType',
  );
  @override
  late final GeneratedColumn<String> dietType = GeneratedColumn<String>(
    'diet_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mealsPerDayMeta = const VerificationMeta(
    'mealsPerDay',
  );
  @override
  late final GeneratedColumn<int> mealsPerDay = GeneratedColumn<int>(
    'meals_per_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    name,
    birthYear,
    birthMonth,
    sex,
    heightCm,
    units,
    dailyActivity,
    currentWorkoutDays,
    styles,
    planDays,
    sessionMinutes,
    level,
    equipment,
    dietType,
    mealsPerDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    } else if (isInserting) {
      context.missing(_birthYearMeta);
    }
    if (data.containsKey('birth_month')) {
      context.handle(
        _birthMonthMeta,
        birthMonth.isAcceptableOrUnknown(data['birth_month']!, _birthMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_birthMonthMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('daily_activity')) {
      context.handle(
        _dailyActivityMeta,
        dailyActivity.isAcceptableOrUnknown(
          data['daily_activity']!,
          _dailyActivityMeta,
        ),
      );
    }
    if (data.containsKey('current_workout_days')) {
      context.handle(
        _currentWorkoutDaysMeta,
        currentWorkoutDays.isAcceptableOrUnknown(
          data['current_workout_days']!,
          _currentWorkoutDaysMeta,
        ),
      );
    }
    if (data.containsKey('plan_days')) {
      context.handle(
        _planDaysMeta,
        planDays.isAcceptableOrUnknown(data['plan_days']!, _planDaysMeta),
      );
    }
    if (data.containsKey('session_minutes')) {
      context.handle(
        _sessionMinutesMeta,
        sessionMinutes.isAcceptableOrUnknown(
          data['session_minutes']!,
          _sessionMinutesMeta,
        ),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('diet_type')) {
      context.handle(
        _dietTypeMeta,
        dietType.isAcceptableOrUnknown(data['diet_type']!, _dietTypeMeta),
      );
    }
    if (data.containsKey('meals_per_day')) {
      context.handle(
        _mealsPerDayMeta,
        mealsPerDay.isAcceptableOrUnknown(
          data['meals_per_day']!,
          _mealsPerDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      )!,
      birthMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_month'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}units'],
      )!,
      dailyActivity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daily_activity'],
      ),
      currentWorkoutDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_workout_days'],
      ),
      styles: $ProfilesTable.$converterstylesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}styles'],
        ),
      ),
      planDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_days'],
      ),
      sessionMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_minutes'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      ),
      equipment: $ProfilesTable.$converterequipmentn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}equipment'],
        ),
      ),
      dietType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diet_type'],
      ),
      mealsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meals_per_day'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterstyles =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterstylesn =
      NullAwareTypeConverter.wrap($converterstyles);
  static TypeConverter<List<String>, String> $converterequipment =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterequipmentn =
      NullAwareTypeConverter.wrap($converterequipment);
}

class Profile extends DataClass implements Insertable<Profile> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String name;
  final int birthYear;
  final int birthMonth;
  final String sex;
  final double heightCm;
  final String units;
  final String? dailyActivity;
  final int? currentWorkoutDays;
  final List<String>? styles;
  final int? planDays;
  final int? sessionMinutes;
  final String? level;
  final List<String>? equipment;
  final String? dietType;
  final int? mealsPerDay;
  const Profile({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.name,
    required this.birthYear,
    required this.birthMonth,
    required this.sex,
    required this.heightCm,
    required this.units,
    this.dailyActivity,
    this.currentWorkoutDays,
    this.styles,
    this.planDays,
    this.sessionMinutes,
    this.level,
    this.equipment,
    this.dietType,
    this.mealsPerDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['name'] = Variable<String>(name);
    map['birth_year'] = Variable<int>(birthYear);
    map['birth_month'] = Variable<int>(birthMonth);
    map['sex'] = Variable<String>(sex);
    map['height_cm'] = Variable<double>(heightCm);
    map['units'] = Variable<String>(units);
    if (!nullToAbsent || dailyActivity != null) {
      map['daily_activity'] = Variable<String>(dailyActivity);
    }
    if (!nullToAbsent || currentWorkoutDays != null) {
      map['current_workout_days'] = Variable<int>(currentWorkoutDays);
    }
    if (!nullToAbsent || styles != null) {
      map['styles'] = Variable<String>(
        $ProfilesTable.$converterstylesn.toSql(styles),
      );
    }
    if (!nullToAbsent || planDays != null) {
      map['plan_days'] = Variable<int>(planDays);
    }
    if (!nullToAbsent || sessionMinutes != null) {
      map['session_minutes'] = Variable<int>(sessionMinutes);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<String>(level);
    }
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(
        $ProfilesTable.$converterequipmentn.toSql(equipment),
      );
    }
    if (!nullToAbsent || dietType != null) {
      map['diet_type'] = Variable<String>(dietType);
    }
    if (!nullToAbsent || mealsPerDay != null) {
      map['meals_per_day'] = Variable<int>(mealsPerDay);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      name: Value(name),
      birthYear: Value(birthYear),
      birthMonth: Value(birthMonth),
      sex: Value(sex),
      heightCm: Value(heightCm),
      units: Value(units),
      dailyActivity: dailyActivity == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyActivity),
      currentWorkoutDays: currentWorkoutDays == null && nullToAbsent
          ? const Value.absent()
          : Value(currentWorkoutDays),
      styles: styles == null && nullToAbsent
          ? const Value.absent()
          : Value(styles),
      planDays: planDays == null && nullToAbsent
          ? const Value.absent()
          : Value(planDays),
      sessionMinutes: sessionMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionMinutes),
      level: level == null && nullToAbsent
          ? const Value.absent()
          : Value(level),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      dietType: dietType == null && nullToAbsent
          ? const Value.absent()
          : Value(dietType),
      mealsPerDay: mealsPerDay == null && nullToAbsent
          ? const Value.absent()
          : Value(mealsPerDay),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      name: serializer.fromJson<String>(json['name']),
      birthYear: serializer.fromJson<int>(json['birthYear']),
      birthMonth: serializer.fromJson<int>(json['birthMonth']),
      sex: serializer.fromJson<String>(json['sex']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      units: serializer.fromJson<String>(json['units']),
      dailyActivity: serializer.fromJson<String?>(json['dailyActivity']),
      currentWorkoutDays: serializer.fromJson<int?>(json['currentWorkoutDays']),
      styles: serializer.fromJson<List<String>?>(json['styles']),
      planDays: serializer.fromJson<int?>(json['planDays']),
      sessionMinutes: serializer.fromJson<int?>(json['sessionMinutes']),
      level: serializer.fromJson<String?>(json['level']),
      equipment: serializer.fromJson<List<String>?>(json['equipment']),
      dietType: serializer.fromJson<String?>(json['dietType']),
      mealsPerDay: serializer.fromJson<int?>(json['mealsPerDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'name': serializer.toJson<String>(name),
      'birthYear': serializer.toJson<int>(birthYear),
      'birthMonth': serializer.toJson<int>(birthMonth),
      'sex': serializer.toJson<String>(sex),
      'heightCm': serializer.toJson<double>(heightCm),
      'units': serializer.toJson<String>(units),
      'dailyActivity': serializer.toJson<String?>(dailyActivity),
      'currentWorkoutDays': serializer.toJson<int?>(currentWorkoutDays),
      'styles': serializer.toJson<List<String>?>(styles),
      'planDays': serializer.toJson<int?>(planDays),
      'sessionMinutes': serializer.toJson<int?>(sessionMinutes),
      'level': serializer.toJson<String?>(level),
      'equipment': serializer.toJson<List<String>?>(equipment),
      'dietType': serializer.toJson<String?>(dietType),
      'mealsPerDay': serializer.toJson<int?>(mealsPerDay),
    };
  }

  Profile copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? name,
    int? birthYear,
    int? birthMonth,
    String? sex,
    double? heightCm,
    String? units,
    Value<String?> dailyActivity = const Value.absent(),
    Value<int?> currentWorkoutDays = const Value.absent(),
    Value<List<String>?> styles = const Value.absent(),
    Value<int?> planDays = const Value.absent(),
    Value<int?> sessionMinutes = const Value.absent(),
    Value<String?> level = const Value.absent(),
    Value<List<String>?> equipment = const Value.absent(),
    Value<String?> dietType = const Value.absent(),
    Value<int?> mealsPerDay = const Value.absent(),
  }) => Profile(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    name: name ?? this.name,
    birthYear: birthYear ?? this.birthYear,
    birthMonth: birthMonth ?? this.birthMonth,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    units: units ?? this.units,
    dailyActivity: dailyActivity.present
        ? dailyActivity.value
        : this.dailyActivity,
    currentWorkoutDays: currentWorkoutDays.present
        ? currentWorkoutDays.value
        : this.currentWorkoutDays,
    styles: styles.present ? styles.value : this.styles,
    planDays: planDays.present ? planDays.value : this.planDays,
    sessionMinutes: sessionMinutes.present
        ? sessionMinutes.value
        : this.sessionMinutes,
    level: level.present ? level.value : this.level,
    equipment: equipment.present ? equipment.value : this.equipment,
    dietType: dietType.present ? dietType.value : this.dietType,
    mealsPerDay: mealsPerDay.present ? mealsPerDay.value : this.mealsPerDay,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      name: data.name.present ? data.name.value : this.name,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      birthMonth: data.birthMonth.present
          ? data.birthMonth.value
          : this.birthMonth,
      sex: data.sex.present ? data.sex.value : this.sex,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      units: data.units.present ? data.units.value : this.units,
      dailyActivity: data.dailyActivity.present
          ? data.dailyActivity.value
          : this.dailyActivity,
      currentWorkoutDays: data.currentWorkoutDays.present
          ? data.currentWorkoutDays.value
          : this.currentWorkoutDays,
      styles: data.styles.present ? data.styles.value : this.styles,
      planDays: data.planDays.present ? data.planDays.value : this.planDays,
      sessionMinutes: data.sessionMinutes.present
          ? data.sessionMinutes.value
          : this.sessionMinutes,
      level: data.level.present ? data.level.value : this.level,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      dietType: data.dietType.present ? data.dietType.value : this.dietType,
      mealsPerDay: data.mealsPerDay.present
          ? data.mealsPerDay.value
          : this.mealsPerDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('units: $units, ')
          ..write('dailyActivity: $dailyActivity, ')
          ..write('currentWorkoutDays: $currentWorkoutDays, ')
          ..write('styles: $styles, ')
          ..write('planDays: $planDays, ')
          ..write('sessionMinutes: $sessionMinutes, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('dietType: $dietType, ')
          ..write('mealsPerDay: $mealsPerDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    name,
    birthYear,
    birthMonth,
    sex,
    heightCm,
    units,
    dailyActivity,
    currentWorkoutDays,
    styles,
    planDays,
    sessionMinutes,
    level,
    equipment,
    dietType,
    mealsPerDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.name == this.name &&
          other.birthYear == this.birthYear &&
          other.birthMonth == this.birthMonth &&
          other.sex == this.sex &&
          other.heightCm == this.heightCm &&
          other.units == this.units &&
          other.dailyActivity == this.dailyActivity &&
          other.currentWorkoutDays == this.currentWorkoutDays &&
          other.styles == this.styles &&
          other.planDays == this.planDays &&
          other.sessionMinutes == this.sessionMinutes &&
          other.level == this.level &&
          other.equipment == this.equipment &&
          other.dietType == this.dietType &&
          other.mealsPerDay == this.mealsPerDay);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> name;
  final Value<int> birthYear;
  final Value<int> birthMonth;
  final Value<String> sex;
  final Value<double> heightCm;
  final Value<String> units;
  final Value<String?> dailyActivity;
  final Value<int?> currentWorkoutDays;
  final Value<List<String>?> styles;
  final Value<int?> planDays;
  final Value<int?> sessionMinutes;
  final Value<String?> level;
  final Value<List<String>?> equipment;
  final Value<String?> dietType;
  final Value<int?> mealsPerDay;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.name = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.birthMonth = const Value.absent(),
    this.sex = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.units = const Value.absent(),
    this.dailyActivity = const Value.absent(),
    this.currentWorkoutDays = const Value.absent(),
    this.styles = const Value.absent(),
    this.planDays = const Value.absent(),
    this.sessionMinutes = const Value.absent(),
    this.level = const Value.absent(),
    this.equipment = const Value.absent(),
    this.dietType = const Value.absent(),
    this.mealsPerDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String name,
    required int birthYear,
    required int birthMonth,
    required String sex,
    required double heightCm,
    required String units,
    this.dailyActivity = const Value.absent(),
    this.currentWorkoutDays = const Value.absent(),
    this.styles = const Value.absent(),
    this.planDays = const Value.absent(),
    this.sessionMinutes = const Value.absent(),
    this.level = const Value.absent(),
    this.equipment = const Value.absent(),
    this.dietType = const Value.absent(),
    this.mealsPerDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       birthYear = Value(birthYear),
       birthMonth = Value(birthMonth),
       sex = Value(sex),
       heightCm = Value(heightCm),
       units = Value(units);
  static Insertable<Profile> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? name,
    Expression<int>? birthYear,
    Expression<int>? birthMonth,
    Expression<String>? sex,
    Expression<double>? heightCm,
    Expression<String>? units,
    Expression<String>? dailyActivity,
    Expression<int>? currentWorkoutDays,
    Expression<String>? styles,
    Expression<int>? planDays,
    Expression<int>? sessionMinutes,
    Expression<String>? level,
    Expression<String>? equipment,
    Expression<String>? dietType,
    Expression<int>? mealsPerDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (name != null) 'name': name,
      if (birthYear != null) 'birth_year': birthYear,
      if (birthMonth != null) 'birth_month': birthMonth,
      if (sex != null) 'sex': sex,
      if (heightCm != null) 'height_cm': heightCm,
      if (units != null) 'units': units,
      if (dailyActivity != null) 'daily_activity': dailyActivity,
      if (currentWorkoutDays != null)
        'current_workout_days': currentWorkoutDays,
      if (styles != null) 'styles': styles,
      if (planDays != null) 'plan_days': planDays,
      if (sessionMinutes != null) 'session_minutes': sessionMinutes,
      if (level != null) 'level': level,
      if (equipment != null) 'equipment': equipment,
      if (dietType != null) 'diet_type': dietType,
      if (mealsPerDay != null) 'meals_per_day': mealsPerDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? name,
    Value<int>? birthYear,
    Value<int>? birthMonth,
    Value<String>? sex,
    Value<double>? heightCm,
    Value<String>? units,
    Value<String?>? dailyActivity,
    Value<int?>? currentWorkoutDays,
    Value<List<String>?>? styles,
    Value<int?>? planDays,
    Value<int?>? sessionMinutes,
    Value<String?>? level,
    Value<List<String>?>? equipment,
    Value<String?>? dietType,
    Value<int?>? mealsPerDay,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      name: name ?? this.name,
      birthYear: birthYear ?? this.birthYear,
      birthMonth: birthMonth ?? this.birthMonth,
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      units: units ?? this.units,
      dailyActivity: dailyActivity ?? this.dailyActivity,
      currentWorkoutDays: currentWorkoutDays ?? this.currentWorkoutDays,
      styles: styles ?? this.styles,
      planDays: planDays ?? this.planDays,
      sessionMinutes: sessionMinutes ?? this.sessionMinutes,
      level: level ?? this.level,
      equipment: equipment ?? this.equipment,
      dietType: dietType ?? this.dietType,
      mealsPerDay: mealsPerDay ?? this.mealsPerDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (birthMonth.present) {
      map['birth_month'] = Variable<int>(birthMonth.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (dailyActivity.present) {
      map['daily_activity'] = Variable<String>(dailyActivity.value);
    }
    if (currentWorkoutDays.present) {
      map['current_workout_days'] = Variable<int>(currentWorkoutDays.value);
    }
    if (styles.present) {
      map['styles'] = Variable<String>(
        $ProfilesTable.$converterstylesn.toSql(styles.value),
      );
    }
    if (planDays.present) {
      map['plan_days'] = Variable<int>(planDays.value);
    }
    if (sessionMinutes.present) {
      map['session_minutes'] = Variable<int>(sessionMinutes.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(
        $ProfilesTable.$converterequipmentn.toSql(equipment.value),
      );
    }
    if (dietType.present) {
      map['diet_type'] = Variable<String>(dietType.value);
    }
    if (mealsPerDay.present) {
      map['meals_per_day'] = Variable<int>(mealsPerDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('sex: $sex, ')
          ..write('heightCm: $heightCm, ')
          ..write('units: $units, ')
          ..write('dailyActivity: $dailyActivity, ')
          ..write('currentWorkoutDays: $currentWorkoutDays, ')
          ..write('styles: $styles, ')
          ..write('planDays: $planDays, ')
          ..write('sessionMinutes: $sessionMinutes, ')
          ..write('level: $level, ')
          ..write('equipment: $equipment, ')
          ..write('dietType: $dietType, ')
          ..write('mealsPerDay: $mealsPerDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetKindMeta = const VerificationMeta(
    'targetKind',
  );
  @override
  late final GeneratedColumn<String> targetKind = GeneratedColumn<String>(
    'target_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startValueMeta = const VerificationMeta(
    'startValue',
  );
  @override
  late final GeneratedColumn<double> startValue = GeneratedColumn<double>(
    'start_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activatedAtMeta = const VerificationMeta(
    'activatedAt',
  );
  @override
  late final GeneratedColumn<String> activatedAt = GeneratedColumn<String>(
    'activated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    type,
    targetKind,
    targetValue,
    startValue,
    targetDate,
    activatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('target_kind')) {
      context.handle(
        _targetKindMeta,
        targetKind.isAcceptableOrUnknown(data['target_kind']!, _targetKindMeta),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('start_value')) {
      context.handle(
        _startValueMeta,
        startValue.isAcceptableOrUnknown(data['start_value']!, _startValueMeta),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('activated_at')) {
      context.handle(
        _activatedAtMeta,
        activatedAt.isAcceptableOrUnknown(
          data['activated_at']!,
          _activatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      targetKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_kind'],
      ),
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
      startValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_value'],
      ),
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      activatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activated_at'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String type;
  final String? targetKind;
  final double? targetValue;
  final double? startValue;
  final String? targetDate;
  final String activatedAt;
  const Goal({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.type,
    this.targetKind,
    this.targetValue,
    this.startValue,
    this.targetDate,
    required this.activatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || targetKind != null) {
      map['target_kind'] = Variable<String>(targetKind);
    }
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    if (!nullToAbsent || startValue != null) {
      map['start_value'] = Variable<double>(startValue);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    map['activated_at'] = Variable<String>(activatedAt);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      type: Value(type),
      targetKind: targetKind == null && nullToAbsent
          ? const Value.absent()
          : Value(targetKind),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      startValue: startValue == null && nullToAbsent
          ? const Value.absent()
          : Value(startValue),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      activatedAt: Value(activatedAt),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      type: serializer.fromJson<String>(json['type']),
      targetKind: serializer.fromJson<String?>(json['targetKind']),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
      startValue: serializer.fromJson<double?>(json['startValue']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      activatedAt: serializer.fromJson<String>(json['activatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'type': serializer.toJson<String>(type),
      'targetKind': serializer.toJson<String?>(targetKind),
      'targetValue': serializer.toJson<double?>(targetValue),
      'startValue': serializer.toJson<double?>(startValue),
      'targetDate': serializer.toJson<String?>(targetDate),
      'activatedAt': serializer.toJson<String>(activatedAt),
    };
  }

  Goal copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? type,
    Value<String?> targetKind = const Value.absent(),
    Value<double?> targetValue = const Value.absent(),
    Value<double?> startValue = const Value.absent(),
    Value<String?> targetDate = const Value.absent(),
    String? activatedAt,
  }) => Goal(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    type: type ?? this.type,
    targetKind: targetKind.present ? targetKind.value : this.targetKind,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    startValue: startValue.present ? startValue.value : this.startValue,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    activatedAt: activatedAt ?? this.activatedAt,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      type: data.type.present ? data.type.value : this.type,
      targetKind: data.targetKind.present
          ? data.targetKind.value
          : this.targetKind,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      startValue: data.startValue.present
          ? data.startValue.value
          : this.startValue,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      activatedAt: data.activatedAt.present
          ? data.activatedAt.value
          : this.activatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('type: $type, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetValue: $targetValue, ')
          ..write('startValue: $startValue, ')
          ..write('targetDate: $targetDate, ')
          ..write('activatedAt: $activatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    type,
    targetKind,
    targetValue,
    startValue,
    targetDate,
    activatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.type == this.type &&
          other.targetKind == this.targetKind &&
          other.targetValue == this.targetValue &&
          other.startValue == this.startValue &&
          other.targetDate == this.targetDate &&
          other.activatedAt == this.activatedAt);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> type;
  final Value<String?> targetKind;
  final Value<double?> targetValue;
  final Value<double?> startValue;
  final Value<String?> targetDate;
  final Value<String> activatedAt;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.type = const Value.absent(),
    this.targetKind = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.startValue = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.activatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String type,
    this.targetKind = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.startValue = const Value.absent(),
    this.targetDate = const Value.absent(),
    required String activatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       type = Value(type),
       activatedAt = Value(activatedAt);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? type,
    Expression<String>? targetKind,
    Expression<double>? targetValue,
    Expression<double>? startValue,
    Expression<String>? targetDate,
    Expression<String>? activatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (type != null) 'type': type,
      if (targetKind != null) 'target_kind': targetKind,
      if (targetValue != null) 'target_value': targetValue,
      if (startValue != null) 'start_value': startValue,
      if (targetDate != null) 'target_date': targetDate,
      if (activatedAt != null) 'activated_at': activatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? type,
    Value<String?>? targetKind,
    Value<double?>? targetValue,
    Value<double?>? startValue,
    Value<String?>? targetDate,
    Value<String>? activatedAt,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      type: type ?? this.type,
      targetKind: targetKind ?? this.targetKind,
      targetValue: targetValue ?? this.targetValue,
      startValue: startValue ?? this.startValue,
      targetDate: targetDate ?? this.targetDate,
      activatedAt: activatedAt ?? this.activatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (targetKind.present) {
      map['target_kind'] = Variable<String>(targetKind.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (startValue.present) {
      map['start_value'] = Variable<double>(startValue.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (activatedAt.present) {
      map['activated_at'] = Variable<String>(activatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('type: $type, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetValue: $targetValue, ')
          ..write('startValue: $startValue, ')
          ..write('targetDate: $targetDate, ')
          ..write('activatedAt: $activatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, Measurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredOnMeta = const VerificationMeta(
    'measuredOn',
  );
  @override
  late final GeneratedColumn<String> measuredOn = GeneratedColumn<String>(
    'measured_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<String> measuredAt = GeneratedColumn<String>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    kind,
    label,
    value,
    measuredOn,
    measuredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Measurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('measured_on')) {
      context.handle(
        _measuredOnMeta,
        measuredOn.isAcceptableOrUnknown(data['measured_on']!, _measuredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredOnMeta);
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Measurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Measurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      measuredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measured_on'],
      )!,
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measured_at'],
      )!,
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class Measurement extends DataClass implements Insertable<Measurement> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String kind;
  final String? label;
  final double value;
  final String measuredOn;
  final String measuredAt;
  const Measurement({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.kind,
    this.label,
    required this.value,
    required this.measuredOn,
    required this.measuredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['value'] = Variable<double>(value);
    map['measured_on'] = Variable<String>(measuredOn);
    map['measured_at'] = Variable<String>(measuredAt);
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      kind: Value(kind),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      value: Value(value),
      measuredOn: Value(measuredOn),
      measuredAt: Value(measuredAt),
    );
  }

  factory Measurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Measurement(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String?>(json['label']),
      value: serializer.fromJson<double>(json['value']),
      measuredOn: serializer.fromJson<String>(json['measuredOn']),
      measuredAt: serializer.fromJson<String>(json['measuredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String?>(label),
      'value': serializer.toJson<double>(value),
      'measuredOn': serializer.toJson<String>(measuredOn),
      'measuredAt': serializer.toJson<String>(measuredAt),
    };
  }

  Measurement copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? kind,
    Value<String?> label = const Value.absent(),
    double? value,
    String? measuredOn,
    String? measuredAt,
  }) => Measurement(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    kind: kind ?? this.kind,
    label: label.present ? label.value : this.label,
    value: value ?? this.value,
    measuredOn: measuredOn ?? this.measuredOn,
    measuredAt: measuredAt ?? this.measuredAt,
  );
  Measurement copyWithCompanion(MeasurementsCompanion data) {
    return Measurement(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      value: data.value.present ? data.value.value : this.value,
      measuredOn: data.measuredOn.present
          ? data.measuredOn.value
          : this.measuredOn,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Measurement(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('value: $value, ')
          ..write('measuredOn: $measuredOn, ')
          ..write('measuredAt: $measuredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    kind,
    label,
    value,
    measuredOn,
    measuredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Measurement &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.value == this.value &&
          other.measuredOn == this.measuredOn &&
          other.measuredAt == this.measuredAt);
}

class MeasurementsCompanion extends UpdateCompanion<Measurement> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> kind;
  final Value<String?> label;
  final Value<double> value;
  final Value<String> measuredOn;
  final Value<String> measuredAt;
  final Value<int> rowid;
  const MeasurementsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.value = const Value.absent(),
    this.measuredOn = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String kind,
    this.label = const Value.absent(),
    required double value,
    required String measuredOn,
    required String measuredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       kind = Value(kind),
       value = Value(value),
       measuredOn = Value(measuredOn),
       measuredAt = Value(measuredAt);
  static Insertable<Measurement> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<double>? value,
    Expression<String>? measuredOn,
    Expression<String>? measuredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (value != null) 'value': value,
      if (measuredOn != null) 'measured_on': measuredOn,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? kind,
    Value<String?>? label,
    Value<double>? value,
    Value<String>? measuredOn,
    Value<String>? measuredAt,
    Value<int>? rowid,
  }) {
    return MeasurementsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      value: value ?? this.value,
      measuredOn: measuredOn ?? this.measuredOn,
      measuredAt: measuredAt ?? this.measuredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (measuredOn.present) {
      map['measured_on'] = Variable<String>(measuredOn.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<String>(measuredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('value: $value, ')
          ..write('measuredOn: $measuredOn, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetsTable extends Targets with TableInfo<$TargetsTable, Target> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startValueMeta = const VerificationMeta(
    'startValue',
  );
  @override
  late final GeneratedColumn<double> startValue = GeneratedColumn<double>(
    'start_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setAtMeta = const VerificationMeta('setAt');
  @override
  late final GeneratedColumn<String> setAt = GeneratedColumn<String>(
    'set_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    kind,
    label,
    startValue,
    targetValue,
    targetDate,
    setAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Target> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('start_value')) {
      context.handle(
        _startValueMeta,
        startValue.isAcceptableOrUnknown(data['start_value']!, _startValueMeta),
      );
    } else if (isInserting) {
      context.missing(_startValueMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('set_at')) {
      context.handle(
        _setAtMeta,
        setAt.isAcceptableOrUnknown(data['set_at']!, _setAtMeta),
      );
    } else if (isInserting) {
      context.missing(_setAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Target map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Target(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      startValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_value'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      setAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_at'],
      )!,
    );
  }

  @override
  $TargetsTable createAlias(String alias) {
    return $TargetsTable(attachedDatabase, alias);
  }
}

class Target extends DataClass implements Insertable<Target> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String kind;
  final String? label;
  final double startValue;
  final double targetValue;
  final String? targetDate;
  final String setAt;
  const Target({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.kind,
    this.label,
    required this.startValue,
    required this.targetValue,
    this.targetDate,
    required this.setAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['start_value'] = Variable<double>(startValue);
    map['target_value'] = Variable<double>(targetValue);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    map['set_at'] = Variable<String>(setAt);
    return map;
  }

  TargetsCompanion toCompanion(bool nullToAbsent) {
    return TargetsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      kind: Value(kind),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      startValue: Value(startValue),
      targetValue: Value(targetValue),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      setAt: Value(setAt),
    );
  }

  factory Target.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Target(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String?>(json['label']),
      startValue: serializer.fromJson<double>(json['startValue']),
      targetValue: serializer.fromJson<double>(json['targetValue']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      setAt: serializer.fromJson<String>(json['setAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String?>(label),
      'startValue': serializer.toJson<double>(startValue),
      'targetValue': serializer.toJson<double>(targetValue),
      'targetDate': serializer.toJson<String?>(targetDate),
      'setAt': serializer.toJson<String>(setAt),
    };
  }

  Target copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? kind,
    Value<String?> label = const Value.absent(),
    double? startValue,
    double? targetValue,
    Value<String?> targetDate = const Value.absent(),
    String? setAt,
  }) => Target(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    kind: kind ?? this.kind,
    label: label.present ? label.value : this.label,
    startValue: startValue ?? this.startValue,
    targetValue: targetValue ?? this.targetValue,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    setAt: setAt ?? this.setAt,
  );
  Target copyWithCompanion(TargetsCompanion data) {
    return Target(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      startValue: data.startValue.present
          ? data.startValue.value
          : this.startValue,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      setAt: data.setAt.present ? data.setAt.value : this.setAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Target(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('startValue: $startValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('targetDate: $targetDate, ')
          ..write('setAt: $setAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    kind,
    label,
    startValue,
    targetValue,
    targetDate,
    setAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Target &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.startValue == this.startValue &&
          other.targetValue == this.targetValue &&
          other.targetDate == this.targetDate &&
          other.setAt == this.setAt);
}

class TargetsCompanion extends UpdateCompanion<Target> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> kind;
  final Value<String?> label;
  final Value<double> startValue;
  final Value<double> targetValue;
  final Value<String?> targetDate;
  final Value<String> setAt;
  final Value<int> rowid;
  const TargetsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.startValue = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.setAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String kind,
    this.label = const Value.absent(),
    required double startValue,
    required double targetValue,
    this.targetDate = const Value.absent(),
    required String setAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       kind = Value(kind),
       startValue = Value(startValue),
       targetValue = Value(targetValue),
       setAt = Value(setAt);
  static Insertable<Target> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<double>? startValue,
    Expression<double>? targetValue,
    Expression<String>? targetDate,
    Expression<String>? setAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (startValue != null) 'start_value': startValue,
      if (targetValue != null) 'target_value': targetValue,
      if (targetDate != null) 'target_date': targetDate,
      if (setAt != null) 'set_at': setAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? kind,
    Value<String?>? label,
    Value<double>? startValue,
    Value<double>? targetValue,
    Value<String?>? targetDate,
    Value<String>? setAt,
    Value<int>? rowid,
  }) {
    return TargetsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      startValue: startValue ?? this.startValue,
      targetValue: targetValue ?? this.targetValue,
      targetDate: targetDate ?? this.targetDate,
      setAt: setAt ?? this.setAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (startValue.present) {
      map['start_value'] = Variable<double>(startValue.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (setAt.present) {
      map['set_at'] = Variable<String>(setAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('startValue: $startValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('targetDate: $targetDate, ')
          ..write('setAt: $setAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentsTable extends Consents with TableInfo<$ConsentsTable, Consent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordingVersionMeta = const VerificationMeta(
    'wordingVersion',
  );
  @override
  late final GeneratedColumn<String> wordingVersion = GeneratedColumn<String>(
    'wording_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _agreedAtMeta = const VerificationMeta(
    'agreedAt',
  );
  @override
  late final GeneratedColumn<String> agreedAt = GeneratedColumn<String>(
    'agreed_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _withdrawnAtMeta = const VerificationMeta(
    'withdrawnAt',
  );
  @override
  late final GeneratedColumn<String> withdrawnAt = GeneratedColumn<String>(
    'withdrawn_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    purpose,
    wordingVersion,
    agreedAt,
    withdrawnAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Consent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('wording_version')) {
      context.handle(
        _wordingVersionMeta,
        wordingVersion.isAcceptableOrUnknown(
          data['wording_version']!,
          _wordingVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wordingVersionMeta);
    }
    if (data.containsKey('agreed_at')) {
      context.handle(
        _agreedAtMeta,
        agreedAt.isAcceptableOrUnknown(data['agreed_at']!, _agreedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_agreedAtMeta);
    }
    if (data.containsKey('withdrawn_at')) {
      context.handle(
        _withdrawnAtMeta,
        withdrawnAt.isAcceptableOrUnknown(
          data['withdrawn_at']!,
          _withdrawnAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Consent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Consent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      wordingVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wording_version'],
      )!,
      agreedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agreed_at'],
      )!,
      withdrawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}withdrawn_at'],
      ),
    );
  }

  @override
  $ConsentsTable createAlias(String alias) {
    return $ConsentsTable(attachedDatabase, alias);
  }
}

class Consent extends DataClass implements Insertable<Consent> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String purpose;
  final String wordingVersion;
  final String agreedAt;
  final String? withdrawnAt;
  const Consent({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.purpose,
    required this.wordingVersion,
    required this.agreedAt,
    this.withdrawnAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['purpose'] = Variable<String>(purpose);
    map['wording_version'] = Variable<String>(wordingVersion);
    map['agreed_at'] = Variable<String>(agreedAt);
    if (!nullToAbsent || withdrawnAt != null) {
      map['withdrawn_at'] = Variable<String>(withdrawnAt);
    }
    return map;
  }

  ConsentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      purpose: Value(purpose),
      wordingVersion: Value(wordingVersion),
      agreedAt: Value(agreedAt),
      withdrawnAt: withdrawnAt == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawnAt),
    );
  }

  factory Consent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Consent(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      purpose: serializer.fromJson<String>(json['purpose']),
      wordingVersion: serializer.fromJson<String>(json['wordingVersion']),
      agreedAt: serializer.fromJson<String>(json['agreedAt']),
      withdrawnAt: serializer.fromJson<String?>(json['withdrawnAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'purpose': serializer.toJson<String>(purpose),
      'wordingVersion': serializer.toJson<String>(wordingVersion),
      'agreedAt': serializer.toJson<String>(agreedAt),
      'withdrawnAt': serializer.toJson<String?>(withdrawnAt),
    };
  }

  Consent copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? purpose,
    String? wordingVersion,
    String? agreedAt,
    Value<String?> withdrawnAt = const Value.absent(),
  }) => Consent(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    purpose: purpose ?? this.purpose,
    wordingVersion: wordingVersion ?? this.wordingVersion,
    agreedAt: agreedAt ?? this.agreedAt,
    withdrawnAt: withdrawnAt.present ? withdrawnAt.value : this.withdrawnAt,
  );
  Consent copyWithCompanion(ConsentsCompanion data) {
    return Consent(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      wordingVersion: data.wordingVersion.present
          ? data.wordingVersion.value
          : this.wordingVersion,
      agreedAt: data.agreedAt.present ? data.agreedAt.value : this.agreedAt,
      withdrawnAt: data.withdrawnAt.present
          ? data.withdrawnAt.value
          : this.withdrawnAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Consent(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('purpose: $purpose, ')
          ..write('wordingVersion: $wordingVersion, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('withdrawnAt: $withdrawnAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    purpose,
    wordingVersion,
    agreedAt,
    withdrawnAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Consent &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.purpose == this.purpose &&
          other.wordingVersion == this.wordingVersion &&
          other.agreedAt == this.agreedAt &&
          other.withdrawnAt == this.withdrawnAt);
}

class ConsentsCompanion extends UpdateCompanion<Consent> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> purpose;
  final Value<String> wordingVersion;
  final Value<String> agreedAt;
  final Value<String?> withdrawnAt;
  final Value<int> rowid;
  const ConsentsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.purpose = const Value.absent(),
    this.wordingVersion = const Value.absent(),
    this.agreedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String purpose,
    required String wordingVersion,
    required String agreedAt,
    this.withdrawnAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       purpose = Value(purpose),
       wordingVersion = Value(wordingVersion),
       agreedAt = Value(agreedAt);
  static Insertable<Consent> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? purpose,
    Expression<String>? wordingVersion,
    Expression<String>? agreedAt,
    Expression<String>? withdrawnAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (purpose != null) 'purpose': purpose,
      if (wordingVersion != null) 'wording_version': wordingVersion,
      if (agreedAt != null) 'agreed_at': agreedAt,
      if (withdrawnAt != null) 'withdrawn_at': withdrawnAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? purpose,
    Value<String>? wordingVersion,
    Value<String>? agreedAt,
    Value<String?>? withdrawnAt,
    Value<int>? rowid,
  }) {
    return ConsentsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      purpose: purpose ?? this.purpose,
      wordingVersion: wordingVersion ?? this.wordingVersion,
      agreedAt: agreedAt ?? this.agreedAt,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (wordingVersion.present) {
      map['wording_version'] = Variable<String>(wordingVersion.value);
    }
    if (agreedAt.present) {
      map['agreed_at'] = Variable<String>(agreedAt.value);
    }
    if (withdrawnAt.present) {
      map['withdrawn_at'] = Variable<String>(withdrawnAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('purpose: $purpose, ')
          ..write('wordingVersion: $wordingVersion, ')
          ..write('agreedAt: $agreedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntitlementsTable extends Entitlements
    with TableInfo<$EntitlementsTable, Entitlement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntitlementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _trialEndsAtMeta = const VerificationMeta(
    'trialEndsAt',
  );
  @override
  late final GeneratedColumn<String> trialEndsAt = GeneratedColumn<String>(
    'trial_ends_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renewsAtMeta = const VerificationMeta(
    'renewsAt',
  );
  @override
  late final GeneratedColumn<String> renewsAt = GeneratedColumn<String>(
    'renews_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    trialEndsAt,
    status,
    renewsAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entitlements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entitlement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('trial_ends_at')) {
      context.handle(
        _trialEndsAtMeta,
        trialEndsAt.isAcceptableOrUnknown(
          data['trial_ends_at']!,
          _trialEndsAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trialEndsAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('renews_at')) {
      context.handle(
        _renewsAtMeta,
        renewsAt.isAcceptableOrUnknown(data['renews_at']!, _renewsAtMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entitlement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entitlement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      trialEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trial_ends_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      renewsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renews_at'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $EntitlementsTable createAlias(String alias) {
    return $EntitlementsTable(attachedDatabase, alias);
  }
}

class Entitlement extends DataClass implements Insertable<Entitlement> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String trialEndsAt;
  final String status;
  final String? renewsAt;
  final String? source;
  const Entitlement({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.trialEndsAt,
    required this.status,
    this.renewsAt,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['trial_ends_at'] = Variable<String>(trialEndsAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || renewsAt != null) {
      map['renews_at'] = Variable<String>(renewsAt);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  EntitlementsCompanion toCompanion(bool nullToAbsent) {
    return EntitlementsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      trialEndsAt: Value(trialEndsAt),
      status: Value(status),
      renewsAt: renewsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(renewsAt),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory Entitlement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entitlement(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      trialEndsAt: serializer.fromJson<String>(json['trialEndsAt']),
      status: serializer.fromJson<String>(json['status']),
      renewsAt: serializer.fromJson<String?>(json['renewsAt']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'trialEndsAt': serializer.toJson<String>(trialEndsAt),
      'status': serializer.toJson<String>(status),
      'renewsAt': serializer.toJson<String?>(renewsAt),
      'source': serializer.toJson<String?>(source),
    };
  }

  Entitlement copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? trialEndsAt,
    String? status,
    Value<String?> renewsAt = const Value.absent(),
    Value<String?> source = const Value.absent(),
  }) => Entitlement(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    trialEndsAt: trialEndsAt ?? this.trialEndsAt,
    status: status ?? this.status,
    renewsAt: renewsAt.present ? renewsAt.value : this.renewsAt,
    source: source.present ? source.value : this.source,
  );
  Entitlement copyWithCompanion(EntitlementsCompanion data) {
    return Entitlement(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      trialEndsAt: data.trialEndsAt.present
          ? data.trialEndsAt.value
          : this.trialEndsAt,
      status: data.status.present ? data.status.value : this.status,
      renewsAt: data.renewsAt.present ? data.renewsAt.value : this.renewsAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entitlement(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('trialEndsAt: $trialEndsAt, ')
          ..write('status: $status, ')
          ..write('renewsAt: $renewsAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, editedAt, rev, trialEndsAt, status, renewsAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entitlement &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.trialEndsAt == this.trialEndsAt &&
          other.status == this.status &&
          other.renewsAt == this.renewsAt &&
          other.source == this.source);
}

class EntitlementsCompanion extends UpdateCompanion<Entitlement> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> trialEndsAt;
  final Value<String> status;
  final Value<String?> renewsAt;
  final Value<String?> source;
  final Value<int> rowid;
  const EntitlementsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.trialEndsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.renewsAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntitlementsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String trialEndsAt,
    required String status,
    this.renewsAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       trialEndsAt = Value(trialEndsAt),
       status = Value(status);
  static Insertable<Entitlement> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? trialEndsAt,
    Expression<String>? status,
    Expression<String>? renewsAt,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (trialEndsAt != null) 'trial_ends_at': trialEndsAt,
      if (status != null) 'status': status,
      if (renewsAt != null) 'renews_at': renewsAt,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntitlementsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? trialEndsAt,
    Value<String>? status,
    Value<String?>? renewsAt,
    Value<String?>? source,
    Value<int>? rowid,
  }) {
    return EntitlementsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      trialEndsAt: trialEndsAt ?? this.trialEndsAt,
      status: status ?? this.status,
      renewsAt: renewsAt ?? this.renewsAt,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (trialEndsAt.present) {
      map['trial_ends_at'] = Variable<String>(trialEndsAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (renewsAt.present) {
      map['renews_at'] = Variable<String>(renewsAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntitlementsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('trialEndsAt: $trialEndsAt, ')
          ..write('status: $status, ')
          ..write('renewsAt: $renewsAt, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordTableMeta = const VerificationMeta(
    'recordTable',
  );
  @override
  late final GeneratedColumn<String> recordTable = GeneratedColumn<String>(
    'record_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<String> editedAt = GeneratedColumn<String>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    recordTable,
    recordId,
    changeId,
    deleted,
    editedAt,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('record_table')) {
      context.handle(
        _recordTableMeta,
        recordTable.isAcceptableOrUnknown(
          data['record_table']!,
          _recordTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordTable, recordId};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      recordTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_table'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_at'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final String recordTable;
  final String recordId;

  /// New for every edit, so an answer about an older edit cannot clear a
  /// newer one.
  final String changeId;
  final bool deleted;
  final String editedAt;

  /// Why the server refused this edit. It is not sent again until it changes.
  final String? error;
  const OutboxEntry({
    required this.recordTable,
    required this.recordId,
    required this.changeId,
    required this.deleted,
    required this.editedAt,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['record_table'] = Variable<String>(recordTable);
    map['record_id'] = Variable<String>(recordId);
    map['change_id'] = Variable<String>(changeId);
    map['deleted'] = Variable<bool>(deleted);
    map['edited_at'] = Variable<String>(editedAt);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      recordTable: Value(recordTable),
      recordId: Value(recordId),
      changeId: Value(changeId),
      deleted: Value(deleted),
      editedAt: Value(editedAt),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      recordTable: serializer.fromJson<String>(json['recordTable']),
      recordId: serializer.fromJson<String>(json['recordId']),
      changeId: serializer.fromJson<String>(json['changeId']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordTable': serializer.toJson<String>(recordTable),
      'recordId': serializer.toJson<String>(recordId),
      'changeId': serializer.toJson<String>(changeId),
      'deleted': serializer.toJson<bool>(deleted),
      'editedAt': serializer.toJson<String>(editedAt),
      'error': serializer.toJson<String?>(error),
    };
  }

  OutboxEntry copyWith({
    String? recordTable,
    String? recordId,
    String? changeId,
    bool? deleted,
    String? editedAt,
    Value<String?> error = const Value.absent(),
  }) => OutboxEntry(
    recordTable: recordTable ?? this.recordTable,
    recordId: recordId ?? this.recordId,
    changeId: changeId ?? this.changeId,
    deleted: deleted ?? this.deleted,
    editedAt: editedAt ?? this.editedAt,
    error: error.present ? error.value : this.error,
  );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      recordTable: data.recordTable.present
          ? data.recordTable.value
          : this.recordTable,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('recordTable: $recordTable, ')
          ..write('recordId: $recordId, ')
          ..write('changeId: $changeId, ')
          ..write('deleted: $deleted, ')
          ..write('editedAt: $editedAt, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(recordTable, recordId, changeId, deleted, editedAt, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.recordTable == this.recordTable &&
          other.recordId == this.recordId &&
          other.changeId == this.changeId &&
          other.deleted == this.deleted &&
          other.editedAt == this.editedAt &&
          other.error == this.error);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> recordTable;
  final Value<String> recordId;
  final Value<String> changeId;
  final Value<bool> deleted;
  final Value<String> editedAt;
  final Value<String?> error;
  final Value<int> rowid;
  const OutboxCompanion({
    this.recordTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.changeId = const Value.absent(),
    this.deleted = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String recordTable,
    required String recordId,
    required String changeId,
    required bool deleted,
    required String editedAt,
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : recordTable = Value(recordTable),
       recordId = Value(recordId),
       changeId = Value(changeId),
       deleted = Value(deleted),
       editedAt = Value(editedAt);
  static Insertable<OutboxEntry> custom({
    Expression<String>? recordTable,
    Expression<String>? recordId,
    Expression<String>? changeId,
    Expression<bool>? deleted,
    Expression<String>? editedAt,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordTable != null) 'record_table': recordTable,
      if (recordId != null) 'record_id': recordId,
      if (changeId != null) 'change_id': changeId,
      if (deleted != null) 'deleted': deleted,
      if (editedAt != null) 'edited_at': editedAt,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? recordTable,
    Value<String>? recordId,
    Value<String>? changeId,
    Value<bool>? deleted,
    Value<String>? editedAt,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      recordTable: recordTable ?? this.recordTable,
      recordId: recordId ?? this.recordId,
      changeId: changeId ?? this.changeId,
      deleted: deleted ?? this.deleted,
      editedAt: editedAt ?? this.editedAt,
      error: error ?? this.error,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordTable.present) {
      map['record_table'] = Variable<String>(recordTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<String>(editedAt.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('recordTable: $recordTable, ')
          ..write('recordId: $recordId, ')
          ..write('changeId: $changeId, ')
          ..write('deleted: $deleted, ')
          ..write('editedAt: $editedAt, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final String key;
  final String value;
  const SyncStateData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(key: Value(key), value: Value(value));
  }

  factory SyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateData copyWith({String? key, String? value}) =>
      SyncStateData(key: key ?? this.key, value: value ?? this.value);
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncStateData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $TargetsTable targets = $TargetsTable(this);
  late final $ConsentsTable consents = $ConsentsTable(this);
  late final $EntitlementsTable entitlements = $EntitlementsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final Index measurementsByKind = Index(
    'measurements_by_kind',
    'CREATE INDEX measurements_by_kind ON measurements (kind, measured_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    goals,
    measurements,
    targets,
    consents,
    entitlements,
    outbox,
    syncState,
    measurementsByKind,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}
