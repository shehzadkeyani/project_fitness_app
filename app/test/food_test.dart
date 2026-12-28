@Timeout(Duration(minutes: 2))
library;

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/logic/food.dart';
import 'package:fitness_app/sync/sync_api.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart' show FoodImport;
import 'package:fitness_server/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Food from the USDA files to the day's total, with a real server between.
void main() {
  late TestBackend backend;
  late Directory folder;
  late DateTime clock;
  DateTime now() => clock = clock.add(const Duration(milliseconds: 5));

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    clock = DateTime(2027, 1, 4, 7);
    backend = await TestBackend.start(
      migrations: '../server/migrations',
      now: now,
    );
    folder = Directory.systemTemp.createTempSync('food');
    final zip = writeZip(File('${folder.path}/usda.zip'), {
      for (final f in Directory('test/usda_day').listSync().whereType<File>())
        f.uri.pathSegments.last: f.readAsStringSync(),
    });
    final db = await backend.connect();
    expect(await FoodImport(db).run([zip]), 11);
    await db.close();
  });
  tearDownAll(() async {
    await backend.stop();
    folder.deleteSync(recursive: true);
  });
  setUp(() => clock = DateTime(2027, 1, 4, 7)); // a Monday

  Future<void> until(Future<bool> Function() ready) async {
    for (var i = 0; i < 1000; i++) {
      if (await ready()) return;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    fail('Took too long');
  }

  Future<List<FoodLog>> logs(Device d) => d.store.watchFoodLogs('2027').first;
  Future<List<PlanMeal>> meals(Device d) =>
      d.store.watchPlanMeals('2027-01-01').first;

  Future<void> setUpPerson(Device d) async {
    await d.store.save(profilesTable, {
      'name': 'Sam',
      'birth_month': 4,
      'birth_year': 1990,
      'sex': 'male',
      'height_cm': 178.0,
      'units': 'us',
      'styles': ['gym'],
      'plan_days': 3,
      'session_minutes': 45,
      'level': 'beginner',
    }, id: d.store.userId);
    await d.store.save(goalsTable, {
      'type': 'stay_fit',
      'activated_at': formatInstant(d.store.now()),
    });
    await d.weigh(80);
  }

  test('a known day of food matches a hand calculation', () async {
    // The USDA rows in test/usda_day are copied from SR Legacy (April 2018).
    // The totals below were added up from them outside the app, as grams / 100
    // × the amount in 100 g. For calories:
    //   oats 40.5 g × 3.79 = 153.50      broccoli 78 g × 0.35 = 27.30
    //   milk 244 g × 0.50 = 122.00       olive oil 13.5 g × 8.84 = 119.34
    //   banana 118 g × 0.89 = 105.02     apple 182 g × 0.52 = 94.64
    //   chicken 140 g × 1.65 = 231.00    almonds 28.35 g × 5.79 = 164.15
    //   brown rice 202 g × 1.23 = 248.46 eggs 100 g × 1.43 = 143.00
    //   bread 64 g × 2.52 = 161.28       together 1,569.68
    const eaten = [
      ('oats', 'cup', 0.5, 40.5, MealSlot.breakfast),
      ('milk', 'cup', 1.0, 244.0, MealSlot.breakfast),
      ('banana', 'medium', 1.0, 118.0, MealSlot.breakfast),
      ('chicken breast', 'chopped', 1.0, 140.0, MealSlot.lunch),
      ('brown rice', 'cup', 1.0, 202.0, MealSlot.lunch),
      ('broccoli', 'chopped', 1.0, 78.0, MealSlot.lunch),
      ('olive oil', 'tablespoon', 1.0, 13.5, MealSlot.lunch),
      ('apple', 'medium', 1.0, 182.0, MealSlot.snack),
      ('almonds', 'oz', 1.0, 28.35, MealSlot.snack),
      ('egg', '1 large', 2.0, 100.0, MealSlot.dinner),
      ('bread', 'slice', 2.0, 64.0, MealSlot.dinner),
    ];
    const byHand = {
      'calories': 1569.6815,
      'protein': 92.480375,
      'fat': 54.852955,
      'carbs': 182.651725,
      'fiber': 24.71625,
      'saturated_fat': 12.230597,
      'calcium': 624.3765,
      'iron': 9.863235,
      'magnesium': 395.995,
      'potassium': 2374.5505,
      'sodium': 697.5235,
      'vitamin_a': 371.66,
      'vitamin_c': 69.748,
      'vitamin_d': 5.068,
      'b12': 2.6592,
    };

    final phone = Device(backend, newId(), now: now);
    for (final (search, measure, count, grams, slot) in eaten) {
      final food = (await phone.api.searchFoods(search)).foods.first;
      final portion = food.portions.firstWhere(
        (p) => p.label.contains(measure),
      );
      final item = itemOf(food, portion, count);
      expect(item['grams'], grams, reason: food.name);
      await logFood(phone.store, item, day: '2027-01-04', slot: slot);
    }

    void check(NutritionTotal total) {
      byHand.forEach((key, value) {
        final n = Nutrient.byKey[key]!;
        expect(total.of(n), closeTo(value, value * 0.0001), reason: key);
        expect(total.missing(n), 0, reason: key);
      });
      expect(formatNutrient(Nutrient.calories, 1569.6815), '1,570');
    }

    check(logsTotal(await logs(phone)).total);

    // And on another device, after the server.
    await phone.engine.syncNow();
    final laptop = Device(backend, phone.store.userId, now: now);
    await laptop.engine.syncNow();
    check(logsTotal(await logs(laptop)).total);
    await phone.close();
    await laptop.close();
  });

  test('logging, favorites and repeating a day work offline', () async {
    final phone = Device(backend, newId(), now: now);
    final egg = (await phone.api.searchFoods('egg')).foods.first;
    phone.client.online = false;
    await expectLater(phone.api.searchFoods('egg'), throwsA(anything));
    final store = phone.store;
    final large = egg.portions.firstWhere((p) => p.label == '1 large');
    final id = await logFood(
      store,
      itemOf(egg, large, 2),
      day: '2027-01-04',
      slot: MealSlot.breakfast,
    );
    await changeAmount(store, (await logs(phone)).single, 3);
    var log = (await logs(phone)).single;
    expect((log.id, log.amount, log.grams), (id, 3, 150));
    expect(log.nutrients['calories'], closeTo(214.5, 0.001));

    await saveFavorite(store, 'My eggs', [itemOfLog(log), itemOfLog(log)]);
    final set = favoriteSets(await store.watchFavorites().first).single;
    expect(set.map((f) => f.setName).toSet(), {'My eggs'});
    await logFood(
      store,
      itemOfFavorite(set.first),
      day: '2027-01-04',
      slot: MealSlot.lunch,
    );
    await repeatLogs(store, await logs(phone), day: '2027-01-05');
    final all = await logs(phone);
    expect(all, hasLength(4));
    expect(logsTotal(all).days, 2);
    expect(recentFoods(all), hasLength(1));

    phone.client.online = true;
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);
    final tablet = Device(backend, store.userId, now: now);
    await tablet.engine.syncNow();
    expect(await tablet.contents(), await phone.contents());
    log = (await logs(tablet)).first;
    expect(log.nutrients['calories'], closeTo(214.5, 0.001));
    await phone.close();
    await tablet.close();
  });

  test('a barcode nobody knows says so', () async {
    final phone = Device(backend, newId(), now: now);
    // These data have no packaged foods at all, which is something else.
    await expectLater(
      phone.api.foodByBarcode('00036000291452'),
      throwsA(isA<FoodsNotLoaded>()),
    );
    expect((await phone.api.searchFoods('egg')).list, FoodListState.plainOnly);
    final db = await backend.connect();
    await db.execute(
      'insert into food.foods (id, source, name, barcode, amounts) '
      "values (1, 'branded', 'BAR', '00012345678905', '{400}')",
    );
    await expectLater(
      phone.api.foodByBarcode('00036000291452'),
      throwsA(isA<FoodNotFound>()),
    );
    await db.execute('delete from food.foods where id = 1');
    await db.close();
    await phone.close();
  });

  test('a week of meals arrives, is ticked off offline and swapped', () async {
    final phone = Device(backend, newId(), now: now);
    phone.plans;
    await setUpPerson(phone);
    await phone.engine.syncNow();
    expect(await meals(phone), isEmpty, reason: 'food questions come first');
    await phone.store.saveFoodLimits(const FoodLimits(allergies: {'fish'}));
    await phone.store.saveLimits(const HealthLimits());
    await phone.plans.retry();
    await until(() async => (await meals(phone)).length == 28);
    final planned = await meals(phone);
    for (final m in planned) {
      expect(recipeOf(m)!.allergens, isNot(contains('fish')));
    }

    phone.client.online = false;
    final first = planned.firstWhere((m) => m.day == '2027-01-04');
    await eatMeal(phone.store, first);
    final log = (await logs(phone)).single;
    expect(logOfMeal(first, [log]), log);
    expect(log.nutrients['calories'], closeTo(mealCalories(first), 0.01));

    final dinner = planned.firstWhere(
      (m) => m.slot == 'dinner' && m.day == '2027-01-06',
    );
    final was = dinner.recipeId;
    final other = mealAlternatives(
      recipeOf(dinner)!,
      dinner.servings,
      slot: MealSlot.dinner,
      suitable: openRecipes,
    ).first;
    await swapMeal(phone.store, dinner, other.recipe, other.servings);
    phone.client.online = true;
    clock = clock.add(const Duration(minutes: 5));
    await phone.engine.syncNow();
    expect(await phone.waiting(), 0);
    final laptop = Device(backend, phone.store.userId, now: now);
    await laptop.engine.syncNow();
    final swapped = (await meals(laptop)).firstWhere((m) => m.id == dinner.id);
    expect((swapped.recipeId, swapped.swappedFrom), (other.recipe.id, was));

    // Planning again keeps today, where a meal was eaten.
    clock = clock.add(const Duration(minutes: 5));
    await phone.plans.replan(PlanKind.meals);
    await until(
      () async => !await phone.store.watchReplan(PlanKind.meals).first,
    );
    await until(() async {
      final ids = {for (final m in await meals(phone)) m.id};
      return ids.length == 28 && !ids.contains(dinner.id);
    });
    expect((await meals(phone)).map((m) => m.id), contains(first.id));
    await phone.close();
    await laptop.close();
  });

  test('updating from version 3 brings food from other devices', () async {
    final user = newId();
    final file = File('${folder.path}/old.db');
    final phone = Device(backend, user, now: now);
    final egg = (await phone.api.searchFoods('egg')).foods.first;
    var laptop = Device(backend, user, file: file, now: now);
    await laptop.weigh(80);
    await logFood(
      phone.store,
      itemOf(egg, egg.portions.first, 1),
      day: '2027-01-04',
      slot: MealSlot.dinner,
    );
    await phone.engine.syncNow();
    await laptop.engine.syncNow();
    await backToVersion(laptop.db, 3);
    await laptop.close();
    laptop = Device(backend, user, file: file, now: now);
    await laptop.engine.syncNow();
    expect((await logs(laptop)).single.name, egg.name);
    expect(await laptop.waiting(), 0);
    await phone.close();
    await laptop.close();
  });
}
