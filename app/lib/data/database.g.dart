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
  static const VerificationMeta _gymProgramMeta = const VerificationMeta(
    'gymProgram',
  );
  @override
  late final GeneratedColumn<String> gymProgram = GeneratedColumn<String>(
    'gym_program',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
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
    gymProgram,
    country,
    timeZone,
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
    if (data.containsKey('gym_program')) {
      context.handle(
        _gymProgramMeta,
        gymProgram.isAcceptableOrUnknown(data['gym_program']!, _gymProgramMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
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
      gymProgram: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gym_program'],
      ),
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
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
  final String? gymProgram;
  final String? country;
  final String? timeZone;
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
    this.gymProgram,
    this.country,
    this.timeZone,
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
    if (!nullToAbsent || gymProgram != null) {
      map['gym_program'] = Variable<String>(gymProgram);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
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
      gymProgram: gymProgram == null && nullToAbsent
          ? const Value.absent()
          : Value(gymProgram),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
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
      gymProgram: serializer.fromJson<String?>(json['gymProgram']),
      country: serializer.fromJson<String?>(json['country']),
      timeZone: serializer.fromJson<String?>(json['timeZone']),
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
      'gymProgram': serializer.toJson<String?>(gymProgram),
      'country': serializer.toJson<String?>(country),
      'timeZone': serializer.toJson<String?>(timeZone),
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
    Value<String?> gymProgram = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> timeZone = const Value.absent(),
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
    gymProgram: gymProgram.present ? gymProgram.value : this.gymProgram,
    country: country.present ? country.value : this.country,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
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
      gymProgram: data.gymProgram.present
          ? data.gymProgram.value
          : this.gymProgram,
      country: data.country.present ? data.country.value : this.country,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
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
          ..write('mealsPerDay: $mealsPerDay, ')
          ..write('gymProgram: $gymProgram, ')
          ..write('country: $country, ')
          ..write('timeZone: $timeZone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    gymProgram,
    country,
    timeZone,
  ]);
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
          other.mealsPerDay == this.mealsPerDay &&
          other.gymProgram == this.gymProgram &&
          other.country == this.country &&
          other.timeZone == this.timeZone);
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
  final Value<String?> gymProgram;
  final Value<String?> country;
  final Value<String?> timeZone;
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
    this.gymProgram = const Value.absent(),
    this.country = const Value.absent(),
    this.timeZone = const Value.absent(),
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
    this.gymProgram = const Value.absent(),
    this.country = const Value.absent(),
    this.timeZone = const Value.absent(),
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
    Expression<String>? gymProgram,
    Expression<String>? country,
    Expression<String>? timeZone,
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
      if (gymProgram != null) 'gym_program': gymProgram,
      if (country != null) 'country': country,
      if (timeZone != null) 'time_zone': timeZone,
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
    Value<String?>? gymProgram,
    Value<String?>? country,
    Value<String?>? timeZone,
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
      gymProgram: gymProgram ?? this.gymProgram,
      country: country ?? this.country,
      timeZone: timeZone ?? this.timeZone,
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
    if (gymProgram.present) {
      map['gym_program'] = Variable<String>(gymProgram.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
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
          ..write('gymProgram: $gymProgram, ')
          ..write('country: $country, ')
          ..write('timeZone: $timeZone, ')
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
  static const VerificationMeta _willRenewMeta = const VerificationMeta(
    'willRenew',
  );
  @override
  late final GeneratedColumn<int> willRenew = GeneratedColumn<int>(
    'will_renew',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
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
    willRenew,
    period,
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
    if (data.containsKey('will_renew')) {
      context.handle(
        _willRenewMeta,
        willRenew.isAcceptableOrUnknown(data['will_renew']!, _willRenewMeta),
      );
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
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
      willRenew: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}will_renew'],
      ),
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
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
  final int? willRenew;
  final String? period;
  const Entitlement({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.trialEndsAt,
    required this.status,
    this.renewsAt,
    this.source,
    this.willRenew,
    this.period,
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
    if (!nullToAbsent || willRenew != null) {
      map['will_renew'] = Variable<int>(willRenew);
    }
    if (!nullToAbsent || period != null) {
      map['period'] = Variable<String>(period);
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
      willRenew: willRenew == null && nullToAbsent
          ? const Value.absent()
          : Value(willRenew),
      period: period == null && nullToAbsent
          ? const Value.absent()
          : Value(period),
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
      willRenew: serializer.fromJson<int?>(json['willRenew']),
      period: serializer.fromJson<String?>(json['period']),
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
      'willRenew': serializer.toJson<int?>(willRenew),
      'period': serializer.toJson<String?>(period),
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
    Value<int?> willRenew = const Value.absent(),
    Value<String?> period = const Value.absent(),
  }) => Entitlement(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    trialEndsAt: trialEndsAt ?? this.trialEndsAt,
    status: status ?? this.status,
    renewsAt: renewsAt.present ? renewsAt.value : this.renewsAt,
    source: source.present ? source.value : this.source,
    willRenew: willRenew.present ? willRenew.value : this.willRenew,
    period: period.present ? period.value : this.period,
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
      willRenew: data.willRenew.present ? data.willRenew.value : this.willRenew,
      period: data.period.present ? data.period.value : this.period,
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
          ..write('source: $source, ')
          ..write('willRenew: $willRenew, ')
          ..write('period: $period')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    trialEndsAt,
    status,
    renewsAt,
    source,
    willRenew,
    period,
  );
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
          other.source == this.source &&
          other.willRenew == this.willRenew &&
          other.period == this.period);
}

class EntitlementsCompanion extends UpdateCompanion<Entitlement> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> trialEndsAt;
  final Value<String> status;
  final Value<String?> renewsAt;
  final Value<String?> source;
  final Value<int?> willRenew;
  final Value<String?> period;
  final Value<int> rowid;
  const EntitlementsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.trialEndsAt = const Value.absent(),
    this.status = const Value.absent(),
    this.renewsAt = const Value.absent(),
    this.source = const Value.absent(),
    this.willRenew = const Value.absent(),
    this.period = const Value.absent(),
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
    this.willRenew = const Value.absent(),
    this.period = const Value.absent(),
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
    Expression<int>? willRenew,
    Expression<String>? period,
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
      if (willRenew != null) 'will_renew': willRenew,
      if (period != null) 'period': period,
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
    Value<int?>? willRenew,
    Value<String?>? period,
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
      willRenew: willRenew ?? this.willRenew,
      period: period ?? this.period,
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
    if (willRenew.present) {
      map['will_renew'] = Variable<int>(willRenew.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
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
          ..write('willRenew: $willRenew, ')
          ..write('period: $period, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlansTable extends Plans with TableInfo<$PlansTable, Plan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsMeta = const VerificationMeta(
    'settings',
  );
  @override
  late final GeneratedColumn<String> settings = GeneratedColumn<String>(
    'settings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<int> rulesVersion = GeneratedColumn<int>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    source,
    weekStart,
    settings,
    rulesVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Plan> instance, {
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('settings')) {
      context.handle(
        _settingsMeta,
        settings.isAcceptableOrUnknown(data['settings']!, _settingsMeta),
      );
    } else if (isInserting) {
      context.missing(_settingsMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rulesVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Plan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plan(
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
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      settings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings'],
      )!,
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rules_version'],
      )!,
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }
}

class Plan extends DataClass implements Insertable<Plan> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String source;
  final String weekStart;
  final String settings;
  final int rulesVersion;
  const Plan({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.source,
    required this.weekStart,
    required this.settings,
    required this.rulesVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['source'] = Variable<String>(source);
    map['week_start'] = Variable<String>(weekStart);
    map['settings'] = Variable<String>(settings);
    map['rules_version'] = Variable<int>(rulesVersion);
    return map;
  }

  PlansCompanion toCompanion(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      source: Value(source),
      weekStart: Value(weekStart),
      settings: Value(settings),
      rulesVersion: Value(rulesVersion),
    );
  }

  factory Plan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plan(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      source: serializer.fromJson<String>(json['source']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      settings: serializer.fromJson<String>(json['settings']),
      rulesVersion: serializer.fromJson<int>(json['rulesVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'source': serializer.toJson<String>(source),
      'weekStart': serializer.toJson<String>(weekStart),
      'settings': serializer.toJson<String>(settings),
      'rulesVersion': serializer.toJson<int>(rulesVersion),
    };
  }

  Plan copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? source,
    String? weekStart,
    String? settings,
    int? rulesVersion,
  }) => Plan(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    source: source ?? this.source,
    weekStart: weekStart ?? this.weekStart,
    settings: settings ?? this.settings,
    rulesVersion: rulesVersion ?? this.rulesVersion,
  );
  Plan copyWithCompanion(PlansCompanion data) {
    return Plan(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      source: data.source.present ? data.source.value : this.source,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      settings: data.settings.present ? data.settings.value : this.settings,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plan(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('source: $source, ')
          ..write('weekStart: $weekStart, ')
          ..write('settings: $settings, ')
          ..write('rulesVersion: $rulesVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, editedAt, rev, source, weekStart, settings, rulesVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plan &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.source == this.source &&
          other.weekStart == this.weekStart &&
          other.settings == this.settings &&
          other.rulesVersion == this.rulesVersion);
}

class PlansCompanion extends UpdateCompanion<Plan> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> source;
  final Value<String> weekStart;
  final Value<String> settings;
  final Value<int> rulesVersion;
  final Value<int> rowid;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.source = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.settings = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlansCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String source,
    required String weekStart,
    required String settings,
    required int rulesVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       source = Value(source),
       weekStart = Value(weekStart),
       settings = Value(settings),
       rulesVersion = Value(rulesVersion);
  static Insertable<Plan> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? source,
    Expression<String>? weekStart,
    Expression<String>? settings,
    Expression<int>? rulesVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (source != null) 'source': source,
      if (weekStart != null) 'week_start': weekStart,
      if (settings != null) 'settings': settings,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlansCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? source,
    Value<String>? weekStart,
    Value<String>? settings,
    Value<int>? rulesVersion,
    Value<int>? rowid,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      source: source ?? this.source,
      weekStart: weekStart ?? this.weekStart,
      settings: settings ?? this.settings,
      rulesVersion: rulesVersion ?? this.rulesVersion,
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
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (settings.present) {
      map['settings'] = Variable<String>(settings.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<int>(rulesVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('source: $source, ')
          ..write('weekStart: $weekStart, ')
          ..write('settings: $settings, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanSessionsTable extends PlanSessions
    with TableInfo<$PlanSessionsTable, PlanSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    planId,
    day,
    kind,
    title,
    minutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanSession> instance, {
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
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanSession(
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
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $PlanSessionsTable createAlias(String alias) {
    return $PlanSessionsTable(attachedDatabase, alias);
  }
}

class PlanSession extends DataClass implements Insertable<PlanSession> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String planId;
  final String day;
  final String kind;
  final String title;
  final int minutes;
  const PlanSession({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.planId,
    required this.day,
    required this.kind,
    required this.title,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['plan_id'] = Variable<String>(planId);
    map['day'] = Variable<String>(day);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  PlanSessionsCompanion toCompanion(bool nullToAbsent) {
    return PlanSessionsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      planId: Value(planId),
      day: Value(day),
      kind: Value(kind),
      title: Value(title),
      minutes: Value(minutes),
    );
  }

  factory PlanSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanSession(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      planId: serializer.fromJson<String>(json['planId']),
      day: serializer.fromJson<String>(json['day']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'planId': serializer.toJson<String>(planId),
      'day': serializer.toJson<String>(day),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  PlanSession copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? planId,
    String? day,
    String? kind,
    String? title,
    int? minutes,
  }) => PlanSession(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    planId: planId ?? this.planId,
    day: day ?? this.day,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    minutes: minutes ?? this.minutes,
  );
  PlanSession copyWithCompanion(PlanSessionsCompanion data) {
    return PlanSession(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      planId: data.planId.present ? data.planId.value : this.planId,
      day: data.day.present ? data.day.value : this.day,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanSession(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planId: $planId, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, editedAt, rev, planId, day, kind, title, minutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanSession &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.planId == this.planId &&
          other.day == this.day &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.minutes == this.minutes);
}

class PlanSessionsCompanion extends UpdateCompanion<PlanSession> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> planId;
  final Value<String> day;
  final Value<String> kind;
  final Value<String> title;
  final Value<int> minutes;
  final Value<int> rowid;
  const PlanSessionsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.planId = const Value.absent(),
    this.day = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.minutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanSessionsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String planId,
    required String day,
    required String kind,
    required String title,
    required int minutes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       planId = Value(planId),
       day = Value(day),
       kind = Value(kind),
       title = Value(title),
       minutes = Value(minutes);
  static Insertable<PlanSession> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? planId,
    Expression<String>? day,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<int>? minutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (planId != null) 'plan_id': planId,
      if (day != null) 'day': day,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (minutes != null) 'minutes': minutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? planId,
    Value<String>? day,
    Value<String>? kind,
    Value<String>? title,
    Value<int>? minutes,
    Value<int>? rowid,
  }) {
    return PlanSessionsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      planId: planId ?? this.planId,
      day: day ?? this.day,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      minutes: minutes ?? this.minutes,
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
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanSessionsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planId: $planId, ')
          ..write('day: $day, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('minutes: $minutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanSessionItemsTable extends PlanSessionItems
    with TableInfo<$PlanSessionItemsTable, PlanItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanSessionItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planSessionIdMeta = const VerificationMeta(
    'planSessionId',
  );
  @override
  late final GeneratedColumn<String> planSessionId = GeneratedColumn<String>(
    'plan_session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockMeta = const VerificationMeta('block');
  @override
  late final GeneratedColumn<String> block = GeneratedColumn<String>(
    'block',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _swappedFromMeta = const VerificationMeta(
    'swappedFrom',
  );
  @override
  late final GeneratedColumn<String> swappedFrom = GeneratedColumn<String>(
    'swapped_from',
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
    planSessionId,
    block,
    position,
    exerciseId,
    sets,
    reps,
    seconds,
    restSeconds,
    swappedFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_session_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanItem> instance, {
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
    if (data.containsKey('plan_session_id')) {
      context.handle(
        _planSessionIdMeta,
        planSessionId.isAcceptableOrUnknown(
          data['plan_session_id']!,
          _planSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_planSessionIdMeta);
    }
    if (data.containsKey('block')) {
      context.handle(
        _blockMeta,
        block.isAcceptableOrUnknown(data['block']!, _blockMeta),
      );
    } else if (isInserting) {
      context.missing(_blockMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restSecondsMeta);
    }
    if (data.containsKey('swapped_from')) {
      context.handle(
        _swappedFromMeta,
        swappedFrom.isAcceptableOrUnknown(
          data['swapped_from']!,
          _swappedFromMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanItem(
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
      planSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_session_id'],
      )!,
      block: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      swappedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}swapped_from'],
      ),
    );
  }

  @override
  $PlanSessionItemsTable createAlias(String alias) {
    return $PlanSessionItemsTable(attachedDatabase, alias);
  }
}

class PlanItem extends DataClass implements Insertable<PlanItem> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String planSessionId;
  final String block;
  final int position;
  final String exerciseId;
  final int sets;
  final int? reps;
  final int? seconds;
  final int restSeconds;
  final String? swappedFrom;
  const PlanItem({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.planSessionId,
    required this.block,
    required this.position,
    required this.exerciseId,
    required this.sets,
    this.reps,
    this.seconds,
    required this.restSeconds,
    this.swappedFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['plan_session_id'] = Variable<String>(planSessionId);
    map['block'] = Variable<String>(block);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sets'] = Variable<int>(sets);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    map['rest_seconds'] = Variable<int>(restSeconds);
    if (!nullToAbsent || swappedFrom != null) {
      map['swapped_from'] = Variable<String>(swappedFrom);
    }
    return map;
  }

  PlanSessionItemsCompanion toCompanion(bool nullToAbsent) {
    return PlanSessionItemsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      planSessionId: Value(planSessionId),
      block: Value(block),
      position: Value(position),
      exerciseId: Value(exerciseId),
      sets: Value(sets),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      restSeconds: Value(restSeconds),
      swappedFrom: swappedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(swappedFrom),
    );
  }

  factory PlanItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanItem(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      planSessionId: serializer.fromJson<String>(json['planSessionId']),
      block: serializer.fromJson<String>(json['block']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<int?>(json['reps']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      swappedFrom: serializer.fromJson<String?>(json['swappedFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'planSessionId': serializer.toJson<String>(planSessionId),
      'block': serializer.toJson<String>(block),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<int?>(reps),
      'seconds': serializer.toJson<int?>(seconds),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'swappedFrom': serializer.toJson<String?>(swappedFrom),
    };
  }

  PlanItem copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? planSessionId,
    String? block,
    int? position,
    String? exerciseId,
    int? sets,
    Value<int?> reps = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    int? restSeconds,
    Value<String?> swappedFrom = const Value.absent(),
  }) => PlanItem(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    planSessionId: planSessionId ?? this.planSessionId,
    block: block ?? this.block,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    sets: sets ?? this.sets,
    reps: reps.present ? reps.value : this.reps,
    seconds: seconds.present ? seconds.value : this.seconds,
    restSeconds: restSeconds ?? this.restSeconds,
    swappedFrom: swappedFrom.present ? swappedFrom.value : this.swappedFrom,
  );
  PlanItem copyWithCompanion(PlanSessionItemsCompanion data) {
    return PlanItem(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      planSessionId: data.planSessionId.present
          ? data.planSessionId.value
          : this.planSessionId,
      block: data.block.present ? data.block.value : this.block,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      swappedFrom: data.swappedFrom.present
          ? data.swappedFrom.value
          : this.swappedFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanItem(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planSessionId: $planSessionId, ')
          ..write('block: $block, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('swappedFrom: $swappedFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    planSessionId,
    block,
    position,
    exerciseId,
    sets,
    reps,
    seconds,
    restSeconds,
    swappedFrom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanItem &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.planSessionId == this.planSessionId &&
          other.block == this.block &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.seconds == this.seconds &&
          other.restSeconds == this.restSeconds &&
          other.swappedFrom == this.swappedFrom);
}

class PlanSessionItemsCompanion extends UpdateCompanion<PlanItem> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> planSessionId;
  final Value<String> block;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<int> sets;
  final Value<int?> reps;
  final Value<int?> seconds;
  final Value<int> restSeconds;
  final Value<String?> swappedFrom;
  final Value<int> rowid;
  const PlanSessionItemsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.planSessionId = const Value.absent(),
    this.block = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.swappedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanSessionItemsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String planSessionId,
    required String block,
    required int position,
    required String exerciseId,
    required int sets,
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    required int restSeconds,
    this.swappedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       planSessionId = Value(planSessionId),
       block = Value(block),
       position = Value(position),
       exerciseId = Value(exerciseId),
       sets = Value(sets),
       restSeconds = Value(restSeconds);
  static Insertable<PlanItem> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? planSessionId,
    Expression<String>? block,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<int>? sets,
    Expression<int>? reps,
    Expression<int>? seconds,
    Expression<int>? restSeconds,
    Expression<String>? swappedFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (planSessionId != null) 'plan_session_id': planSessionId,
      if (block != null) 'block': block,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (seconds != null) 'seconds': seconds,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (swappedFrom != null) 'swapped_from': swappedFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanSessionItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? planSessionId,
    Value<String>? block,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<int>? sets,
    Value<int?>? reps,
    Value<int?>? seconds,
    Value<int>? restSeconds,
    Value<String?>? swappedFrom,
    Value<int>? rowid,
  }) {
    return PlanSessionItemsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      planSessionId: planSessionId ?? this.planSessionId,
      block: block ?? this.block,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      restSeconds: restSeconds ?? this.restSeconds,
      swappedFrom: swappedFrom ?? this.swappedFrom,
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
    if (planSessionId.present) {
      map['plan_session_id'] = Variable<String>(planSessionId.value);
    }
    if (block.present) {
      map['block'] = Variable<String>(block.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (swappedFrom.present) {
      map['swapped_from'] = Variable<String>(swappedFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanSessionItemsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planSessionId: $planSessionId, ')
          ..write('block: $block, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('swappedFrom: $swappedFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutLogsTable extends WorkoutLogs
    with TableInfo<$WorkoutLogsTable, WorkoutLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planSessionIdMeta = const VerificationMeta(
    'planSessionId',
  );
  @override
  late final GeneratedColumn<String> planSessionId = GeneratedColumn<String>(
    'plan_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedOnMeta = const VerificationMeta(
    'performedOn',
  );
  @override
  late final GeneratedColumn<String> performedOn = GeneratedColumn<String>(
    'performed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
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
    planSessionId,
    kind,
    title,
    performedOn,
    startedAt,
    endedAt,
    rating,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutLog> instance, {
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
    if (data.containsKey('plan_session_id')) {
      context.handle(
        _planSessionIdMeta,
        planSessionId.isAcceptableOrUnknown(
          data['plan_session_id']!,
          _planSessionIdMeta,
        ),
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
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('performed_on')) {
      context.handle(
        _performedOnMeta,
        performedOn.isAcceptableOrUnknown(
          data['performed_on']!,
          _performedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedOnMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutLog(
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
      planSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_session_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      performedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performed_on'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      ),
    );
  }

  @override
  $WorkoutLogsTable createAlias(String alias) {
    return $WorkoutLogsTable(attachedDatabase, alias);
  }
}

class WorkoutLog extends DataClass implements Insertable<WorkoutLog> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? planSessionId;
  final String kind;
  final String title;
  final String performedOn;
  final String startedAt;
  final String? endedAt;
  final String? rating;
  const WorkoutLog({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.planSessionId,
    required this.kind,
    required this.title,
    required this.performedOn,
    required this.startedAt,
    this.endedAt,
    this.rating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || planSessionId != null) {
      map['plan_session_id'] = Variable<String>(planSessionId);
    }
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['performed_on'] = Variable<String>(performedOn);
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(endedAt);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<String>(rating);
    }
    return map;
  }

  WorkoutLogsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutLogsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      planSessionId: planSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(planSessionId),
      kind: Value(kind),
      title: Value(title),
      performedOn: Value(performedOn),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
    );
  }

  factory WorkoutLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutLog(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      planSessionId: serializer.fromJson<String?>(json['planSessionId']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      performedOn: serializer.fromJson<String>(json['performedOn']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String?>(json['endedAt']),
      rating: serializer.fromJson<String?>(json['rating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'planSessionId': serializer.toJson<String?>(planSessionId),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'performedOn': serializer.toJson<String>(performedOn),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String?>(endedAt),
      'rating': serializer.toJson<String?>(rating),
    };
  }

  WorkoutLog copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> planSessionId = const Value.absent(),
    String? kind,
    String? title,
    String? performedOn,
    String? startedAt,
    Value<String?> endedAt = const Value.absent(),
    Value<String?> rating = const Value.absent(),
  }) => WorkoutLog(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    planSessionId: planSessionId.present
        ? planSessionId.value
        : this.planSessionId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    performedOn: performedOn ?? this.performedOn,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    rating: rating.present ? rating.value : this.rating,
  );
  WorkoutLog copyWithCompanion(WorkoutLogsCompanion data) {
    return WorkoutLog(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      planSessionId: data.planSessionId.present
          ? data.planSessionId.value
          : this.planSessionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      performedOn: data.performedOn.present
          ? data.performedOn.value
          : this.performedOn,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLog(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planSessionId: $planSessionId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('rating: $rating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    planSessionId,
    kind,
    title,
    performedOn,
    startedAt,
    endedAt,
    rating,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutLog &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.planSessionId == this.planSessionId &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.performedOn == this.performedOn &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.rating == this.rating);
}

class WorkoutLogsCompanion extends UpdateCompanion<WorkoutLog> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> planSessionId;
  final Value<String> kind;
  final Value<String> title;
  final Value<String> performedOn;
  final Value<String> startedAt;
  final Value<String?> endedAt;
  final Value<String?> rating;
  final Value<int> rowid;
  const WorkoutLogsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.planSessionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.performedOn = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutLogsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.planSessionId = const Value.absent(),
    required String kind,
    required String title,
    required String performedOn,
    required String startedAt,
    this.endedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       kind = Value(kind),
       title = Value(title),
       performedOn = Value(performedOn),
       startedAt = Value(startedAt);
  static Insertable<WorkoutLog> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? planSessionId,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? performedOn,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<String>? rating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (planSessionId != null) 'plan_session_id': planSessionId,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (performedOn != null) 'performed_on': performedOn,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (rating != null) 'rating': rating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? planSessionId,
    Value<String>? kind,
    Value<String>? title,
    Value<String>? performedOn,
    Value<String>? startedAt,
    Value<String?>? endedAt,
    Value<String?>? rating,
    Value<int>? rowid,
  }) {
    return WorkoutLogsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      planSessionId: planSessionId ?? this.planSessionId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      performedOn: performedOn ?? this.performedOn,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      rating: rating ?? this.rating,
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
    if (planSessionId.present) {
      map['plan_session_id'] = Variable<String>(planSessionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (performedOn.present) {
      map['performed_on'] = Variable<String>(performedOn.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLogsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('planSessionId: $planSessionId, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('performedOn: $performedOn, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('rating: $rating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _workoutLogIdMeta = const VerificationMeta(
    'workoutLogId',
  );
  @override
  late final GeneratedColumn<String> workoutLogId = GeneratedColumn<String>(
    'workout_log_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNoMeta = const VerificationMeta('setNo');
  @override
  late final GeneratedColumn<int> setNo = GeneratedColumn<int>(
    'set_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<String> doneAt = GeneratedColumn<String>(
    'done_at',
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
    workoutLogId,
    planItemId,
    exerciseId,
    setNo,
    weightKg,
    reps,
    seconds,
    doneAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSet> instance, {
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
    if (data.containsKey('workout_log_id')) {
      context.handle(
        _workoutLogIdMeta,
        workoutLogId.isAcceptableOrUnknown(
          data['workout_log_id']!,
          _workoutLogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutLogIdMeta);
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_no')) {
      context.handle(
        _setNoMeta,
        setNo.isAcceptableOrUnknown(data['set_no']!, _setNoMeta),
      );
    } else if (isInserting) {
      context.missing(_setNoMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    } else if (isInserting) {
      context.missing(_doneAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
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
      workoutLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_log_id'],
      )!,
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      setNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_no'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}done_at'],
      )!,
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String workoutLogId;
  final String? planItemId;
  final String exerciseId;
  final int setNo;
  final double? weightKg;
  final int? reps;
  final int? seconds;
  final String doneAt;
  const WorkoutSet({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.workoutLogId,
    this.planItemId,
    required this.exerciseId,
    required this.setNo,
    this.weightKg,
    this.reps,
    this.seconds,
    required this.doneAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['workout_log_id'] = Variable<String>(workoutLogId);
    if (!nullToAbsent || planItemId != null) {
      map['plan_item_id'] = Variable<String>(planItemId);
    }
    map['exercise_id'] = Variable<String>(exerciseId);
    map['set_no'] = Variable<int>(setNo);
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    map['done_at'] = Variable<String>(doneAt);
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      workoutLogId: Value(workoutLogId),
      planItemId: planItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(planItemId),
      exerciseId: Value(exerciseId),
      setNo: Value(setNo),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      doneAt: Value(doneAt),
    );
  }

  factory WorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      workoutLogId: serializer.fromJson<String>(json['workoutLogId']),
      planItemId: serializer.fromJson<String?>(json['planItemId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      setNo: serializer.fromJson<int>(json['setNo']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      reps: serializer.fromJson<int?>(json['reps']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      doneAt: serializer.fromJson<String>(json['doneAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'workoutLogId': serializer.toJson<String>(workoutLogId),
      'planItemId': serializer.toJson<String?>(planItemId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'setNo': serializer.toJson<int>(setNo),
      'weightKg': serializer.toJson<double?>(weightKg),
      'reps': serializer.toJson<int?>(reps),
      'seconds': serializer.toJson<int?>(seconds),
      'doneAt': serializer.toJson<String>(doneAt),
    };
  }

  WorkoutSet copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? workoutLogId,
    Value<String?> planItemId = const Value.absent(),
    String? exerciseId,
    int? setNo,
    Value<double?> weightKg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    String? doneAt,
  }) => WorkoutSet(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    workoutLogId: workoutLogId ?? this.workoutLogId,
    planItemId: planItemId.present ? planItemId.value : this.planItemId,
    exerciseId: exerciseId ?? this.exerciseId,
    setNo: setNo ?? this.setNo,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    reps: reps.present ? reps.value : this.reps,
    seconds: seconds.present ? seconds.value : this.seconds,
    doneAt: doneAt ?? this.doneAt,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      workoutLogId: data.workoutLogId.present
          ? data.workoutLogId.value
          : this.workoutLogId,
      planItemId: data.planItemId.present
          ? data.planItemId.value
          : this.planItemId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      setNo: data.setNo.present ? data.setNo.value : this.setNo,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      reps: data.reps.present ? data.reps.value : this.reps,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('workoutLogId: $workoutLogId, ')
          ..write('planItemId: $planItemId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('doneAt: $doneAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    workoutLogId,
    planItemId,
    exerciseId,
    setNo,
    weightKg,
    reps,
    seconds,
    doneAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.workoutLogId == this.workoutLogId &&
          other.planItemId == this.planItemId &&
          other.exerciseId == this.exerciseId &&
          other.setNo == this.setNo &&
          other.weightKg == this.weightKg &&
          other.reps == this.reps &&
          other.seconds == this.seconds &&
          other.doneAt == this.doneAt);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> workoutLogId;
  final Value<String?> planItemId;
  final Value<String> exerciseId;
  final Value<int> setNo;
  final Value<double?> weightKg;
  final Value<int?> reps;
  final Value<int?> seconds;
  final Value<String> doneAt;
  final Value<int> rowid;
  const WorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.workoutLogId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.setNo = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String workoutLogId,
    this.planItemId = const Value.absent(),
    required String exerciseId,
    required int setNo,
    this.weightKg = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    required String doneAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       workoutLogId = Value(workoutLogId),
       exerciseId = Value(exerciseId),
       setNo = Value(setNo),
       doneAt = Value(doneAt);
  static Insertable<WorkoutSet> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? workoutLogId,
    Expression<String>? planItemId,
    Expression<String>? exerciseId,
    Expression<int>? setNo,
    Expression<double>? weightKg,
    Expression<int>? reps,
    Expression<int>? seconds,
    Expression<String>? doneAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (workoutLogId != null) 'workout_log_id': workoutLogId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (setNo != null) 'set_no': setNo,
      if (weightKg != null) 'weight_kg': weightKg,
      if (reps != null) 'reps': reps,
      if (seconds != null) 'seconds': seconds,
      if (doneAt != null) 'done_at': doneAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? workoutLogId,
    Value<String?>? planItemId,
    Value<String>? exerciseId,
    Value<int>? setNo,
    Value<double?>? weightKg,
    Value<int?>? reps,
    Value<int?>? seconds,
    Value<String>? doneAt,
    Value<int>? rowid,
  }) {
    return WorkoutSetsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      workoutLogId: workoutLogId ?? this.workoutLogId,
      planItemId: planItemId ?? this.planItemId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNo: setNo ?? this.setNo,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      doneAt: doneAt ?? this.doneAt,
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
    if (workoutLogId.present) {
      map['workout_log_id'] = Variable<String>(workoutLogId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (setNo.present) {
      map['set_no'] = Variable<int>(setNo.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<String>(doneAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('workoutLogId: $workoutLogId, ')
          ..write('planItemId: $planItemId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('weightKg: $weightKg, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('doneAt: $doneAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodLogsTable extends FoodLogs with TableInfo<$FoodLogsTable, FoodLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _foodRefMeta = const VerificationMeta(
    'foodRef',
  );
  @override
  late final GeneratedColumn<String> foodRef = GeneratedColumn<String>(
    'food_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Amounts, String> nutrients =
      GeneratedColumn<String>(
        'nutrients',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amounts>($FoodLogsTable.$converternutrients);
  static const VerificationMeta _eatenOnMeta = const VerificationMeta(
    'eatenOn',
  );
  @override
  late final GeneratedColumn<String> eatenOn = GeneratedColumn<String>(
    'eaten_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planMealIdMeta = const VerificationMeta(
    'planMealId',
  );
  @override
  late final GeneratedColumn<String> planMealId = GeneratedColumn<String>(
    'plan_meal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<String> loggedAt = GeneratedColumn<String>(
    'logged_at',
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
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    eatenOn,
    slot,
    planMealId,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodLog> instance, {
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
    if (data.containsKey('food_ref')) {
      context.handle(
        _foodRefMeta,
        foodRef.isAcceptableOrUnknown(data['food_ref']!, _foodRefMeta),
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    }
    if (data.containsKey('eaten_on')) {
      context.handle(
        _eatenOnMeta,
        eatenOn.isAcceptableOrUnknown(data['eaten_on']!, _eatenOnMeta),
      );
    } else if (isInserting) {
      context.missing(_eatenOnMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('plan_meal_id')) {
      context.handle(
        _planMealIdMeta,
        planMealId.isAcceptableOrUnknown(
          data['plan_meal_id']!,
          _planMealIdMeta,
        ),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodLog(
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
      foodRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_ref'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      ),
      nutrients: $FoodLogsTable.$converternutrients.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nutrients'],
        )!,
      ),
      eatenOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eaten_on'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      planMealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_meal_id'],
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  $FoodLogsTable createAlias(String alias) {
    return $FoodLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<Amounts, String> $converternutrients =
      const AmountsConverter();
}

class FoodLog extends DataClass implements Insertable<FoodLog> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? foodRef;
  final String name;
  final String? brand;
  final double amount;
  final String unit;
  final double? grams;
  final Amounts nutrients;
  final String eatenOn;
  final String slot;
  final String? planMealId;
  final String loggedAt;
  const FoodLog({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.foodRef,
    required this.name,
    this.brand,
    required this.amount,
    required this.unit,
    this.grams,
    required this.nutrients,
    required this.eatenOn,
    required this.slot,
    this.planMealId,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || foodRef != null) {
      map['food_ref'] = Variable<String>(foodRef);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['amount'] = Variable<double>(amount);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || grams != null) {
      map['grams'] = Variable<double>(grams);
    }
    {
      map['nutrients'] = Variable<String>(
        $FoodLogsTable.$converternutrients.toSql(nutrients),
      );
    }
    map['eaten_on'] = Variable<String>(eatenOn);
    map['slot'] = Variable<String>(slot);
    if (!nullToAbsent || planMealId != null) {
      map['plan_meal_id'] = Variable<String>(planMealId);
    }
    map['logged_at'] = Variable<String>(loggedAt);
    return map;
  }

  FoodLogsCompanion toCompanion(bool nullToAbsent) {
    return FoodLogsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      foodRef: foodRef == null && nullToAbsent
          ? const Value.absent()
          : Value(foodRef),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      amount: Value(amount),
      unit: Value(unit),
      grams: grams == null && nullToAbsent
          ? const Value.absent()
          : Value(grams),
      nutrients: Value(nutrients),
      eatenOn: Value(eatenOn),
      slot: Value(slot),
      planMealId: planMealId == null && nullToAbsent
          ? const Value.absent()
          : Value(planMealId),
      loggedAt: Value(loggedAt),
    );
  }

  factory FoodLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodLog(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      foodRef: serializer.fromJson<String?>(json['foodRef']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      amount: serializer.fromJson<double>(json['amount']),
      unit: serializer.fromJson<String>(json['unit']),
      grams: serializer.fromJson<double?>(json['grams']),
      nutrients: serializer.fromJson<Amounts>(json['nutrients']),
      eatenOn: serializer.fromJson<String>(json['eatenOn']),
      slot: serializer.fromJson<String>(json['slot']),
      planMealId: serializer.fromJson<String?>(json['planMealId']),
      loggedAt: serializer.fromJson<String>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'foodRef': serializer.toJson<String?>(foodRef),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'amount': serializer.toJson<double>(amount),
      'unit': serializer.toJson<String>(unit),
      'grams': serializer.toJson<double?>(grams),
      'nutrients': serializer.toJson<Amounts>(nutrients),
      'eatenOn': serializer.toJson<String>(eatenOn),
      'slot': serializer.toJson<String>(slot),
      'planMealId': serializer.toJson<String?>(planMealId),
      'loggedAt': serializer.toJson<String>(loggedAt),
    };
  }

  FoodLog copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> foodRef = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    double? amount,
    String? unit,
    Value<double?> grams = const Value.absent(),
    Amounts? nutrients,
    String? eatenOn,
    String? slot,
    Value<String?> planMealId = const Value.absent(),
    String? loggedAt,
  }) => FoodLog(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    foodRef: foodRef.present ? foodRef.value : this.foodRef,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    amount: amount ?? this.amount,
    unit: unit ?? this.unit,
    grams: grams.present ? grams.value : this.grams,
    nutrients: nutrients ?? this.nutrients,
    eatenOn: eatenOn ?? this.eatenOn,
    slot: slot ?? this.slot,
    planMealId: planMealId.present ? planMealId.value : this.planMealId,
    loggedAt: loggedAt ?? this.loggedAt,
  );
  FoodLog copyWithCompanion(FoodLogsCompanion data) {
    return FoodLog(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      foodRef: data.foodRef.present ? data.foodRef.value : this.foodRef,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      grams: data.grams.present ? data.grams.value : this.grams,
      nutrients: data.nutrients.present ? data.nutrients.value : this.nutrients,
      eatenOn: data.eatenOn.present ? data.eatenOn.value : this.eatenOn,
      slot: data.slot.present ? data.slot.value : this.slot,
      planMealId: data.planMealId.present
          ? data.planMealId.value
          : this.planMealId,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodLog(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('eatenOn: $eatenOn, ')
          ..write('slot: $slot, ')
          ..write('planMealId: $planMealId, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    eatenOn,
    slot,
    planMealId,
    loggedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodLog &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.foodRef == this.foodRef &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.grams == this.grams &&
          other.nutrients == this.nutrients &&
          other.eatenOn == this.eatenOn &&
          other.slot == this.slot &&
          other.planMealId == this.planMealId &&
          other.loggedAt == this.loggedAt);
}

class FoodLogsCompanion extends UpdateCompanion<FoodLog> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> foodRef;
  final Value<String> name;
  final Value<String?> brand;
  final Value<double> amount;
  final Value<String> unit;
  final Value<double?> grams;
  final Value<Amounts> nutrients;
  final Value<String> eatenOn;
  final Value<String> slot;
  final Value<String?> planMealId;
  final Value<String> loggedAt;
  final Value<int> rowid;
  const FoodLogsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.grams = const Value.absent(),
    this.nutrients = const Value.absent(),
    this.eatenOn = const Value.absent(),
    this.slot = const Value.absent(),
    this.planMealId = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodLogsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    required double amount,
    required String unit,
    this.grams = const Value.absent(),
    required Amounts nutrients,
    required String eatenOn,
    required String slot,
    this.planMealId = const Value.absent(),
    required String loggedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       amount = Value(amount),
       unit = Value(unit),
       nutrients = Value(nutrients),
       eatenOn = Value(eatenOn),
       slot = Value(slot),
       loggedAt = Value(loggedAt);
  static Insertable<FoodLog> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? foodRef,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<double>? amount,
    Expression<String>? unit,
    Expression<double>? grams,
    Expression<String>? nutrients,
    Expression<String>? eatenOn,
    Expression<String>? slot,
    Expression<String>? planMealId,
    Expression<String>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (foodRef != null) 'food_ref': foodRef,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (grams != null) 'grams': grams,
      if (nutrients != null) 'nutrients': nutrients,
      if (eatenOn != null) 'eaten_on': eatenOn,
      if (slot != null) 'slot': slot,
      if (planMealId != null) 'plan_meal_id': planMealId,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? foodRef,
    Value<String>? name,
    Value<String?>? brand,
    Value<double>? amount,
    Value<String>? unit,
    Value<double?>? grams,
    Value<Amounts>? nutrients,
    Value<String>? eatenOn,
    Value<String>? slot,
    Value<String?>? planMealId,
    Value<String>? loggedAt,
    Value<int>? rowid,
  }) {
    return FoodLogsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      foodRef: foodRef ?? this.foodRef,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      grams: grams ?? this.grams,
      nutrients: nutrients ?? this.nutrients,
      eatenOn: eatenOn ?? this.eatenOn,
      slot: slot ?? this.slot,
      planMealId: planMealId ?? this.planMealId,
      loggedAt: loggedAt ?? this.loggedAt,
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
    if (foodRef.present) {
      map['food_ref'] = Variable<String>(foodRef.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (nutrients.present) {
      map['nutrients'] = Variable<String>(
        $FoodLogsTable.$converternutrients.toSql(nutrients.value),
      );
    }
    if (eatenOn.present) {
      map['eaten_on'] = Variable<String>(eatenOn.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (planMealId.present) {
      map['plan_meal_id'] = Variable<String>(planMealId.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<String>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodLogsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('eatenOn: $eatenOn, ')
          ..write('slot: $slot, ')
          ..write('planMealId: $planMealId, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _foodRefMeta = const VerificationMeta(
    'foodRef',
  );
  @override
  late final GeneratedColumn<String> foodRef = GeneratedColumn<String>(
    'food_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Amounts, String> nutrients =
      GeneratedColumn<String>(
        'nutrients',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amounts>($FavoritesTable.$converternutrients);
  static const VerificationMeta _setIdMeta = const VerificationMeta('setId');
  @override
  late final GeneratedColumn<String> setId = GeneratedColumn<String>(
    'set_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNameMeta = const VerificationMeta(
    'setName',
  );
  @override
  late final GeneratedColumn<String> setName = GeneratedColumn<String>(
    'set_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    setId,
    setName,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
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
    if (data.containsKey('food_ref')) {
      context.handle(
        _foodRefMeta,
        foodRef.isAcceptableOrUnknown(data['food_ref']!, _foodRefMeta),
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    }
    if (data.containsKey('set_id')) {
      context.handle(
        _setIdMeta,
        setId.isAcceptableOrUnknown(data['set_id']!, _setIdMeta),
      );
    } else if (isInserting) {
      context.missing(_setIdMeta);
    }
    if (data.containsKey('set_name')) {
      context.handle(
        _setNameMeta,
        setName.isAcceptableOrUnknown(data['set_name']!, _setNameMeta),
      );
    } else if (isInserting) {
      context.missing(_setNameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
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
      foodRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_ref'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      ),
      nutrients: $FavoritesTable.$converternutrients.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nutrients'],
        )!,
      ),
      setId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_id'],
      )!,
      setName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }

  static TypeConverter<Amounts, String> $converternutrients =
      const AmountsConverter();
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? foodRef;
  final String name;
  final String? brand;
  final double amount;
  final String unit;
  final double? grams;
  final Amounts nutrients;
  final String setId;
  final String setName;
  final int position;
  const Favorite({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.foodRef,
    required this.name,
    this.brand,
    required this.amount,
    required this.unit,
    this.grams,
    required this.nutrients,
    required this.setId,
    required this.setName,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || foodRef != null) {
      map['food_ref'] = Variable<String>(foodRef);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['amount'] = Variable<double>(amount);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || grams != null) {
      map['grams'] = Variable<double>(grams);
    }
    {
      map['nutrients'] = Variable<String>(
        $FavoritesTable.$converternutrients.toSql(nutrients),
      );
    }
    map['set_id'] = Variable<String>(setId);
    map['set_name'] = Variable<String>(setName);
    map['position'] = Variable<int>(position);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      foodRef: foodRef == null && nullToAbsent
          ? const Value.absent()
          : Value(foodRef),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      amount: Value(amount),
      unit: Value(unit),
      grams: grams == null && nullToAbsent
          ? const Value.absent()
          : Value(grams),
      nutrients: Value(nutrients),
      setId: Value(setId),
      setName: Value(setName),
      position: Value(position),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      foodRef: serializer.fromJson<String?>(json['foodRef']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      amount: serializer.fromJson<double>(json['amount']),
      unit: serializer.fromJson<String>(json['unit']),
      grams: serializer.fromJson<double?>(json['grams']),
      nutrients: serializer.fromJson<Amounts>(json['nutrients']),
      setId: serializer.fromJson<String>(json['setId']),
      setName: serializer.fromJson<String>(json['setName']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'foodRef': serializer.toJson<String?>(foodRef),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'amount': serializer.toJson<double>(amount),
      'unit': serializer.toJson<String>(unit),
      'grams': serializer.toJson<double?>(grams),
      'nutrients': serializer.toJson<Amounts>(nutrients),
      'setId': serializer.toJson<String>(setId),
      'setName': serializer.toJson<String>(setName),
      'position': serializer.toJson<int>(position),
    };
  }

  Favorite copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> foodRef = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    double? amount,
    String? unit,
    Value<double?> grams = const Value.absent(),
    Amounts? nutrients,
    String? setId,
    String? setName,
    int? position,
  }) => Favorite(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    foodRef: foodRef.present ? foodRef.value : this.foodRef,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    amount: amount ?? this.amount,
    unit: unit ?? this.unit,
    grams: grams.present ? grams.value : this.grams,
    nutrients: nutrients ?? this.nutrients,
    setId: setId ?? this.setId,
    setName: setName ?? this.setName,
    position: position ?? this.position,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      foodRef: data.foodRef.present ? data.foodRef.value : this.foodRef,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      grams: data.grams.present ? data.grams.value : this.grams,
      nutrients: data.nutrients.present ? data.nutrients.value : this.nutrients,
      setId: data.setId.present ? data.setId.value : this.setId,
      setName: data.setName.present ? data.setName.value : this.setName,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('setId: $setId, ')
          ..write('setName: $setName, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    setId,
    setName,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.foodRef == this.foodRef &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.grams == this.grams &&
          other.nutrients == this.nutrients &&
          other.setId == this.setId &&
          other.setName == this.setName &&
          other.position == this.position);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> foodRef;
  final Value<String> name;
  final Value<String?> brand;
  final Value<double> amount;
  final Value<String> unit;
  final Value<double?> grams;
  final Value<Amounts> nutrients;
  final Value<String> setId;
  final Value<String> setName;
  final Value<int> position;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.grams = const Value.absent(),
    this.nutrients = const Value.absent(),
    this.setId = const Value.absent(),
    this.setName = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    required double amount,
    required String unit,
    this.grams = const Value.absent(),
    required Amounts nutrients,
    required String setId,
    required String setName,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       amount = Value(amount),
       unit = Value(unit),
       nutrients = Value(nutrients),
       setId = Value(setId),
       setName = Value(setName),
       position = Value(position);
  static Insertable<Favorite> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? foodRef,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<double>? amount,
    Expression<String>? unit,
    Expression<double>? grams,
    Expression<String>? nutrients,
    Expression<String>? setId,
    Expression<String>? setName,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (foodRef != null) 'food_ref': foodRef,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (grams != null) 'grams': grams,
      if (nutrients != null) 'nutrients': nutrients,
      if (setId != null) 'set_id': setId,
      if (setName != null) 'set_name': setName,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? foodRef,
    Value<String>? name,
    Value<String?>? brand,
    Value<double>? amount,
    Value<String>? unit,
    Value<double?>? grams,
    Value<Amounts>? nutrients,
    Value<String>? setId,
    Value<String>? setName,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      foodRef: foodRef ?? this.foodRef,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      grams: grams ?? this.grams,
      nutrients: nutrients ?? this.nutrients,
      setId: setId ?? this.setId,
      setName: setName ?? this.setName,
      position: position ?? this.position,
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
    if (foodRef.present) {
      map['food_ref'] = Variable<String>(foodRef.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (nutrients.present) {
      map['nutrients'] = Variable<String>(
        $FavoritesTable.$converternutrients.toSql(nutrients.value),
      );
    }
    if (setId.present) {
      map['set_id'] = Variable<String>(setId.value);
    }
    if (setName.present) {
      map['set_name'] = Variable<String>(setName.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('setId: $setId, ')
          ..write('setName: $setName, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomFoodsTable extends CustomFoods
    with TableInfo<$CustomFoodsTable, CustomFood> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomFoodsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingMeta = const VerificationMeta(
    'serving',
  );
  @override
  late final GeneratedColumn<String> serving = GeneratedColumn<String>(
    'serving',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingGramsMeta = const VerificationMeta(
    'servingGrams',
  );
  @override
  late final GeneratedColumn<double> servingGrams = GeneratedColumn<double>(
    'serving_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Amounts, String> nutrients =
      GeneratedColumn<String>(
        'nutrients',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amounts>($CustomFoodsTable.$converternutrients);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    name,
    brand,
    barcode,
    serving,
    servingGrams,
    nutrients,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomFood> instance, {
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('serving')) {
      context.handle(
        _servingMeta,
        serving.isAcceptableOrUnknown(data['serving']!, _servingMeta),
      );
    } else if (isInserting) {
      context.missing(_servingMeta);
    }
    if (data.containsKey('serving_grams')) {
      context.handle(
        _servingGramsMeta,
        servingGrams.isAcceptableOrUnknown(
          data['serving_grams']!,
          _servingGramsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomFood map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomFood(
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
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      serving: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serving'],
      )!,
      servingGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_grams'],
      ),
      nutrients: $CustomFoodsTable.$converternutrients.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nutrients'],
        )!,
      ),
    );
  }

  @override
  $CustomFoodsTable createAlias(String alias) {
    return $CustomFoodsTable(attachedDatabase, alias);
  }

  static TypeConverter<Amounts, String> $converternutrients =
      const AmountsConverter();
}

class CustomFood extends DataClass implements Insertable<CustomFood> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String name;
  final String? brand;
  final String? barcode;
  final String serving;
  final double? servingGrams;
  final Amounts nutrients;
  const CustomFood({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.name,
    this.brand,
    this.barcode,
    required this.serving,
    this.servingGrams,
    required this.nutrients,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['serving'] = Variable<String>(serving);
    if (!nullToAbsent || servingGrams != null) {
      map['serving_grams'] = Variable<double>(servingGrams);
    }
    {
      map['nutrients'] = Variable<String>(
        $CustomFoodsTable.$converternutrients.toSql(nutrients),
      );
    }
    return map;
  }

  CustomFoodsCompanion toCompanion(bool nullToAbsent) {
    return CustomFoodsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      serving: Value(serving),
      servingGrams: servingGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(servingGrams),
      nutrients: Value(nutrients),
    );
  }

  factory CustomFood.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomFood(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      serving: serializer.fromJson<String>(json['serving']),
      servingGrams: serializer.fromJson<double?>(json['servingGrams']),
      nutrients: serializer.fromJson<Amounts>(json['nutrients']),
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
      'brand': serializer.toJson<String?>(brand),
      'barcode': serializer.toJson<String?>(barcode),
      'serving': serializer.toJson<String>(serving),
      'servingGrams': serializer.toJson<double?>(servingGrams),
      'nutrients': serializer.toJson<Amounts>(nutrients),
    };
  }

  CustomFood copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? serving,
    Value<double?> servingGrams = const Value.absent(),
    Amounts? nutrients,
  }) => CustomFood(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    barcode: barcode.present ? barcode.value : this.barcode,
    serving: serving ?? this.serving,
    servingGrams: servingGrams.present ? servingGrams.value : this.servingGrams,
    nutrients: nutrients ?? this.nutrients,
  );
  CustomFood copyWithCompanion(CustomFoodsCompanion data) {
    return CustomFood(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      serving: data.serving.present ? data.serving.value : this.serving,
      servingGrams: data.servingGrams.present
          ? data.servingGrams.value
          : this.servingGrams,
      nutrients: data.nutrients.present ? data.nutrients.value : this.nutrients,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomFood(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('barcode: $barcode, ')
          ..write('serving: $serving, ')
          ..write('servingGrams: $servingGrams, ')
          ..write('nutrients: $nutrients')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    name,
    brand,
    barcode,
    serving,
    servingGrams,
    nutrients,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomFood &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.barcode == this.barcode &&
          other.serving == this.serving &&
          other.servingGrams == this.servingGrams &&
          other.nutrients == this.nutrients);
}

class CustomFoodsCompanion extends UpdateCompanion<CustomFood> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> barcode;
  final Value<String> serving;
  final Value<double?> servingGrams;
  final Value<Amounts> nutrients;
  final Value<int> rowid;
  const CustomFoodsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.barcode = const Value.absent(),
    this.serving = const Value.absent(),
    this.servingGrams = const Value.absent(),
    this.nutrients = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomFoodsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.barcode = const Value.absent(),
    required String serving,
    this.servingGrams = const Value.absent(),
    required Amounts nutrients,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       serving = Value(serving),
       nutrients = Value(nutrients);
  static Insertable<CustomFood> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? barcode,
    Expression<String>? serving,
    Expression<double>? servingGrams,
    Expression<String>? nutrients,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (barcode != null) 'barcode': barcode,
      if (serving != null) 'serving': serving,
      if (servingGrams != null) 'serving_grams': servingGrams,
      if (nutrients != null) 'nutrients': nutrients,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomFoodsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? barcode,
    Value<String>? serving,
    Value<double?>? servingGrams,
    Value<Amounts>? nutrients,
    Value<int>? rowid,
  }) {
    return CustomFoodsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      serving: serving ?? this.serving,
      servingGrams: servingGrams ?? this.servingGrams,
      nutrients: nutrients ?? this.nutrients,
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
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (serving.present) {
      map['serving'] = Variable<String>(serving.value);
    }
    if (servingGrams.present) {
      map['serving_grams'] = Variable<double>(servingGrams.value);
    }
    if (nutrients.present) {
      map['nutrients'] = Variable<String>(
        $CustomFoodsTable.$converternutrients.toSql(nutrients.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomFoodsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('barcode: $barcode, ')
          ..write('serving: $serving, ')
          ..write('servingGrams: $servingGrams, ')
          ..write('nutrients: $nutrients, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTable extends WaterLogs
    with TableInfo<$WaterLogsTable, WaterLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _drunkOnMeta = const VerificationMeta(
    'drunkOn',
  );
  @override
  late final GeneratedColumn<String> drunkOn = GeneratedColumn<String>(
    'drunk_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  @override
  late final GeneratedColumn<double> ml = GeneratedColumn<double>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<String> loggedAt = GeneratedColumn<String>(
    'logged_at',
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
    drunkOn,
    ml,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterLog> instance, {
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
    if (data.containsKey('drunk_on')) {
      context.handle(
        _drunkOnMeta,
        drunkOn.isAcceptableOrUnknown(data['drunk_on']!, _drunkOnMeta),
      );
    } else if (isInserting) {
      context.missing(_drunkOnMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLog(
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
      drunkOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drunk_on'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ml'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  $WaterLogsTable createAlias(String alias) {
    return $WaterLogsTable(attachedDatabase, alias);
  }
}

class WaterLog extends DataClass implements Insertable<WaterLog> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String drunkOn;
  final double ml;
  final String loggedAt;
  const WaterLog({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.drunkOn,
    required this.ml,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['drunk_on'] = Variable<String>(drunkOn);
    map['ml'] = Variable<double>(ml);
    map['logged_at'] = Variable<String>(loggedAt);
    return map;
  }

  WaterLogsCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      drunkOn: Value(drunkOn),
      ml: Value(ml),
      loggedAt: Value(loggedAt),
    );
  }

  factory WaterLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLog(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      drunkOn: serializer.fromJson<String>(json['drunkOn']),
      ml: serializer.fromJson<double>(json['ml']),
      loggedAt: serializer.fromJson<String>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'drunkOn': serializer.toJson<String>(drunkOn),
      'ml': serializer.toJson<double>(ml),
      'loggedAt': serializer.toJson<String>(loggedAt),
    };
  }

  WaterLog copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? drunkOn,
    double? ml,
    String? loggedAt,
  }) => WaterLog(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    drunkOn: drunkOn ?? this.drunkOn,
    ml: ml ?? this.ml,
    loggedAt: loggedAt ?? this.loggedAt,
  );
  WaterLog copyWithCompanion(WaterLogsCompanion data) {
    return WaterLog(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      drunkOn: data.drunkOn.present ? data.drunkOn.value : this.drunkOn,
      ml: data.ml.present ? data.ml.value : this.ml,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLog(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('drunkOn: $drunkOn, ')
          ..write('ml: $ml, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, editedAt, rev, drunkOn, ml, loggedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLog &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.drunkOn == this.drunkOn &&
          other.ml == this.ml &&
          other.loggedAt == this.loggedAt);
}

class WaterLogsCompanion extends UpdateCompanion<WaterLog> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> drunkOn;
  final Value<double> ml;
  final Value<String> loggedAt;
  final Value<int> rowid;
  const WaterLogsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.drunkOn = const Value.absent(),
    this.ml = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterLogsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String drunkOn,
    required double ml,
    required String loggedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       drunkOn = Value(drunkOn),
       ml = Value(ml),
       loggedAt = Value(loggedAt);
  static Insertable<WaterLog> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? drunkOn,
    Expression<double>? ml,
    Expression<String>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (drunkOn != null) 'drunk_on': drunkOn,
      if (ml != null) 'ml': ml,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? drunkOn,
    Value<double>? ml,
    Value<String>? loggedAt,
    Value<int>? rowid,
  }) {
    return WaterLogsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      drunkOn: drunkOn ?? this.drunkOn,
      ml: ml ?? this.ml,
      loggedAt: loggedAt ?? this.loggedAt,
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
    if (drunkOn.present) {
      map['drunk_on'] = Variable<String>(drunkOn.value);
    }
    if (ml.present) {
      map['ml'] = Variable<double>(ml.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<String>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('drunkOn: $drunkOn, ')
          ..write('ml: $ml, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealPlansTable extends MealPlans
    with TableInfo<$MealPlansTable, MealPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsMeta = const VerificationMeta(
    'settings',
  );
  @override
  late final GeneratedColumn<String> settings = GeneratedColumn<String>(
    'settings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<int> rulesVersion = GeneratedColumn<int>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maintenanceMeta = const VerificationMeta(
    'maintenance',
  );
  @override
  late final GeneratedColumn<int> maintenance = GeneratedColumn<int>(
    'maintenance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restCaloriesMeta = const VerificationMeta(
    'restCalories',
  );
  @override
  late final GeneratedColumn<int> restCalories = GeneratedColumn<int>(
    'rest_calories',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trainingCaloriesMeta = const VerificationMeta(
    'trainingCalories',
  );
  @override
  late final GeneratedColumn<int> trainingCalories = GeneratedColumn<int>(
    'training_calories',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _averageCaloriesMeta = const VerificationMeta(
    'averageCalories',
  );
  @override
  late final GeneratedColumn<int> averageCalories = GeneratedColumn<int>(
    'average_calories',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _raisedMeta = const VerificationMeta('raised');
  @override
  late final GeneratedColumn<int> raised = GeneratedColumn<int>(
    'raised',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    weekStart,
    settings,
    rulesVersion,
    maintenance,
    restCalories,
    trainingCalories,
    averageCalories,
    proteinG,
    raised,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlan> instance, {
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
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('settings')) {
      context.handle(
        _settingsMeta,
        settings.isAcceptableOrUnknown(data['settings']!, _settingsMeta),
      );
    } else if (isInserting) {
      context.missing(_settingsMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rulesVersionMeta);
    }
    if (data.containsKey('maintenance')) {
      context.handle(
        _maintenanceMeta,
        maintenance.isAcceptableOrUnknown(
          data['maintenance']!,
          _maintenanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maintenanceMeta);
    }
    if (data.containsKey('rest_calories')) {
      context.handle(
        _restCaloriesMeta,
        restCalories.isAcceptableOrUnknown(
          data['rest_calories']!,
          _restCaloriesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restCaloriesMeta);
    }
    if (data.containsKey('training_calories')) {
      context.handle(
        _trainingCaloriesMeta,
        trainingCalories.isAcceptableOrUnknown(
          data['training_calories']!,
          _trainingCaloriesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trainingCaloriesMeta);
    }
    if (data.containsKey('average_calories')) {
      context.handle(
        _averageCaloriesMeta,
        averageCalories.isAcceptableOrUnknown(
          data['average_calories']!,
          _averageCaloriesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_averageCaloriesMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('raised')) {
      context.handle(
        _raisedMeta,
        raised.isAcceptableOrUnknown(data['raised']!, _raisedMeta),
      );
    } else if (isInserting) {
      context.missing(_raisedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlan(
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
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      settings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings'],
      )!,
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rules_version'],
      )!,
      maintenance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maintenance'],
      )!,
      restCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_calories'],
      )!,
      trainingCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_calories'],
      )!,
      averageCalories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_calories'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_g'],
      )!,
      raised: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}raised'],
      )!,
    );
  }

  @override
  $MealPlansTable createAlias(String alias) {
    return $MealPlansTable(attachedDatabase, alias);
  }
}

class MealPlan extends DataClass implements Insertable<MealPlan> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String weekStart;
  final String settings;
  final int rulesVersion;
  final int maintenance;
  final int restCalories;
  final int trainingCalories;
  final int averageCalories;
  final int proteinG;
  final int raised;
  const MealPlan({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.weekStart,
    required this.settings,
    required this.rulesVersion,
    required this.maintenance,
    required this.restCalories,
    required this.trainingCalories,
    required this.averageCalories,
    required this.proteinG,
    required this.raised,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['week_start'] = Variable<String>(weekStart);
    map['settings'] = Variable<String>(settings);
    map['rules_version'] = Variable<int>(rulesVersion);
    map['maintenance'] = Variable<int>(maintenance);
    map['rest_calories'] = Variable<int>(restCalories);
    map['training_calories'] = Variable<int>(trainingCalories);
    map['average_calories'] = Variable<int>(averageCalories);
    map['protein_g'] = Variable<int>(proteinG);
    map['raised'] = Variable<int>(raised);
    return map;
  }

  MealPlansCompanion toCompanion(bool nullToAbsent) {
    return MealPlansCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      weekStart: Value(weekStart),
      settings: Value(settings),
      rulesVersion: Value(rulesVersion),
      maintenance: Value(maintenance),
      restCalories: Value(restCalories),
      trainingCalories: Value(trainingCalories),
      averageCalories: Value(averageCalories),
      proteinG: Value(proteinG),
      raised: Value(raised),
    );
  }

  factory MealPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlan(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      weekStart: serializer.fromJson<String>(json['weekStart']),
      settings: serializer.fromJson<String>(json['settings']),
      rulesVersion: serializer.fromJson<int>(json['rulesVersion']),
      maintenance: serializer.fromJson<int>(json['maintenance']),
      restCalories: serializer.fromJson<int>(json['restCalories']),
      trainingCalories: serializer.fromJson<int>(json['trainingCalories']),
      averageCalories: serializer.fromJson<int>(json['averageCalories']),
      proteinG: serializer.fromJson<int>(json['proteinG']),
      raised: serializer.fromJson<int>(json['raised']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'weekStart': serializer.toJson<String>(weekStart),
      'settings': serializer.toJson<String>(settings),
      'rulesVersion': serializer.toJson<int>(rulesVersion),
      'maintenance': serializer.toJson<int>(maintenance),
      'restCalories': serializer.toJson<int>(restCalories),
      'trainingCalories': serializer.toJson<int>(trainingCalories),
      'averageCalories': serializer.toJson<int>(averageCalories),
      'proteinG': serializer.toJson<int>(proteinG),
      'raised': serializer.toJson<int>(raised),
    };
  }

  MealPlan copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? weekStart,
    String? settings,
    int? rulesVersion,
    int? maintenance,
    int? restCalories,
    int? trainingCalories,
    int? averageCalories,
    int? proteinG,
    int? raised,
  }) => MealPlan(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    weekStart: weekStart ?? this.weekStart,
    settings: settings ?? this.settings,
    rulesVersion: rulesVersion ?? this.rulesVersion,
    maintenance: maintenance ?? this.maintenance,
    restCalories: restCalories ?? this.restCalories,
    trainingCalories: trainingCalories ?? this.trainingCalories,
    averageCalories: averageCalories ?? this.averageCalories,
    proteinG: proteinG ?? this.proteinG,
    raised: raised ?? this.raised,
  );
  MealPlan copyWithCompanion(MealPlansCompanion data) {
    return MealPlan(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      settings: data.settings.present ? data.settings.value : this.settings,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
      maintenance: data.maintenance.present
          ? data.maintenance.value
          : this.maintenance,
      restCalories: data.restCalories.present
          ? data.restCalories.value
          : this.restCalories,
      trainingCalories: data.trainingCalories.present
          ? data.trainingCalories.value
          : this.trainingCalories,
      averageCalories: data.averageCalories.present
          ? data.averageCalories.value
          : this.averageCalories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      raised: data.raised.present ? data.raised.value : this.raised,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlan(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('weekStart: $weekStart, ')
          ..write('settings: $settings, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('maintenance: $maintenance, ')
          ..write('restCalories: $restCalories, ')
          ..write('trainingCalories: $trainingCalories, ')
          ..write('averageCalories: $averageCalories, ')
          ..write('proteinG: $proteinG, ')
          ..write('raised: $raised')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    weekStart,
    settings,
    rulesVersion,
    maintenance,
    restCalories,
    trainingCalories,
    averageCalories,
    proteinG,
    raised,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlan &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.weekStart == this.weekStart &&
          other.settings == this.settings &&
          other.rulesVersion == this.rulesVersion &&
          other.maintenance == this.maintenance &&
          other.restCalories == this.restCalories &&
          other.trainingCalories == this.trainingCalories &&
          other.averageCalories == this.averageCalories &&
          other.proteinG == this.proteinG &&
          other.raised == this.raised);
}

class MealPlansCompanion extends UpdateCompanion<MealPlan> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> weekStart;
  final Value<String> settings;
  final Value<int> rulesVersion;
  final Value<int> maintenance;
  final Value<int> restCalories;
  final Value<int> trainingCalories;
  final Value<int> averageCalories;
  final Value<int> proteinG;
  final Value<int> raised;
  final Value<int> rowid;
  const MealPlansCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.settings = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.maintenance = const Value.absent(),
    this.restCalories = const Value.absent(),
    this.trainingCalories = const Value.absent(),
    this.averageCalories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.raised = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealPlansCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String weekStart,
    required String settings,
    required int rulesVersion,
    required int maintenance,
    required int restCalories,
    required int trainingCalories,
    required int averageCalories,
    required int proteinG,
    required int raised,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       weekStart = Value(weekStart),
       settings = Value(settings),
       rulesVersion = Value(rulesVersion),
       maintenance = Value(maintenance),
       restCalories = Value(restCalories),
       trainingCalories = Value(trainingCalories),
       averageCalories = Value(averageCalories),
       proteinG = Value(proteinG),
       raised = Value(raised);
  static Insertable<MealPlan> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? weekStart,
    Expression<String>? settings,
    Expression<int>? rulesVersion,
    Expression<int>? maintenance,
    Expression<int>? restCalories,
    Expression<int>? trainingCalories,
    Expression<int>? averageCalories,
    Expression<int>? proteinG,
    Expression<int>? raised,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (weekStart != null) 'week_start': weekStart,
      if (settings != null) 'settings': settings,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (maintenance != null) 'maintenance': maintenance,
      if (restCalories != null) 'rest_calories': restCalories,
      if (trainingCalories != null) 'training_calories': trainingCalories,
      if (averageCalories != null) 'average_calories': averageCalories,
      if (proteinG != null) 'protein_g': proteinG,
      if (raised != null) 'raised': raised,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? weekStart,
    Value<String>? settings,
    Value<int>? rulesVersion,
    Value<int>? maintenance,
    Value<int>? restCalories,
    Value<int>? trainingCalories,
    Value<int>? averageCalories,
    Value<int>? proteinG,
    Value<int>? raised,
    Value<int>? rowid,
  }) {
    return MealPlansCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      weekStart: weekStart ?? this.weekStart,
      settings: settings ?? this.settings,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      maintenance: maintenance ?? this.maintenance,
      restCalories: restCalories ?? this.restCalories,
      trainingCalories: trainingCalories ?? this.trainingCalories,
      averageCalories: averageCalories ?? this.averageCalories,
      proteinG: proteinG ?? this.proteinG,
      raised: raised ?? this.raised,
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
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (settings.present) {
      map['settings'] = Variable<String>(settings.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<int>(rulesVersion.value);
    }
    if (maintenance.present) {
      map['maintenance'] = Variable<int>(maintenance.value);
    }
    if (restCalories.present) {
      map['rest_calories'] = Variable<int>(restCalories.value);
    }
    if (trainingCalories.present) {
      map['training_calories'] = Variable<int>(trainingCalories.value);
    }
    if (averageCalories.present) {
      map['average_calories'] = Variable<int>(averageCalories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (raised.present) {
      map['raised'] = Variable<int>(raised.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlansCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('weekStart: $weekStart, ')
          ..write('settings: $settings, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('maintenance: $maintenance, ')
          ..write('restCalories: $restCalories, ')
          ..write('trainingCalories: $trainingCalories, ')
          ..write('averageCalories: $averageCalories, ')
          ..write('proteinG: $proteinG, ')
          ..write('raised: $raised, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanMealsTable extends PlanMeals
    with TableInfo<$PlanMealsTable, PlanMeal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanMealsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mealPlanIdMeta = const VerificationMeta(
    'mealPlanId',
  );
  @override
  late final GeneratedColumn<String> mealPlanId = GeneratedColumn<String>(
    'meal_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<double> servings = GeneratedColumn<double>(
    'servings',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _swappedFromMeta = const VerificationMeta(
    'swappedFrom',
  );
  @override
  late final GeneratedColumn<String> swappedFrom = GeneratedColumn<String>(
    'swapped_from',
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
    mealPlanId,
    day,
    slot,
    position,
    recipeId,
    servings,
    swappedFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanMeal> instance, {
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
    if (data.containsKey('meal_plan_id')) {
      context.handle(
        _mealPlanIdMeta,
        mealPlanId.isAcceptableOrUnknown(
          data['meal_plan_id']!,
          _mealPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mealPlanIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    } else if (isInserting) {
      context.missing(_servingsMeta);
    }
    if (data.containsKey('swapped_from')) {
      context.handle(
        _swappedFromMeta,
        swappedFrom.isAcceptableOrUnknown(
          data['swapped_from']!,
          _swappedFromMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanMeal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanMeal(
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
      mealPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_plan_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings'],
      )!,
      swappedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}swapped_from'],
      ),
    );
  }

  @override
  $PlanMealsTable createAlias(String alias) {
    return $PlanMealsTable(attachedDatabase, alias);
  }
}

class PlanMeal extends DataClass implements Insertable<PlanMeal> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String mealPlanId;
  final String day;
  final String slot;
  final int position;
  final String recipeId;
  final double servings;
  final String? swappedFrom;
  const PlanMeal({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.mealPlanId,
    required this.day,
    required this.slot,
    required this.position,
    required this.recipeId,
    required this.servings,
    this.swappedFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['meal_plan_id'] = Variable<String>(mealPlanId);
    map['day'] = Variable<String>(day);
    map['slot'] = Variable<String>(slot);
    map['position'] = Variable<int>(position);
    map['recipe_id'] = Variable<String>(recipeId);
    map['servings'] = Variable<double>(servings);
    if (!nullToAbsent || swappedFrom != null) {
      map['swapped_from'] = Variable<String>(swappedFrom);
    }
    return map;
  }

  PlanMealsCompanion toCompanion(bool nullToAbsent) {
    return PlanMealsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      mealPlanId: Value(mealPlanId),
      day: Value(day),
      slot: Value(slot),
      position: Value(position),
      recipeId: Value(recipeId),
      servings: Value(servings),
      swappedFrom: swappedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(swappedFrom),
    );
  }

  factory PlanMeal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanMeal(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      mealPlanId: serializer.fromJson<String>(json['mealPlanId']),
      day: serializer.fromJson<String>(json['day']),
      slot: serializer.fromJson<String>(json['slot']),
      position: serializer.fromJson<int>(json['position']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      servings: serializer.fromJson<double>(json['servings']),
      swappedFrom: serializer.fromJson<String?>(json['swappedFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'mealPlanId': serializer.toJson<String>(mealPlanId),
      'day': serializer.toJson<String>(day),
      'slot': serializer.toJson<String>(slot),
      'position': serializer.toJson<int>(position),
      'recipeId': serializer.toJson<String>(recipeId),
      'servings': serializer.toJson<double>(servings),
      'swappedFrom': serializer.toJson<String?>(swappedFrom),
    };
  }

  PlanMeal copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? mealPlanId,
    String? day,
    String? slot,
    int? position,
    String? recipeId,
    double? servings,
    Value<String?> swappedFrom = const Value.absent(),
  }) => PlanMeal(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    mealPlanId: mealPlanId ?? this.mealPlanId,
    day: day ?? this.day,
    slot: slot ?? this.slot,
    position: position ?? this.position,
    recipeId: recipeId ?? this.recipeId,
    servings: servings ?? this.servings,
    swappedFrom: swappedFrom.present ? swappedFrom.value : this.swappedFrom,
  );
  PlanMeal copyWithCompanion(PlanMealsCompanion data) {
    return PlanMeal(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      mealPlanId: data.mealPlanId.present
          ? data.mealPlanId.value
          : this.mealPlanId,
      day: data.day.present ? data.day.value : this.day,
      slot: data.slot.present ? data.slot.value : this.slot,
      position: data.position.present ? data.position.value : this.position,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      servings: data.servings.present ? data.servings.value : this.servings,
      swappedFrom: data.swappedFrom.present
          ? data.swappedFrom.value
          : this.swappedFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanMeal(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('position: $position, ')
          ..write('recipeId: $recipeId, ')
          ..write('servings: $servings, ')
          ..write('swappedFrom: $swappedFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    mealPlanId,
    day,
    slot,
    position,
    recipeId,
    servings,
    swappedFrom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanMeal &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.mealPlanId == this.mealPlanId &&
          other.day == this.day &&
          other.slot == this.slot &&
          other.position == this.position &&
          other.recipeId == this.recipeId &&
          other.servings == this.servings &&
          other.swappedFrom == this.swappedFrom);
}

class PlanMealsCompanion extends UpdateCompanion<PlanMeal> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> mealPlanId;
  final Value<String> day;
  final Value<String> slot;
  final Value<int> position;
  final Value<String> recipeId;
  final Value<double> servings;
  final Value<String?> swappedFrom;
  final Value<int> rowid;
  const PlanMealsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.mealPlanId = const Value.absent(),
    this.day = const Value.absent(),
    this.slot = const Value.absent(),
    this.position = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.servings = const Value.absent(),
    this.swappedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanMealsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String mealPlanId,
    required String day,
    required String slot,
    required int position,
    required String recipeId,
    required double servings,
    this.swappedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       mealPlanId = Value(mealPlanId),
       day = Value(day),
       slot = Value(slot),
       position = Value(position),
       recipeId = Value(recipeId),
       servings = Value(servings);
  static Insertable<PlanMeal> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? mealPlanId,
    Expression<String>? day,
    Expression<String>? slot,
    Expression<int>? position,
    Expression<String>? recipeId,
    Expression<double>? servings,
    Expression<String>? swappedFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (mealPlanId != null) 'meal_plan_id': mealPlanId,
      if (day != null) 'day': day,
      if (slot != null) 'slot': slot,
      if (position != null) 'position': position,
      if (recipeId != null) 'recipe_id': recipeId,
      if (servings != null) 'servings': servings,
      if (swappedFrom != null) 'swapped_from': swappedFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanMealsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? mealPlanId,
    Value<String>? day,
    Value<String>? slot,
    Value<int>? position,
    Value<String>? recipeId,
    Value<double>? servings,
    Value<String?>? swappedFrom,
    Value<int>? rowid,
  }) {
    return PlanMealsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      mealPlanId: mealPlanId ?? this.mealPlanId,
      day: day ?? this.day,
      slot: slot ?? this.slot,
      position: position ?? this.position,
      recipeId: recipeId ?? this.recipeId,
      servings: servings ?? this.servings,
      swappedFrom: swappedFrom ?? this.swappedFrom,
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
    if (mealPlanId.present) {
      map['meal_plan_id'] = Variable<String>(mealPlanId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (servings.present) {
      map['servings'] = Variable<double>(servings.value);
    }
    if (swappedFrom.present) {
      map['swapped_from'] = Variable<String>(swappedFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanMealsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('day: $day, ')
          ..write('slot: $slot, ')
          ..write('position: $position, ')
          ..write('recipeId: $recipeId, ')
          ..write('servings: $servings, ')
          ..write('swappedFrom: $swappedFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomPlansTable extends CustomPlans
    with TableInfo<$CustomPlansTable, CustomPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, editedAt, rev, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomPlan> instance, {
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
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomPlan(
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
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomPlansTable createAlias(String alias) {
    return $CustomPlansTable(attachedDatabase, alias);
  }
}

class CustomPlan extends DataClass implements Insertable<CustomPlan> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String name;
  final String createdAt;
  const CustomPlan({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CustomPlansCompanion toCompanion(bool nullToAbsent) {
    return CustomPlansCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory CustomPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomPlan(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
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
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CustomPlan copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? name,
    String? createdAt,
  }) => CustomPlan(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomPlan copyWithCompanion(CustomPlansCompanion data) {
    return CustomPlan(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlan(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, editedAt, rev, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomPlan &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class CustomPlansCompanion extends UpdateCompanion<CustomPlan> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> name;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CustomPlansCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomPlansCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String name,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<CustomPlan> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? name,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomPlansCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? name,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomPlansCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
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
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlansCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomPlanWorkoutsTable extends CustomPlanWorkouts
    with TableInfo<$CustomPlanWorkoutsTable, CustomWorkout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomPlanWorkoutsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customPlanIdMeta = const VerificationMeta(
    'customPlanId',
  );
  @override
  late final GeneratedColumn<String> customPlanId = GeneratedColumn<String>(
    'custom_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> days =
      GeneratedColumn<String>(
        'days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($CustomPlanWorkoutsTable.$converterdays);
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<String> effort = GeneratedColumn<String>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warmUpMeta = const VerificationMeta('warmUp');
  @override
  late final GeneratedColumn<int> warmUp = GeneratedColumn<int>(
    'warm_up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    customPlanId,
    position,
    title,
    kind,
    days,
    minutes,
    effort,
    warmUp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_plan_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomWorkout> instance, {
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
    if (data.containsKey('custom_plan_id')) {
      context.handle(
        _customPlanIdMeta,
        customPlanId.isAcceptableOrUnknown(
          data['custom_plan_id']!,
          _customPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customPlanIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    if (data.containsKey('warm_up')) {
      context.handle(
        _warmUpMeta,
        warmUp.isAcceptableOrUnknown(data['warm_up']!, _warmUpMeta),
      );
    } else if (isInserting) {
      context.missing(_warmUpMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomWorkout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomWorkout(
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
      customPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_plan_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      days: $CustomPlanWorkoutsTable.$converterdays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}days'],
        )!,
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effort'],
      ),
      warmUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warm_up'],
      )!,
    );
  }

  @override
  $CustomPlanWorkoutsTable createAlias(String alias) {
    return $CustomPlanWorkoutsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterdays =
      const StringListConverter();
}

class CustomWorkout extends DataClass implements Insertable<CustomWorkout> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String customPlanId;
  final int position;
  final String title;
  final String kind;
  final List<String> days;
  final int minutes;
  final String? effort;
  final int warmUp;
  const CustomWorkout({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.customPlanId,
    required this.position,
    required this.title,
    required this.kind,
    required this.days,
    required this.minutes,
    this.effort,
    required this.warmUp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['custom_plan_id'] = Variable<String>(customPlanId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['kind'] = Variable<String>(kind);
    {
      map['days'] = Variable<String>(
        $CustomPlanWorkoutsTable.$converterdays.toSql(days),
      );
    }
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<String>(effort);
    }
    map['warm_up'] = Variable<int>(warmUp);
    return map;
  }

  CustomPlanWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return CustomPlanWorkoutsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      customPlanId: Value(customPlanId),
      position: Value(position),
      title: Value(title),
      kind: Value(kind),
      days: Value(days),
      minutes: Value(minutes),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
      warmUp: Value(warmUp),
    );
  }

  factory CustomWorkout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomWorkout(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      customPlanId: serializer.fromJson<String>(json['customPlanId']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      kind: serializer.fromJson<String>(json['kind']),
      days: serializer.fromJson<List<String>>(json['days']),
      minutes: serializer.fromJson<int>(json['minutes']),
      effort: serializer.fromJson<String?>(json['effort']),
      warmUp: serializer.fromJson<int>(json['warmUp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'customPlanId': serializer.toJson<String>(customPlanId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'kind': serializer.toJson<String>(kind),
      'days': serializer.toJson<List<String>>(days),
      'minutes': serializer.toJson<int>(minutes),
      'effort': serializer.toJson<String?>(effort),
      'warmUp': serializer.toJson<int>(warmUp),
    };
  }

  CustomWorkout copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? customPlanId,
    int? position,
    String? title,
    String? kind,
    List<String>? days,
    int? minutes,
    Value<String?> effort = const Value.absent(),
    int? warmUp,
  }) => CustomWorkout(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    customPlanId: customPlanId ?? this.customPlanId,
    position: position ?? this.position,
    title: title ?? this.title,
    kind: kind ?? this.kind,
    days: days ?? this.days,
    minutes: minutes ?? this.minutes,
    effort: effort.present ? effort.value : this.effort,
    warmUp: warmUp ?? this.warmUp,
  );
  CustomWorkout copyWithCompanion(CustomPlanWorkoutsCompanion data) {
    return CustomWorkout(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      customPlanId: data.customPlanId.present
          ? data.customPlanId.value
          : this.customPlanId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      kind: data.kind.present ? data.kind.value : this.kind,
      days: data.days.present ? data.days.value : this.days,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      effort: data.effort.present ? data.effort.value : this.effort,
      warmUp: data.warmUp.present ? data.warmUp.value : this.warmUp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomWorkout(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('days: $days, ')
          ..write('minutes: $minutes, ')
          ..write('effort: $effort, ')
          ..write('warmUp: $warmUp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    customPlanId,
    position,
    title,
    kind,
    days,
    minutes,
    effort,
    warmUp,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomWorkout &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.customPlanId == this.customPlanId &&
          other.position == this.position &&
          other.title == this.title &&
          other.kind == this.kind &&
          other.days == this.days &&
          other.minutes == this.minutes &&
          other.effort == this.effort &&
          other.warmUp == this.warmUp);
}

class CustomPlanWorkoutsCompanion extends UpdateCompanion<CustomWorkout> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> customPlanId;
  final Value<int> position;
  final Value<String> title;
  final Value<String> kind;
  final Value<List<String>> days;
  final Value<int> minutes;
  final Value<String?> effort;
  final Value<int> warmUp;
  final Value<int> rowid;
  const CustomPlanWorkoutsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.customPlanId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.kind = const Value.absent(),
    this.days = const Value.absent(),
    this.minutes = const Value.absent(),
    this.effort = const Value.absent(),
    this.warmUp = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomPlanWorkoutsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String customPlanId,
    required int position,
    required String title,
    required String kind,
    required List<String> days,
    required int minutes,
    this.effort = const Value.absent(),
    required int warmUp,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       customPlanId = Value(customPlanId),
       position = Value(position),
       title = Value(title),
       kind = Value(kind),
       days = Value(days),
       minutes = Value(minutes),
       warmUp = Value(warmUp);
  static Insertable<CustomWorkout> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? customPlanId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<String>? kind,
    Expression<String>? days,
    Expression<int>? minutes,
    Expression<String>? effort,
    Expression<int>? warmUp,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (customPlanId != null) 'custom_plan_id': customPlanId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (days != null) 'days': days,
      if (minutes != null) 'minutes': minutes,
      if (effort != null) 'effort': effort,
      if (warmUp != null) 'warm_up': warmUp,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomPlanWorkoutsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? customPlanId,
    Value<int>? position,
    Value<String>? title,
    Value<String>? kind,
    Value<List<String>>? days,
    Value<int>? minutes,
    Value<String?>? effort,
    Value<int>? warmUp,
    Value<int>? rowid,
  }) {
    return CustomPlanWorkoutsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      customPlanId: customPlanId ?? this.customPlanId,
      position: position ?? this.position,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      days: days ?? this.days,
      minutes: minutes ?? this.minutes,
      effort: effort ?? this.effort,
      warmUp: warmUp ?? this.warmUp,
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
    if (customPlanId.present) {
      map['custom_plan_id'] = Variable<String>(customPlanId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (days.present) {
      map['days'] = Variable<String>(
        $CustomPlanWorkoutsTable.$converterdays.toSql(days.value),
      );
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (effort.present) {
      map['effort'] = Variable<String>(effort.value);
    }
    if (warmUp.present) {
      map['warm_up'] = Variable<int>(warmUp.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlanWorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('days: $days, ')
          ..write('minutes: $minutes, ')
          ..write('effort: $effort, ')
          ..write('warmUp: $warmUp, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomPlanExercisesTable extends CustomPlanExercises
    with TableInfo<$CustomPlanExercisesTable, CustomExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomPlanExercisesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customWorkoutIdMeta = const VerificationMeta(
    'customWorkoutId',
  );
  @override
  late final GeneratedColumn<String> customWorkoutId = GeneratedColumn<String>(
    'custom_workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    customWorkoutId,
    position,
    exerciseId,
    sets,
    reps,
    seconds,
    restSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_plan_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomExercise> instance, {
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
    if (data.containsKey('custom_workout_id')) {
      context.handle(
        _customWorkoutIdMeta,
        customWorkoutId.isAcceptableOrUnknown(
          data['custom_workout_id']!,
          _customWorkoutIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customWorkoutIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restSecondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomExercise(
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
      customWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_workout_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
    );
  }

  @override
  $CustomPlanExercisesTable createAlias(String alias) {
    return $CustomPlanExercisesTable(attachedDatabase, alias);
  }
}

class CustomExercise extends DataClass implements Insertable<CustomExercise> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String customWorkoutId;
  final int position;
  final String exerciseId;
  final int sets;
  final int? reps;
  final int? seconds;
  final int restSeconds;
  const CustomExercise({
    required this.id,
    required this.editedAt,
    required this.rev,
    required this.customWorkoutId,
    required this.position,
    required this.exerciseId,
    required this.sets,
    this.reps,
    this.seconds,
    required this.restSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    map['custom_workout_id'] = Variable<String>(customWorkoutId);
    map['position'] = Variable<int>(position);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sets'] = Variable<int>(sets);
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    map['rest_seconds'] = Variable<int>(restSeconds);
    return map;
  }

  CustomPlanExercisesCompanion toCompanion(bool nullToAbsent) {
    return CustomPlanExercisesCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      customWorkoutId: Value(customWorkoutId),
      position: Value(position),
      exerciseId: Value(exerciseId),
      sets: Value(sets),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      restSeconds: Value(restSeconds),
    );
  }

  factory CustomExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomExercise(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      customWorkoutId: serializer.fromJson<String>(json['customWorkoutId']),
      position: serializer.fromJson<int>(json['position']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<int?>(json['reps']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'customWorkoutId': serializer.toJson<String>(customWorkoutId),
      'position': serializer.toJson<int>(position),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<int?>(reps),
      'seconds': serializer.toJson<int?>(seconds),
      'restSeconds': serializer.toJson<int>(restSeconds),
    };
  }

  CustomExercise copyWith({
    String? id,
    String? editedAt,
    int? rev,
    String? customWorkoutId,
    int? position,
    String? exerciseId,
    int? sets,
    Value<int?> reps = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    int? restSeconds,
  }) => CustomExercise(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    customWorkoutId: customWorkoutId ?? this.customWorkoutId,
    position: position ?? this.position,
    exerciseId: exerciseId ?? this.exerciseId,
    sets: sets ?? this.sets,
    reps: reps.present ? reps.value : this.reps,
    seconds: seconds.present ? seconds.value : this.seconds,
    restSeconds: restSeconds ?? this.restSeconds,
  );
  CustomExercise copyWithCompanion(CustomPlanExercisesCompanion data) {
    return CustomExercise(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      customWorkoutId: data.customWorkoutId.present
          ? data.customWorkoutId.value
          : this.customWorkoutId,
      position: data.position.present ? data.position.value : this.position,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomExercise(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('restSeconds: $restSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    customWorkoutId,
    position,
    exerciseId,
    sets,
    reps,
    seconds,
    restSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomExercise &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.customWorkoutId == this.customWorkoutId &&
          other.position == this.position &&
          other.exerciseId == this.exerciseId &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.seconds == this.seconds &&
          other.restSeconds == this.restSeconds);
}

class CustomPlanExercisesCompanion extends UpdateCompanion<CustomExercise> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String> customWorkoutId;
  final Value<int> position;
  final Value<String> exerciseId;
  final Value<int> sets;
  final Value<int?> reps;
  final Value<int?> seconds;
  final Value<int> restSeconds;
  final Value<int> rowid;
  const CustomPlanExercisesCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.customWorkoutId = const Value.absent(),
    this.position = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomPlanExercisesCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    required String customWorkoutId,
    required int position,
    required String exerciseId,
    required int sets,
    this.reps = const Value.absent(),
    this.seconds = const Value.absent(),
    required int restSeconds,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       customWorkoutId = Value(customWorkoutId),
       position = Value(position),
       exerciseId = Value(exerciseId),
       sets = Value(sets),
       restSeconds = Value(restSeconds);
  static Insertable<CustomExercise> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? customWorkoutId,
    Expression<int>? position,
    Expression<String>? exerciseId,
    Expression<int>? sets,
    Expression<int>? reps,
    Expression<int>? seconds,
    Expression<int>? restSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (customWorkoutId != null) 'custom_workout_id': customWorkoutId,
      if (position != null) 'position': position,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (seconds != null) 'seconds': seconds,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomPlanExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String>? customWorkoutId,
    Value<int>? position,
    Value<String>? exerciseId,
    Value<int>? sets,
    Value<int?>? reps,
    Value<int?>? seconds,
    Value<int>? restSeconds,
    Value<int>? rowid,
  }) {
    return CustomPlanExercisesCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      customWorkoutId: customWorkoutId ?? this.customWorkoutId,
      position: position ?? this.position,
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      restSeconds: restSeconds ?? this.restSeconds,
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
    if (customWorkoutId.present) {
      map['custom_workout_id'] = Variable<String>(customWorkoutId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlanExercisesCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('position: $position, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('seconds: $seconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomPlanFoodsTable extends CustomPlanFoods
    with TableInfo<$CustomPlanFoodsTable, CustomPlanFood> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomPlanFoodsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _foodRefMeta = const VerificationMeta(
    'foodRef',
  );
  @override
  late final GeneratedColumn<String> foodRef = GeneratedColumn<String>(
    'food_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Amounts, String> nutrients =
      GeneratedColumn<String>(
        'nutrients',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amounts>($CustomPlanFoodsTable.$converternutrients);
  static const VerificationMeta _customPlanIdMeta = const VerificationMeta(
    'customPlanId',
  );
  @override
  late final GeneratedColumn<String> customPlanId = GeneratedColumn<String>(
    'custom_plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> days =
      GeneratedColumn<String>(
        'days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($CustomPlanFoodsTable.$converterdays);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    customPlanId,
    days,
    slot,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_plan_foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomPlanFood> instance, {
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
    if (data.containsKey('food_ref')) {
      context.handle(
        _foodRefMeta,
        foodRef.isAcceptableOrUnknown(data['food_ref']!, _foodRefMeta),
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    }
    if (data.containsKey('custom_plan_id')) {
      context.handle(
        _customPlanIdMeta,
        customPlanId.isAcceptableOrUnknown(
          data['custom_plan_id']!,
          _customPlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customPlanIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomPlanFood map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomPlanFood(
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
      foodRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_ref'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      ),
      nutrients: $CustomPlanFoodsTable.$converternutrients.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nutrients'],
        )!,
      ),
      customPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_plan_id'],
      )!,
      days: $CustomPlanFoodsTable.$converterdays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}days'],
        )!,
      ),
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $CustomPlanFoodsTable createAlias(String alias) {
    return $CustomPlanFoodsTable(attachedDatabase, alias);
  }

  static TypeConverter<Amounts, String> $converternutrients =
      const AmountsConverter();
  static TypeConverter<List<String>, String> $converterdays =
      const StringListConverter();
}

class CustomPlanFood extends DataClass implements Insertable<CustomPlanFood> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? foodRef;
  final String name;
  final String? brand;
  final double amount;
  final String unit;
  final double? grams;
  final Amounts nutrients;
  final String customPlanId;
  final List<String> days;
  final String slot;
  final int position;
  const CustomPlanFood({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.foodRef,
    required this.name,
    this.brand,
    required this.amount,
    required this.unit,
    this.grams,
    required this.nutrients,
    required this.customPlanId,
    required this.days,
    required this.slot,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || foodRef != null) {
      map['food_ref'] = Variable<String>(foodRef);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['amount'] = Variable<double>(amount);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || grams != null) {
      map['grams'] = Variable<double>(grams);
    }
    {
      map['nutrients'] = Variable<String>(
        $CustomPlanFoodsTable.$converternutrients.toSql(nutrients),
      );
    }
    map['custom_plan_id'] = Variable<String>(customPlanId);
    {
      map['days'] = Variable<String>(
        $CustomPlanFoodsTable.$converterdays.toSql(days),
      );
    }
    map['slot'] = Variable<String>(slot);
    map['position'] = Variable<int>(position);
    return map;
  }

  CustomPlanFoodsCompanion toCompanion(bool nullToAbsent) {
    return CustomPlanFoodsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      foodRef: foodRef == null && nullToAbsent
          ? const Value.absent()
          : Value(foodRef),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      amount: Value(amount),
      unit: Value(unit),
      grams: grams == null && nullToAbsent
          ? const Value.absent()
          : Value(grams),
      nutrients: Value(nutrients),
      customPlanId: Value(customPlanId),
      days: Value(days),
      slot: Value(slot),
      position: Value(position),
    );
  }

  factory CustomPlanFood.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomPlanFood(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      foodRef: serializer.fromJson<String?>(json['foodRef']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      amount: serializer.fromJson<double>(json['amount']),
      unit: serializer.fromJson<String>(json['unit']),
      grams: serializer.fromJson<double?>(json['grams']),
      nutrients: serializer.fromJson<Amounts>(json['nutrients']),
      customPlanId: serializer.fromJson<String>(json['customPlanId']),
      days: serializer.fromJson<List<String>>(json['days']),
      slot: serializer.fromJson<String>(json['slot']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'foodRef': serializer.toJson<String?>(foodRef),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'amount': serializer.toJson<double>(amount),
      'unit': serializer.toJson<String>(unit),
      'grams': serializer.toJson<double?>(grams),
      'nutrients': serializer.toJson<Amounts>(nutrients),
      'customPlanId': serializer.toJson<String>(customPlanId),
      'days': serializer.toJson<List<String>>(days),
      'slot': serializer.toJson<String>(slot),
      'position': serializer.toJson<int>(position),
    };
  }

  CustomPlanFood copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> foodRef = const Value.absent(),
    String? name,
    Value<String?> brand = const Value.absent(),
    double? amount,
    String? unit,
    Value<double?> grams = const Value.absent(),
    Amounts? nutrients,
    String? customPlanId,
    List<String>? days,
    String? slot,
    int? position,
  }) => CustomPlanFood(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    foodRef: foodRef.present ? foodRef.value : this.foodRef,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    amount: amount ?? this.amount,
    unit: unit ?? this.unit,
    grams: grams.present ? grams.value : this.grams,
    nutrients: nutrients ?? this.nutrients,
    customPlanId: customPlanId ?? this.customPlanId,
    days: days ?? this.days,
    slot: slot ?? this.slot,
    position: position ?? this.position,
  );
  CustomPlanFood copyWithCompanion(CustomPlanFoodsCompanion data) {
    return CustomPlanFood(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      foodRef: data.foodRef.present ? data.foodRef.value : this.foodRef,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      grams: data.grams.present ? data.grams.value : this.grams,
      nutrients: data.nutrients.present ? data.nutrients.value : this.nutrients,
      customPlanId: data.customPlanId.present
          ? data.customPlanId.value
          : this.customPlanId,
      days: data.days.present ? data.days.value : this.days,
      slot: data.slot.present ? data.slot.value : this.slot,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlanFood(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('days: $days, ')
          ..write('slot: $slot, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editedAt,
    rev,
    foodRef,
    name,
    brand,
    amount,
    unit,
    grams,
    nutrients,
    customPlanId,
    days,
    slot,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomPlanFood &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.foodRef == this.foodRef &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.grams == this.grams &&
          other.nutrients == this.nutrients &&
          other.customPlanId == this.customPlanId &&
          other.days == this.days &&
          other.slot == this.slot &&
          other.position == this.position);
}

class CustomPlanFoodsCompanion extends UpdateCompanion<CustomPlanFood> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> foodRef;
  final Value<String> name;
  final Value<String?> brand;
  final Value<double> amount;
  final Value<String> unit;
  final Value<double?> grams;
  final Value<Amounts> nutrients;
  final Value<String> customPlanId;
  final Value<List<String>> days;
  final Value<String> slot;
  final Value<int> position;
  final Value<int> rowid;
  const CustomPlanFoodsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.grams = const Value.absent(),
    this.nutrients = const Value.absent(),
    this.customPlanId = const Value.absent(),
    this.days = const Value.absent(),
    this.slot = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomPlanFoodsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.foodRef = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    required double amount,
    required String unit,
    this.grams = const Value.absent(),
    required Amounts nutrients,
    required String customPlanId,
    required List<String> days,
    required String slot,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       name = Value(name),
       amount = Value(amount),
       unit = Value(unit),
       nutrients = Value(nutrients),
       customPlanId = Value(customPlanId),
       days = Value(days),
       slot = Value(slot),
       position = Value(position);
  static Insertable<CustomPlanFood> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? foodRef,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<double>? amount,
    Expression<String>? unit,
    Expression<double>? grams,
    Expression<String>? nutrients,
    Expression<String>? customPlanId,
    Expression<String>? days,
    Expression<String>? slot,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (foodRef != null) 'food_ref': foodRef,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (grams != null) 'grams': grams,
      if (nutrients != null) 'nutrients': nutrients,
      if (customPlanId != null) 'custom_plan_id': customPlanId,
      if (days != null) 'days': days,
      if (slot != null) 'slot': slot,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomPlanFoodsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? foodRef,
    Value<String>? name,
    Value<String?>? brand,
    Value<double>? amount,
    Value<String>? unit,
    Value<double?>? grams,
    Value<Amounts>? nutrients,
    Value<String>? customPlanId,
    Value<List<String>>? days,
    Value<String>? slot,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return CustomPlanFoodsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      foodRef: foodRef ?? this.foodRef,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      grams: grams ?? this.grams,
      nutrients: nutrients ?? this.nutrients,
      customPlanId: customPlanId ?? this.customPlanId,
      days: days ?? this.days,
      slot: slot ?? this.slot,
      position: position ?? this.position,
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
    if (foodRef.present) {
      map['food_ref'] = Variable<String>(foodRef.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (nutrients.present) {
      map['nutrients'] = Variable<String>(
        $CustomPlanFoodsTable.$converternutrients.toSql(nutrients.value),
      );
    }
    if (customPlanId.present) {
      map['custom_plan_id'] = Variable<String>(customPlanId.value);
    }
    if (days.present) {
      map['days'] = Variable<String>(
        $CustomPlanFoodsTable.$converterdays.toSql(days.value),
      );
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomPlanFoodsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('foodRef: $foodRef, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('grams: $grams, ')
          ..write('nutrients: $nutrients, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('days: $days, ')
          ..write('slot: $slot, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanChoicesTable extends PlanChoices
    with TableInfo<$PlanChoicesTable, PlanChoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanChoicesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customPlanIdMeta = const VerificationMeta(
    'customPlanId',
  );
  @override
  late final GeneratedColumn<String> customPlanId = GeneratedColumn<String>(
    'custom_plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedOnMeta = const VerificationMeta(
    'startedOn',
  );
  @override
  late final GeneratedColumn<String> startedOn = GeneratedColumn<String>(
    'started_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chosenAtMeta = const VerificationMeta(
    'chosenAt',
  );
  @override
  late final GeneratedColumn<String> chosenAt = GeneratedColumn<String>(
    'chosen_at',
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
    customPlanId,
    startedOn,
    chosenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanChoice> instance, {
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
    if (data.containsKey('custom_plan_id')) {
      context.handle(
        _customPlanIdMeta,
        customPlanId.isAcceptableOrUnknown(
          data['custom_plan_id']!,
          _customPlanIdMeta,
        ),
      );
    }
    if (data.containsKey('started_on')) {
      context.handle(
        _startedOnMeta,
        startedOn.isAcceptableOrUnknown(data['started_on']!, _startedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startedOnMeta);
    }
    if (data.containsKey('chosen_at')) {
      context.handle(
        _chosenAtMeta,
        chosenAt.isAcceptableOrUnknown(data['chosen_at']!, _chosenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_chosenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanChoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanChoice(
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
      customPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_plan_id'],
      ),
      startedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_on'],
      )!,
      chosenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chosen_at'],
      )!,
    );
  }

  @override
  $PlanChoicesTable createAlias(String alias) {
    return $PlanChoicesTable(attachedDatabase, alias);
  }
}

class PlanChoice extends DataClass implements Insertable<PlanChoice> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? customPlanId;
  final String startedOn;
  final String chosenAt;
  const PlanChoice({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.customPlanId,
    required this.startedOn,
    required this.chosenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || customPlanId != null) {
      map['custom_plan_id'] = Variable<String>(customPlanId);
    }
    map['started_on'] = Variable<String>(startedOn);
    map['chosen_at'] = Variable<String>(chosenAt);
    return map;
  }

  PlanChoicesCompanion toCompanion(bool nullToAbsent) {
    return PlanChoicesCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      customPlanId: customPlanId == null && nullToAbsent
          ? const Value.absent()
          : Value(customPlanId),
      startedOn: Value(startedOn),
      chosenAt: Value(chosenAt),
    );
  }

  factory PlanChoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanChoice(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      customPlanId: serializer.fromJson<String?>(json['customPlanId']),
      startedOn: serializer.fromJson<String>(json['startedOn']),
      chosenAt: serializer.fromJson<String>(json['chosenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'customPlanId': serializer.toJson<String?>(customPlanId),
      'startedOn': serializer.toJson<String>(startedOn),
      'chosenAt': serializer.toJson<String>(chosenAt),
    };
  }

  PlanChoice copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> customPlanId = const Value.absent(),
    String? startedOn,
    String? chosenAt,
  }) => PlanChoice(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    customPlanId: customPlanId.present ? customPlanId.value : this.customPlanId,
    startedOn: startedOn ?? this.startedOn,
    chosenAt: chosenAt ?? this.chosenAt,
  );
  PlanChoice copyWithCompanion(PlanChoicesCompanion data) {
    return PlanChoice(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      customPlanId: data.customPlanId.present
          ? data.customPlanId.value
          : this.customPlanId,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      chosenAt: data.chosenAt.present ? data.chosenAt.value : this.chosenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanChoice(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('startedOn: $startedOn, ')
          ..write('chosenAt: $chosenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, editedAt, rev, customPlanId, startedOn, chosenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanChoice &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.customPlanId == this.customPlanId &&
          other.startedOn == this.startedOn &&
          other.chosenAt == this.chosenAt);
}

class PlanChoicesCompanion extends UpdateCompanion<PlanChoice> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> customPlanId;
  final Value<String> startedOn;
  final Value<String> chosenAt;
  final Value<int> rowid;
  const PlanChoicesCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.customPlanId = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.chosenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanChoicesCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.customPlanId = const Value.absent(),
    required String startedOn,
    required String chosenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       startedOn = Value(startedOn),
       chosenAt = Value(chosenAt);
  static Insertable<PlanChoice> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? customPlanId,
    Expression<String>? startedOn,
    Expression<String>? chosenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (customPlanId != null) 'custom_plan_id': customPlanId,
      if (startedOn != null) 'started_on': startedOn,
      if (chosenAt != null) 'chosen_at': chosenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanChoicesCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? customPlanId,
    Value<String>? startedOn,
    Value<String>? chosenAt,
    Value<int>? rowid,
  }) {
    return PlanChoicesCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      customPlanId: customPlanId ?? this.customPlanId,
      startedOn: startedOn ?? this.startedOn,
      chosenAt: chosenAt ?? this.chosenAt,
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
    if (customPlanId.present) {
      map['custom_plan_id'] = Variable<String>(customPlanId.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(startedOn.value);
    }
    if (chosenAt.present) {
      map['chosen_at'] = Variable<String>(chosenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanChoicesCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('startedOn: $startedOn, ')
          ..write('chosenAt: $chosenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PredictionsTable extends Predictions
    with TableInfo<$PredictionsTable, SavedPrediction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PredictionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customPlanIdMeta = const VerificationMeta(
    'customPlanId',
  );
  @override
  late final GeneratedColumn<String> customPlanId = GeneratedColumn<String>(
    'custom_plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planNameMeta = const VerificationMeta(
    'planName',
  );
  @override
  late final GeneratedColumn<String> planName = GeneratedColumn<String>(
    'plan_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<String> madeAt = GeneratedColumn<String>(
    'made_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<int> engineVersion = GeneratedColumn<int>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _femaleMeta = const VerificationMeta('female');
  @override
  late final GeneratedColumn<int> female = GeneratedColumn<int>(
    'female',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatPercentMeta = const VerificationMeta(
    'fatPercent',
  );
  @override
  late final GeneratedColumn<double> fatPercent = GeneratedColumn<double>(
    'fat_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<double> activity = GeneratedColumn<double>(
    'activity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intakeChangeMeta = const VerificationMeta(
    'intakeChange',
  );
  @override
  late final GeneratedColumn<double> intakeChange = GeneratedColumn<double>(
    'intake_change',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityChangeMeta = const VerificationMeta(
    'activityChange',
  );
  @override
  late final GeneratedColumn<double> activityChange = GeneratedColumn<double>(
    'activity_change',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _musclePerDayMeta = const VerificationMeta(
    'musclePerDay',
  );
  @override
  late final GeneratedColumn<double> musclePerDay = GeneratedColumn<double>(
    'muscle_per_day',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbShareMeta = const VerificationMeta(
    'carbShare',
  );
  @override
  late final GeneratedColumn<double> carbShare = GeneratedColumn<double>(
    'carb_share',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctionMeta = const VerificationMeta(
    'correction',
  );
  @override
  late final GeneratedColumn<double> correction = GeneratedColumn<double>(
    'correction',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<double>, String> low =
      GeneratedColumn<String>(
        'low',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<double>>($PredictionsTable.$converterlow);
  @override
  late final GeneratedColumnWithTypeConverter<List<double>, String> middle =
      GeneratedColumn<String>(
        'middle',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<double>>($PredictionsTable.$convertermiddle);
  @override
  late final GeneratedColumnWithTypeConverter<List<double>, String> high =
      GeneratedColumn<String>(
        'high',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<double>>($PredictionsTable.$converterhigh);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editedAt,
    rev,
    customPlanId,
    planName,
    startsOn,
    days,
    madeAt,
    engineVersion,
    female,
    age,
    heightCm,
    weightKg,
    fatPercent,
    activity,
    intakeChange,
    activityChange,
    musclePerDay,
    carbShare,
    correction,
    low,
    middle,
    high,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'predictions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedPrediction> instance, {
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
    if (data.containsKey('custom_plan_id')) {
      context.handle(
        _customPlanIdMeta,
        customPlanId.isAcceptableOrUnknown(
          data['custom_plan_id']!,
          _customPlanIdMeta,
        ),
      );
    }
    if (data.containsKey('plan_name')) {
      context.handle(
        _planNameMeta,
        planName.isAcceptableOrUnknown(data['plan_name']!, _planNameMeta),
      );
    } else if (isInserting) {
      context.missing(_planNameMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    } else if (isInserting) {
      context.missing(_daysMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_madeAtMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('female')) {
      context.handle(
        _femaleMeta,
        female.isAcceptableOrUnknown(data['female']!, _femaleMeta),
      );
    } else if (isInserting) {
      context.missing(_femaleMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('fat_percent')) {
      context.handle(
        _fatPercentMeta,
        fatPercent.isAcceptableOrUnknown(data['fat_percent']!, _fatPercentMeta),
      );
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    } else if (isInserting) {
      context.missing(_activityMeta);
    }
    if (data.containsKey('intake_change')) {
      context.handle(
        _intakeChangeMeta,
        intakeChange.isAcceptableOrUnknown(
          data['intake_change']!,
          _intakeChangeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intakeChangeMeta);
    }
    if (data.containsKey('activity_change')) {
      context.handle(
        _activityChangeMeta,
        activityChange.isAcceptableOrUnknown(
          data['activity_change']!,
          _activityChangeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityChangeMeta);
    }
    if (data.containsKey('muscle_per_day')) {
      context.handle(
        _musclePerDayMeta,
        musclePerDay.isAcceptableOrUnknown(
          data['muscle_per_day']!,
          _musclePerDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_musclePerDayMeta);
    }
    if (data.containsKey('carb_share')) {
      context.handle(
        _carbShareMeta,
        carbShare.isAcceptableOrUnknown(data['carb_share']!, _carbShareMeta),
      );
    } else if (isInserting) {
      context.missing(_carbShareMeta);
    }
    if (data.containsKey('correction')) {
      context.handle(
        _correctionMeta,
        correction.isAcceptableOrUnknown(data['correction']!, _correctionMeta),
      );
    } else if (isInserting) {
      context.missing(_correctionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedPrediction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPrediction(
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
      customPlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_plan_id'],
      ),
      planName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_name'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}made_at'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}engine_version'],
      )!,
      female: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}female'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      fatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_percent'],
      ),
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}activity'],
      )!,
      intakeChange: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}intake_change'],
      )!,
      activityChange: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}activity_change'],
      )!,
      musclePerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}muscle_per_day'],
      )!,
      carbShare: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carb_share'],
      )!,
      correction: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}correction'],
      )!,
      low: $PredictionsTable.$converterlow.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}low'],
        )!,
      ),
      middle: $PredictionsTable.$convertermiddle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}middle'],
        )!,
      ),
      high: $PredictionsTable.$converterhigh.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}high'],
        )!,
      ),
    );
  }

  @override
  $PredictionsTable createAlias(String alias) {
    return $PredictionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<double>, String> $converterlow =
      const NumbersConverter();
  static TypeConverter<List<double>, String> $convertermiddle =
      const NumbersConverter();
  static TypeConverter<List<double>, String> $converterhigh =
      const NumbersConverter();
}

class SavedPrediction extends DataClass implements Insertable<SavedPrediction> {
  final String id;
  final String editedAt;

  /// The server version this row came from, or 0 if it was never synced.
  final int rev;
  final String? customPlanId;
  final String planName;
  final String startsOn;
  final int days;
  final String madeAt;
  final int engineVersion;
  final int female;
  final int age;
  final double heightCm;
  final double weightKg;
  final double? fatPercent;
  final double activity;
  final double intakeChange;
  final double activityChange;
  final double musclePerDay;
  final double carbShare;
  final double correction;
  final List<double> low;
  final List<double> middle;
  final List<double> high;
  const SavedPrediction({
    required this.id,
    required this.editedAt,
    required this.rev,
    this.customPlanId,
    required this.planName,
    required this.startsOn,
    required this.days,
    required this.madeAt,
    required this.engineVersion,
    required this.female,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.fatPercent,
    required this.activity,
    required this.intakeChange,
    required this.activityChange,
    required this.musclePerDay,
    required this.carbShare,
    required this.correction,
    required this.low,
    required this.middle,
    required this.high,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['edited_at'] = Variable<String>(editedAt);
    map['rev'] = Variable<int>(rev);
    if (!nullToAbsent || customPlanId != null) {
      map['custom_plan_id'] = Variable<String>(customPlanId);
    }
    map['plan_name'] = Variable<String>(planName);
    map['starts_on'] = Variable<String>(startsOn);
    map['days'] = Variable<int>(days);
    map['made_at'] = Variable<String>(madeAt);
    map['engine_version'] = Variable<int>(engineVersion);
    map['female'] = Variable<int>(female);
    map['age'] = Variable<int>(age);
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || fatPercent != null) {
      map['fat_percent'] = Variable<double>(fatPercent);
    }
    map['activity'] = Variable<double>(activity);
    map['intake_change'] = Variable<double>(intakeChange);
    map['activity_change'] = Variable<double>(activityChange);
    map['muscle_per_day'] = Variable<double>(musclePerDay);
    map['carb_share'] = Variable<double>(carbShare);
    map['correction'] = Variable<double>(correction);
    {
      map['low'] = Variable<String>($PredictionsTable.$converterlow.toSql(low));
    }
    {
      map['middle'] = Variable<String>(
        $PredictionsTable.$convertermiddle.toSql(middle),
      );
    }
    {
      map['high'] = Variable<String>(
        $PredictionsTable.$converterhigh.toSql(high),
      );
    }
    return map;
  }

  PredictionsCompanion toCompanion(bool nullToAbsent) {
    return PredictionsCompanion(
      id: Value(id),
      editedAt: Value(editedAt),
      rev: Value(rev),
      customPlanId: customPlanId == null && nullToAbsent
          ? const Value.absent()
          : Value(customPlanId),
      planName: Value(planName),
      startsOn: Value(startsOn),
      days: Value(days),
      madeAt: Value(madeAt),
      engineVersion: Value(engineVersion),
      female: Value(female),
      age: Value(age),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
      fatPercent: fatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(fatPercent),
      activity: Value(activity),
      intakeChange: Value(intakeChange),
      activityChange: Value(activityChange),
      musclePerDay: Value(musclePerDay),
      carbShare: Value(carbShare),
      correction: Value(correction),
      low: Value(low),
      middle: Value(middle),
      high: Value(high),
    );
  }

  factory SavedPrediction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPrediction(
      id: serializer.fromJson<String>(json['id']),
      editedAt: serializer.fromJson<String>(json['editedAt']),
      rev: serializer.fromJson<int>(json['rev']),
      customPlanId: serializer.fromJson<String?>(json['customPlanId']),
      planName: serializer.fromJson<String>(json['planName']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      days: serializer.fromJson<int>(json['days']),
      madeAt: serializer.fromJson<String>(json['madeAt']),
      engineVersion: serializer.fromJson<int>(json['engineVersion']),
      female: serializer.fromJson<int>(json['female']),
      age: serializer.fromJson<int>(json['age']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      fatPercent: serializer.fromJson<double?>(json['fatPercent']),
      activity: serializer.fromJson<double>(json['activity']),
      intakeChange: serializer.fromJson<double>(json['intakeChange']),
      activityChange: serializer.fromJson<double>(json['activityChange']),
      musclePerDay: serializer.fromJson<double>(json['musclePerDay']),
      carbShare: serializer.fromJson<double>(json['carbShare']),
      correction: serializer.fromJson<double>(json['correction']),
      low: serializer.fromJson<List<double>>(json['low']),
      middle: serializer.fromJson<List<double>>(json['middle']),
      high: serializer.fromJson<List<double>>(json['high']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editedAt': serializer.toJson<String>(editedAt),
      'rev': serializer.toJson<int>(rev),
      'customPlanId': serializer.toJson<String?>(customPlanId),
      'planName': serializer.toJson<String>(planName),
      'startsOn': serializer.toJson<String>(startsOn),
      'days': serializer.toJson<int>(days),
      'madeAt': serializer.toJson<String>(madeAt),
      'engineVersion': serializer.toJson<int>(engineVersion),
      'female': serializer.toJson<int>(female),
      'age': serializer.toJson<int>(age),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
      'fatPercent': serializer.toJson<double?>(fatPercent),
      'activity': serializer.toJson<double>(activity),
      'intakeChange': serializer.toJson<double>(intakeChange),
      'activityChange': serializer.toJson<double>(activityChange),
      'musclePerDay': serializer.toJson<double>(musclePerDay),
      'carbShare': serializer.toJson<double>(carbShare),
      'correction': serializer.toJson<double>(correction),
      'low': serializer.toJson<List<double>>(low),
      'middle': serializer.toJson<List<double>>(middle),
      'high': serializer.toJson<List<double>>(high),
    };
  }

  SavedPrediction copyWith({
    String? id,
    String? editedAt,
    int? rev,
    Value<String?> customPlanId = const Value.absent(),
    String? planName,
    String? startsOn,
    int? days,
    String? madeAt,
    int? engineVersion,
    int? female,
    int? age,
    double? heightCm,
    double? weightKg,
    Value<double?> fatPercent = const Value.absent(),
    double? activity,
    double? intakeChange,
    double? activityChange,
    double? musclePerDay,
    double? carbShare,
    double? correction,
    List<double>? low,
    List<double>? middle,
    List<double>? high,
  }) => SavedPrediction(
    id: id ?? this.id,
    editedAt: editedAt ?? this.editedAt,
    rev: rev ?? this.rev,
    customPlanId: customPlanId.present ? customPlanId.value : this.customPlanId,
    planName: planName ?? this.planName,
    startsOn: startsOn ?? this.startsOn,
    days: days ?? this.days,
    madeAt: madeAt ?? this.madeAt,
    engineVersion: engineVersion ?? this.engineVersion,
    female: female ?? this.female,
    age: age ?? this.age,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    fatPercent: fatPercent.present ? fatPercent.value : this.fatPercent,
    activity: activity ?? this.activity,
    intakeChange: intakeChange ?? this.intakeChange,
    activityChange: activityChange ?? this.activityChange,
    musclePerDay: musclePerDay ?? this.musclePerDay,
    carbShare: carbShare ?? this.carbShare,
    correction: correction ?? this.correction,
    low: low ?? this.low,
    middle: middle ?? this.middle,
    high: high ?? this.high,
  );
  SavedPrediction copyWithCompanion(PredictionsCompanion data) {
    return SavedPrediction(
      id: data.id.present ? data.id.value : this.id,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
      rev: data.rev.present ? data.rev.value : this.rev,
      customPlanId: data.customPlanId.present
          ? data.customPlanId.value
          : this.customPlanId,
      planName: data.planName.present ? data.planName.value : this.planName,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      days: data.days.present ? data.days.value : this.days,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      female: data.female.present ? data.female.value : this.female,
      age: data.age.present ? data.age.value : this.age,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      fatPercent: data.fatPercent.present
          ? data.fatPercent.value
          : this.fatPercent,
      activity: data.activity.present ? data.activity.value : this.activity,
      intakeChange: data.intakeChange.present
          ? data.intakeChange.value
          : this.intakeChange,
      activityChange: data.activityChange.present
          ? data.activityChange.value
          : this.activityChange,
      musclePerDay: data.musclePerDay.present
          ? data.musclePerDay.value
          : this.musclePerDay,
      carbShare: data.carbShare.present ? data.carbShare.value : this.carbShare,
      correction: data.correction.present
          ? data.correction.value
          : this.correction,
      low: data.low.present ? data.low.value : this.low,
      middle: data.middle.present ? data.middle.value : this.middle,
      high: data.high.present ? data.high.value : this.high,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPrediction(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('planName: $planName, ')
          ..write('startsOn: $startsOn, ')
          ..write('days: $days, ')
          ..write('madeAt: $madeAt, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('female: $female, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('fatPercent: $fatPercent, ')
          ..write('activity: $activity, ')
          ..write('intakeChange: $intakeChange, ')
          ..write('activityChange: $activityChange, ')
          ..write('musclePerDay: $musclePerDay, ')
          ..write('carbShare: $carbShare, ')
          ..write('correction: $correction, ')
          ..write('low: $low, ')
          ..write('middle: $middle, ')
          ..write('high: $high')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    editedAt,
    rev,
    customPlanId,
    planName,
    startsOn,
    days,
    madeAt,
    engineVersion,
    female,
    age,
    heightCm,
    weightKg,
    fatPercent,
    activity,
    intakeChange,
    activityChange,
    musclePerDay,
    carbShare,
    correction,
    low,
    middle,
    high,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPrediction &&
          other.id == this.id &&
          other.editedAt == this.editedAt &&
          other.rev == this.rev &&
          other.customPlanId == this.customPlanId &&
          other.planName == this.planName &&
          other.startsOn == this.startsOn &&
          other.days == this.days &&
          other.madeAt == this.madeAt &&
          other.engineVersion == this.engineVersion &&
          other.female == this.female &&
          other.age == this.age &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.fatPercent == this.fatPercent &&
          other.activity == this.activity &&
          other.intakeChange == this.intakeChange &&
          other.activityChange == this.activityChange &&
          other.musclePerDay == this.musclePerDay &&
          other.carbShare == this.carbShare &&
          other.correction == this.correction &&
          other.low == this.low &&
          other.middle == this.middle &&
          other.high == this.high);
}

class PredictionsCompanion extends UpdateCompanion<SavedPrediction> {
  final Value<String> id;
  final Value<String> editedAt;
  final Value<int> rev;
  final Value<String?> customPlanId;
  final Value<String> planName;
  final Value<String> startsOn;
  final Value<int> days;
  final Value<String> madeAt;
  final Value<int> engineVersion;
  final Value<int> female;
  final Value<int> age;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<double?> fatPercent;
  final Value<double> activity;
  final Value<double> intakeChange;
  final Value<double> activityChange;
  final Value<double> musclePerDay;
  final Value<double> carbShare;
  final Value<double> correction;
  final Value<List<double>> low;
  final Value<List<double>> middle;
  final Value<List<double>> high;
  final Value<int> rowid;
  const PredictionsCompanion({
    this.id = const Value.absent(),
    this.editedAt = const Value.absent(),
    this.rev = const Value.absent(),
    this.customPlanId = const Value.absent(),
    this.planName = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.days = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.female = const Value.absent(),
    this.age = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.fatPercent = const Value.absent(),
    this.activity = const Value.absent(),
    this.intakeChange = const Value.absent(),
    this.activityChange = const Value.absent(),
    this.musclePerDay = const Value.absent(),
    this.carbShare = const Value.absent(),
    this.correction = const Value.absent(),
    this.low = const Value.absent(),
    this.middle = const Value.absent(),
    this.high = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PredictionsCompanion.insert({
    required String id,
    required String editedAt,
    this.rev = const Value.absent(),
    this.customPlanId = const Value.absent(),
    required String planName,
    required String startsOn,
    required int days,
    required String madeAt,
    required int engineVersion,
    required int female,
    required int age,
    required double heightCm,
    required double weightKg,
    this.fatPercent = const Value.absent(),
    required double activity,
    required double intakeChange,
    required double activityChange,
    required double musclePerDay,
    required double carbShare,
    required double correction,
    required List<double> low,
    required List<double> middle,
    required List<double> high,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       editedAt = Value(editedAt),
       planName = Value(planName),
       startsOn = Value(startsOn),
       days = Value(days),
       madeAt = Value(madeAt),
       engineVersion = Value(engineVersion),
       female = Value(female),
       age = Value(age),
       heightCm = Value(heightCm),
       weightKg = Value(weightKg),
       activity = Value(activity),
       intakeChange = Value(intakeChange),
       activityChange = Value(activityChange),
       musclePerDay = Value(musclePerDay),
       carbShare = Value(carbShare),
       correction = Value(correction),
       low = Value(low),
       middle = Value(middle),
       high = Value(high);
  static Insertable<SavedPrediction> custom({
    Expression<String>? id,
    Expression<String>? editedAt,
    Expression<int>? rev,
    Expression<String>? customPlanId,
    Expression<String>? planName,
    Expression<String>? startsOn,
    Expression<int>? days,
    Expression<String>? madeAt,
    Expression<int>? engineVersion,
    Expression<int>? female,
    Expression<int>? age,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<double>? fatPercent,
    Expression<double>? activity,
    Expression<double>? intakeChange,
    Expression<double>? activityChange,
    Expression<double>? musclePerDay,
    Expression<double>? carbShare,
    Expression<double>? correction,
    Expression<String>? low,
    Expression<String>? middle,
    Expression<String>? high,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editedAt != null) 'edited_at': editedAt,
      if (rev != null) 'rev': rev,
      if (customPlanId != null) 'custom_plan_id': customPlanId,
      if (planName != null) 'plan_name': planName,
      if (startsOn != null) 'starts_on': startsOn,
      if (days != null) 'days': days,
      if (madeAt != null) 'made_at': madeAt,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (female != null) 'female': female,
      if (age != null) 'age': age,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (fatPercent != null) 'fat_percent': fatPercent,
      if (activity != null) 'activity': activity,
      if (intakeChange != null) 'intake_change': intakeChange,
      if (activityChange != null) 'activity_change': activityChange,
      if (musclePerDay != null) 'muscle_per_day': musclePerDay,
      if (carbShare != null) 'carb_share': carbShare,
      if (correction != null) 'correction': correction,
      if (low != null) 'low': low,
      if (middle != null) 'middle': middle,
      if (high != null) 'high': high,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PredictionsCompanion copyWith({
    Value<String>? id,
    Value<String>? editedAt,
    Value<int>? rev,
    Value<String?>? customPlanId,
    Value<String>? planName,
    Value<String>? startsOn,
    Value<int>? days,
    Value<String>? madeAt,
    Value<int>? engineVersion,
    Value<int>? female,
    Value<int>? age,
    Value<double>? heightCm,
    Value<double>? weightKg,
    Value<double?>? fatPercent,
    Value<double>? activity,
    Value<double>? intakeChange,
    Value<double>? activityChange,
    Value<double>? musclePerDay,
    Value<double>? carbShare,
    Value<double>? correction,
    Value<List<double>>? low,
    Value<List<double>>? middle,
    Value<List<double>>? high,
    Value<int>? rowid,
  }) {
    return PredictionsCompanion(
      id: id ?? this.id,
      editedAt: editedAt ?? this.editedAt,
      rev: rev ?? this.rev,
      customPlanId: customPlanId ?? this.customPlanId,
      planName: planName ?? this.planName,
      startsOn: startsOn ?? this.startsOn,
      days: days ?? this.days,
      madeAt: madeAt ?? this.madeAt,
      engineVersion: engineVersion ?? this.engineVersion,
      female: female ?? this.female,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      fatPercent: fatPercent ?? this.fatPercent,
      activity: activity ?? this.activity,
      intakeChange: intakeChange ?? this.intakeChange,
      activityChange: activityChange ?? this.activityChange,
      musclePerDay: musclePerDay ?? this.musclePerDay,
      carbShare: carbShare ?? this.carbShare,
      correction: correction ?? this.correction,
      low: low ?? this.low,
      middle: middle ?? this.middle,
      high: high ?? this.high,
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
    if (customPlanId.present) {
      map['custom_plan_id'] = Variable<String>(customPlanId.value);
    }
    if (planName.present) {
      map['plan_name'] = Variable<String>(planName.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<String>(madeAt.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<int>(engineVersion.value);
    }
    if (female.present) {
      map['female'] = Variable<int>(female.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (fatPercent.present) {
      map['fat_percent'] = Variable<double>(fatPercent.value);
    }
    if (activity.present) {
      map['activity'] = Variable<double>(activity.value);
    }
    if (intakeChange.present) {
      map['intake_change'] = Variable<double>(intakeChange.value);
    }
    if (activityChange.present) {
      map['activity_change'] = Variable<double>(activityChange.value);
    }
    if (musclePerDay.present) {
      map['muscle_per_day'] = Variable<double>(musclePerDay.value);
    }
    if (carbShare.present) {
      map['carb_share'] = Variable<double>(carbShare.value);
    }
    if (correction.present) {
      map['correction'] = Variable<double>(correction.value);
    }
    if (low.present) {
      map['low'] = Variable<String>(
        $PredictionsTable.$converterlow.toSql(low.value),
      );
    }
    if (middle.present) {
      map['middle'] = Variable<String>(
        $PredictionsTable.$convertermiddle.toSql(middle.value),
      );
    }
    if (high.present) {
      map['high'] = Variable<String>(
        $PredictionsTable.$converterhigh.toSql(high.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PredictionsCompanion(')
          ..write('id: $id, ')
          ..write('editedAt: $editedAt, ')
          ..write('rev: $rev, ')
          ..write('customPlanId: $customPlanId, ')
          ..write('planName: $planName, ')
          ..write('startsOn: $startsOn, ')
          ..write('days: $days, ')
          ..write('madeAt: $madeAt, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('female: $female, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('fatPercent: $fatPercent, ')
          ..write('activity: $activity, ')
          ..write('intakeChange: $intakeChange, ')
          ..write('activityChange: $activityChange, ')
          ..write('musclePerDay: $musclePerDay, ')
          ..write('carbShare: $carbShare, ')
          ..write('correction: $correction, ')
          ..write('low: $low, ')
          ..write('middle: $middle, ')
          ..write('high: $high, ')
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
  late final $PlansTable plans = $PlansTable(this);
  late final $PlanSessionsTable planSessions = $PlanSessionsTable(this);
  late final $PlanSessionItemsTable planSessionItems = $PlanSessionItemsTable(
    this,
  );
  late final $WorkoutLogsTable workoutLogs = $WorkoutLogsTable(this);
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $FoodLogsTable foodLogs = $FoodLogsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $CustomFoodsTable customFoods = $CustomFoodsTable(this);
  late final $WaterLogsTable waterLogs = $WaterLogsTable(this);
  late final $MealPlansTable mealPlans = $MealPlansTable(this);
  late final $PlanMealsTable planMeals = $PlanMealsTable(this);
  late final $CustomPlansTable customPlans = $CustomPlansTable(this);
  late final $CustomPlanWorkoutsTable customPlanWorkouts =
      $CustomPlanWorkoutsTable(this);
  late final $CustomPlanExercisesTable customPlanExercises =
      $CustomPlanExercisesTable(this);
  late final $CustomPlanFoodsTable customPlanFoods = $CustomPlanFoodsTable(
    this,
  );
  late final $PlanChoicesTable planChoices = $PlanChoicesTable(this);
  late final $PredictionsTable predictions = $PredictionsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final Index measurementsByKind = Index(
    'measurements_by_kind',
    'CREATE INDEX measurements_by_kind ON measurements (kind, measured_at)',
  );
  late final Index itemsBySession = Index(
    'items_by_session',
    'CREATE INDEX items_by_session ON plan_session_items (plan_session_id, position)',
  );
  late final Index setsByTime = Index(
    'sets_by_time',
    'CREATE INDEX sets_by_time ON workout_sets (done_at)',
  );
  late final Index setsByWorkout = Index(
    'sets_by_workout',
    'CREATE INDEX sets_by_workout ON workout_sets (workout_log_id)',
  );
  late final Index foodByDay = Index(
    'food_by_day',
    'CREATE INDEX food_by_day ON food_logs (eaten_on)',
  );
  late final Index waterByDay = Index(
    'water_by_day',
    'CREATE INDEX water_by_day ON water_logs (drunk_on)',
  );
  late final Index mealsByDay = Index(
    'meals_by_day',
    'CREATE INDEX meals_by_day ON plan_meals (day, position)',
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
    plans,
    planSessions,
    planSessionItems,
    workoutLogs,
    workoutSets,
    foodLogs,
    favorites,
    customFoods,
    waterLogs,
    mealPlans,
    planMeals,
    customPlans,
    customPlanWorkouts,
    customPlanExercises,
    customPlanFoods,
    planChoices,
    predictions,
    outbox,
    syncState,
    measurementsByKind,
    itemsBySession,
    setsByTime,
    setsByWorkout,
    foodByDay,
    waterByDay,
    mealsByDay,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}
