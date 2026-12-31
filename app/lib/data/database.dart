import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fitness_core/fitness_core.dart' show Amounts;

part 'database.g.dart';

/// Columns every synced table has. Times are UTC text in the form that
/// `formatInstant` writes, and column names match the API's field names.
mixin SyncColumns on Table {
  TextColumn get id => text()();
  TextColumn get editedAt => text()();

  /// The server version this row came from, or 0 if it was never synced.
  IntColumn get rev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();
  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();
  @override
  String toSql(List<String> value) => jsonEncode(value);
}

class AmountsConverter extends TypeConverter<Amounts, String> {
  const AmountsConverter();
  @override
  Amounts fromSql(String fromDb) => {
    for (final MapEntry(:key, :value)
        in (jsonDecode(fromDb) as Map<String, dynamic>).entries)
      key: (value as num).toDouble(),
  };
  @override
  String toSql(Amounts value) => jsonEncode(value);
}

class NumbersConverter extends TypeConverter<List<double>, String> {
  const NumbersConverter();
  @override
  List<double> fromSql(String fromDb) => [
    for (final n in jsonDecode(fromDb) as List) (n as num).toDouble(),
  ];
  @override
  String toSql(List<double> value) => jsonEncode(value);
}

class Profiles extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get birthYear => integer()();
  IntColumn get birthMonth => integer()();
  TextColumn get sex => text()();
  RealColumn get heightCm => real()();
  TextColumn get units => text()();
  TextColumn get dailyActivity => text().nullable()();
  IntColumn get currentWorkoutDays => integer().nullable()();
  TextColumn get styles => text().map(const StringListConverter()).nullable()();
  IntColumn get planDays => integer().nullable()();
  IntColumn get sessionMinutes => integer().nullable()();
  TextColumn get level => text().nullable()();
  TextColumn get equipment =>
      text().map(const StringListConverter()).nullable()();
  TextColumn get dietType => text().nullable()();
  IntColumn get mealsPerDay => integer().nullable()();
  TextColumn get gymProgram => text().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get timeZone => text().nullable()();
}

class Goals extends Table with SyncColumns {
  TextColumn get type => text()();
  TextColumn get targetKind => text().nullable()();
  RealColumn get targetValue => real().nullable()();
  RealColumn get startValue => real().nullable()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get activatedAt => text()();
}

@TableIndex(name: 'measurements_by_kind', columns: {#kind, #measuredAt})
class Measurements extends Table with SyncColumns {
  TextColumn get kind => text()();
  TextColumn get label => text().nullable()();
  RealColumn get value => real()();
  TextColumn get measuredOn => text()();
  TextColumn get measuredAt => text()();
}

class Targets extends Table with SyncColumns {
  TextColumn get kind => text()();
  TextColumn get label => text().nullable()();
  RealColumn get startValue => real()();
  RealColumn get targetValue => real()();
  TextColumn get targetDate => text().nullable()();
  TextColumn get setAt => text()();
}

class Consents extends Table with SyncColumns {
  TextColumn get purpose => text()();
  TextColumn get wordingVersion => text()();
  TextColumn get agreedAt => text()();
  TextColumn get withdrawnAt => text().nullable()();
}

class Entitlements extends Table with SyncColumns {
  TextColumn get trialEndsAt => text()();
  TextColumn get status => text()();
  TextColumn get renewsAt => text().nullable()();
  TextColumn get source => text().nullable()();
  IntColumn get willRenew => integer().nullable()();
  TextColumn get period => text().nullable()();
}

class Plans extends Table with SyncColumns {
  TextColumn get source => text()();
  TextColumn get weekStart => text()();
  TextColumn get settings => text()();
  IntColumn get rulesVersion => integer()();
}

class PlanSessions extends Table with SyncColumns {
  TextColumn get planId => text()();
  TextColumn get day => text()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  IntColumn get minutes => integer()();
}

@DataClassName('PlanItem')
@TableIndex(name: 'items_by_session', columns: {#planSessionId, #position})
class PlanSessionItems extends Table with SyncColumns {
  TextColumn get planSessionId => text()();
  TextColumn get block => text()();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text()();
  IntColumn get sets => integer()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  IntColumn get restSeconds => integer()();
  TextColumn get swappedFrom => text().nullable()();
}

class WorkoutLogs extends Table with SyncColumns {
  TextColumn get planSessionId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get performedOn => text()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text().nullable()();
  TextColumn get rating => text().nullable()();
}

@TableIndex(name: 'sets_by_time', columns: {#doneAt})
@TableIndex(name: 'sets_by_workout', columns: {#workoutLogId})
class WorkoutSets extends Table with SyncColumns {
  TextColumn get workoutLogId => text()();
  TextColumn get planItemId => text().nullable()();
  TextColumn get exerciseId => text()();
  IntColumn get setNo => integer()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  TextColumn get doneAt => text()();
}

/// A food with an amount, which holds its own copy of the nutrients.
mixin FoodColumns on SyncColumns {
  TextColumn get foodRef => text().nullable()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get unit => text()();
  RealColumn get grams => real().nullable()();
  TextColumn get nutrients => text().map(const AmountsConverter())();
}

@TableIndex(name: 'food_by_day', columns: {#eatenOn})
class FoodLogs extends Table with SyncColumns, FoodColumns {
  TextColumn get eatenOn => text()();
  TextColumn get slot => text()();
  TextColumn get planMealId => text().nullable()();
  TextColumn get loggedAt => text()();
}

class Favorites extends Table with SyncColumns, FoodColumns {
  TextColumn get setId => text()();
  TextColumn get setName => text()();
  IntColumn get position => integer()();
}

class CustomFoods extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get serving => text()();
  RealColumn get servingGrams => real().nullable()();
  TextColumn get nutrients => text().map(const AmountsConverter())();
}

@TableIndex(name: 'water_by_day', columns: {#drunkOn})
class WaterLogs extends Table with SyncColumns {
  TextColumn get drunkOn => text()();
  RealColumn get ml => real()();
  TextColumn get loggedAt => text()();
}

class MealPlans extends Table with SyncColumns {
  TextColumn get weekStart => text()();
  TextColumn get settings => text()();
  IntColumn get rulesVersion => integer()();
  IntColumn get maintenance => integer()();
  IntColumn get restCalories => integer()();
  IntColumn get trainingCalories => integer()();
  IntColumn get averageCalories => integer()();
  IntColumn get proteinG => integer()();
  IntColumn get raised => integer()();
}

@TableIndex(name: 'meals_by_day', columns: {#day, #position})
class PlanMeals extends Table with SyncColumns {
  TextColumn get mealPlanId => text()();
  TextColumn get day => text()();
  TextColumn get slot => text()();
  IntColumn get position => integer()();
  TextColumn get recipeId => text()();
  RealColumn get servings => real()();
  TextColumn get swappedFrom => text().nullable()();
}

class CustomPlans extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get createdAt => text()();
}

@DataClassName('CustomWorkout')
class CustomPlanWorkouts extends Table with SyncColumns {
  TextColumn get customPlanId => text()();
  IntColumn get position => integer()();
  TextColumn get title => text()();
  TextColumn get kind => text()();
  TextColumn get days => text().map(const StringListConverter())();
  IntColumn get minutes => integer()();
  TextColumn get effort => text().nullable()();
  IntColumn get warmUp => integer()();
}

@DataClassName('CustomExercise')
class CustomPlanExercises extends Table with SyncColumns {
  TextColumn get customWorkoutId => text()();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text()();
  IntColumn get sets => integer()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
  IntColumn get restSeconds => integer()();
}

class CustomPlanFoods extends Table with SyncColumns, FoodColumns {
  TextColumn get customPlanId => text()();
  TextColumn get days => text().map(const StringListConverter())();
  TextColumn get slot => text()();
  IntColumn get position => integer()();
}

class PlanChoices extends Table with SyncColumns {
  TextColumn get customPlanId => text().nullable()();
  TextColumn get startedOn => text()();
  TextColumn get chosenAt => text()();
}

@DataClassName('SavedPrediction')
class Predictions extends Table with SyncColumns {
  TextColumn get customPlanId => text().nullable()();
  TextColumn get planName => text()();
  TextColumn get startsOn => text()();
  IntColumn get days => integer()();
  TextColumn get madeAt => text()();
  IntColumn get engineVersion => integer()();
  IntColumn get female => integer()();
  IntColumn get age => integer()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  RealColumn get fatPercent => real().nullable()();
  RealColumn get activity => real()();
  RealColumn get intakeChange => real()();
  RealColumn get activityChange => real()();
  RealColumn get musclePerDay => real()();
  RealColumn get carbShare => real()();
  RealColumn get correction => real()();
  TextColumn get low => text().map(const NumbersConverter())();
  TextColumn get middle => text().map(const NumbersConverter())();
  TextColumn get high => text().map(const NumbersConverter())();
}

/// Edits the server has not confirmed yet: at most one per record, because a
/// newer edit replaces an unsent older one. The fields stay in the record.
@DataClassName('OutboxEntry')
class Outbox extends Table {
  TextColumn get recordTable => text()();
  TextColumn get recordId => text()();

  /// New for every edit, so an answer about an older edit cannot clear a
  /// newer one.
  TextColumn get changeId => text()();
  BoolColumn get deleted => boolean()();
  TextColumn get editedAt => text()();

  /// Why the server refused this edit. It is not sent again until it changes.
  TextColumn get error => text().nullable()();

  @override
  Set<Column> get primaryKey => {recordTable, recordId};
}

/// Small facts about sync, such as how far this device has read.
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Profiles,
    Goals,
    Measurements,
    Targets,
    Consents,
    Entitlements,
    Plans,
    PlanSessions,
    PlanSessionItems,
    WorkoutLogs,
    WorkoutSets,
    FoodLogs,
    Favorites,
    CustomFoods,
    WaterLogs,
    MealPlans,
    PlanMeals,
    CustomPlans,
    CustomPlanWorkouts,
    CustomPlanExercises,
    CustomPlanFoods,
    PlanChoices,
    Predictions,
    Outbox,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Raise this with every change to the tables, and only ever add columns or
  /// tables in the upgrade, so unsent edits survive an app update.
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(targets);
      }
      if (from < 3) {
        for (final table in <TableInfo>[
          plans,
          planSessions,
          planSessionItems,
          workoutLogs,
          workoutSets,
        ]) {
          await m.createTable(table);
        }
        await m.createIndex(itemsBySession);
        await m.createIndex(setsByTime);
        await m.createIndex(setsByWorkout);
      }
      if (from < 4) {
        for (final table in <TableInfo>[
          foodLogs,
          favorites,
          customFoods,
          waterLogs,
          mealPlans,
          planMeals,
        ]) {
          await m.createTable(table);
        }
        await m.createIndex(foodByDay);
        await m.createIndex(waterByDay);
        await m.createIndex(mealsByDay);
      }
      if (from < 5) {
        for (final table in <TableInfo>[
          customPlans,
          customPlanWorkouts,
          customPlanExercises,
          customPlanFoods,
          planChoices,
          predictions,
        ]) {
          await m.createTable(table);
        }
      }
      if (from < 6) {
        await m.addColumn(entitlements, entitlements.willRenew);
        await m.addColumn(entitlements, entitlements.period);
      }
      if (from < 7) {
        await m.addColumn(profiles, profiles.gymProgram);
      }
      if (from < 8) {
        await m.addColumn(profiles, profiles.country);
        await m.addColumn(profiles, profiles.timeZone);
      }
      // The earlier version skipped the new kinds of record when newer devices
      // sent them, so read everything from the server again.
      await customStatement("DELETE FROM sync_state WHERE key = 'since'");
    },
  );
}
