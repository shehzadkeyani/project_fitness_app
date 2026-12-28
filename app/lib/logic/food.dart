import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';
import '../data/local_store.dart';

/// The meal someone most likely means at this time of day.
MealSlot slotAt(DateTime time) => switch (time.hour) {
  >= 4 && < 11 => MealSlot.breakfast,
  >= 11 && < 15 => MealSlot.lunch,
  >= 17 && < 22 => MealSlot.dinner,
  _ => MealSlot.snack,
};

String nextDay(String day, [int by = 1]) {
  final [y, m, d] = day.split('-').map(int.parse).toList();
  return formatDate(DateTime.utc(y, m, d + by));
}

/// A food with an amount: what a log and a favorite have in common, by the
/// names that records use.
typedef FoodItem = Map<String, Object?>;

FoodItem itemOf(Food food, Portion portion, double count) => {
  'food_ref': food.ref,
  'name': food.name,
  'brand': food.brand,
  'amount': count,
  'unit': portion.label,
  'grams': portion.grams == null ? null : tidy(portion.grams! * count),
  'nutrients': scaled(food.amounts, portion.share * count),
};

FoodItem itemOfLog(FoodLog l) => {
  'food_ref': l.foodRef,
  'name': l.name,
  'brand': l.brand,
  'amount': l.amount,
  'unit': l.unit,
  'grams': l.grams,
  'nutrients': l.nutrients,
};

FoodItem itemOfFavorite(Favorite f) => {
  'food_ref': f.foodRef,
  'name': f.name,
  'brand': f.brand,
  'amount': f.amount,
  'unit': f.unit,
  'grams': f.grams,
  'nutrients': f.nutrients,
};

double caloriesOf(FoodItem item) =>
    (item['nutrients']! as Amounts)[Nutrient.calories.key] ?? 0;

/// "2 cups, sliced", "150 g", "1 serving".
String describeItem(FoodItem item) {
  final amount = item['amount']! as double, unit = item['unit']! as String;
  final count = unit == 'g' || unit == 'ml'
      ? '${amount.round()}'
      : formatNumber2(amount);
  // Labels from the data start with their own number, such as "1 cup".
  return RegExp(r'^\d').hasMatch(unit) && amount == 1
      ? unit
      : RegExp(r'^\d').hasMatch(unit)
      ? '$count × $unit'
      : '$count $unit${unit == 'serving' && amount != 1 ? 's' : ''}';
}

/// Up to two decimals, so a quarter shows as 0.25.
String formatNumber2(double value) =>
    value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

Food foodOfCustom(CustomFood c) => Food(
  ref: 'custom:${c.id}',
  name: c.name,
  brand: c.brand,
  barcode: c.barcode,
  amounts: c.nutrients,
  portions: [
    Portion(c.serving, 1, grams: c.servingGrams),
    if (c.servingGrams case final grams?) Portion('g', 1 / grams, grams: 1),
  ],
);

Future<String> logFood(
  LocalStore store,
  FoodItem item, {
  required String day,
  required MealSlot slot,
  String? planMealId,
}) => store.save(foodLogsTable, {
  ...item,
  'eaten_on': day,
  'slot': slot.wire,
  'plan_meal_id': planMealId,
  'logged_at': formatInstant(store.now()),
});

/// Changes how much was eaten. The nutrients follow.
Future<void> changeAmount(LocalStore store, FoodLog log, double amount) async {
  final by = amount / log.amount;
  await store.save(foodLogsTable, {
    ...await store.fieldsOf(foodLogsTable, log.id),
    'amount': amount,
    'grams': log.grams == null ? null : tidy(log.grams! * by),
    'nutrients': scaled(log.nutrients, by),
  }, id: log.id);
}

Future<void> moveToSlot(LocalStore store, FoodLog log, MealSlot slot) async =>
    store.save(foodLogsTable, {
      ...await store.fieldsOf(foodLogsTable, log.id),
      'slot': slot.wire,
    }, id: log.id);

/// Logs the same foods on another day.
Future<void> repeatLogs(
  LocalStore store,
  Iterable<FoodLog> logs, {
  required String day,
}) => store.db.transaction(() async {
  for (final l in logs) {
    await logFood(
      store,
      itemOfLog(l),
      day: day,
      slot: MealSlot.fromWire(l.slot) ?? MealSlot.snack,
    );
  }
});

/// The last [limit] different foods, newest first.
List<FoodLog> recentFoods(List<FoodLog> oldestFirst, {int limit = 20}) {
  final seen = <String>{};
  return [
    for (final l
        in oldestFirst.reversed.toList()
          ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt)))
      if (seen.length < limit && seen.add(l.foodRef ?? '${l.name}/${l.brand}'))
        l,
  ];
}

/// Saves foods to log together with one tap. One food is a set of its own.
Future<void> saveFavorite(
  LocalStore store,
  String name,
  List<FoodItem> items,
) => store.db.transaction(() async {
  final set = newId();
  for (final (i, item) in items.indexed) {
    await store.save(favoritesTable, {
      ...item,
      'set_id': set,
      'set_name': name,
      'position': i,
    });
  }
});

/// Favorites that belong together, by set.
List<List<Favorite>> favoriteSets(List<Favorite> favorites) {
  final sets = <String, List<Favorite>>{};
  for (final f in favorites) {
    (sets[f.setId] ??= []).add(f);
  }
  return sets.values.toList();
}

Recipe? recipeOf(PlanMeal meal) => recipeLibrary[meal.recipeId];

/// A new recipe can be in a plan a moment before its details arrive.
String mealName(PlanMeal meal) => recipeOf(meal)?.name ?? 'New recipe';

double mealCalories(PlanMeal meal) =>
    (recipeOf(meal)?.calories ?? 0) * meal.servings;

/// The log that ticked [meal] off, if there is one.
FoodLog? logOfMeal(PlanMeal meal, List<FoodLog> logs) =>
    logs.where((l) => l.planMealId == meal.id).firstOrNull;

/// Logs a planned meal as eaten.
Future<void> eatMeal(LocalStore store, PlanMeal meal) async {
  final recipe = recipeOf(meal);
  if (recipe == null) return;
  final food = recipe.asFood;
  await logFood(
    store,
    itemOf(food, food.portions.first, meal.servings),
    day: meal.day,
    slot: MealSlot.fromWire(meal.slot)!,
    planMealId: meal.id,
  );
}

Future<void> swapMeal(
  LocalStore store,
  PlanMeal meal,
  Recipe next,
  double servings,
) async {
  final first = meal.swappedFrom ?? meal.recipeId;
  await store.save(planMealsTable, {
    ...await store.fieldsOf(planMealsTable, meal.id),
    'recipe_id': next.id,
    'servings': servings,
    'swapped_from': next.id == first ? null : first,
  }, id: meal.id);
}

/// What the planned meals of a day add up to.
NutritionTotal plannedTotal(Iterable<PlanMeal> meals) => NutritionTotal([
  for (final m in meals)
    if (recipeOf(m) case final r?) scaled(r.perServing, m.servings),
]);

/// The average of the days that have anything logged.
({NutritionTotal total, int days}) logsTotal(Iterable<FoodLog> logs) => (
  total: NutritionTotal(logs.map((l) => l.nutrients)),
  days: {for (final l in logs) l.eatenOn}.length,
);

/// 1,950
String formatThousands(num value) {
  final digits = '${value.round()}';
  return digits.length <= 3
      ? digits
      : '${digits.substring(0, digits.length - 3)},'
            '${digits.substring(digits.length - 3)}';
}

/// An amount of a nutrient the way labels write it.
String formatNutrient(Nutrient n, double value) => switch (n.unit) {
  'kcal' => formatThousands(value),
  _ when value >= 100 => formatThousands(value),
  _ when value >= 10 => '${value.round()}',
  _ => formatNumber(value),
};
