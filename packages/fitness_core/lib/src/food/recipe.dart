import '../ids.dart';
import '../schema.dart';
import 'food.dart';
import 'food_limits.dart';
import 'nutrients.dart';

/// Where to find it in a store, in the order of the grocery list.
enum Aisle {
  produce('Fruit and vegetables'),
  protein('Meat, fish and tofu'),
  dairy('Dairy and eggs'),
  grains('Bread, grains and pasta'),
  pantry('Cans, nuts and oils'),
  frozen('Frozen'),
  spices('Herbs, spices and sauces');

  const Aisle(this.label);
  final String label;
}

class Ingredient {
  const Ingredient(
    this.name,
    this.amount,
    this.unit,
    this.grams,
    this.aisle, {
    this.food,
  });

  /// As it reads on a shopping list, such as "Rolled oats".
  final String name;

  /// How many of [unit], for example 0.5 "cup". The unit is empty for things
  /// that are counted, such as 2 eggs.
  final double amount;
  final String unit;

  /// The weight of all of it, which its nutrition is worked out from.
  final double grams;
  final Aisle aisle;

  /// The USDA food it is matched to.
  final int? food;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.slots,
    required this.ingredients,
    required this.steps,
    required this.minutes,
    required this.vegetarian,
    required this.vegan,
    required this.halal,
    required this.allergens,
    this.servings = 1,
    this.source,
    this.perServing = const {},
  });

  /// Stays the same for good, because plans and logs point at it.
  final String id;
  final String name;

  /// The meals it suits.
  final List<MealSlot> slots;

  /// For all [servings] together.
  final List<Ingredient> ingredients;
  final List<String> steps;

  /// From start to table.
  final int minutes;
  final int servings;
  final bool vegetarian;
  final bool vegan;

  /// No pork, alcohol or gelatin. The person still buys halal meat.
  final bool halal;

  /// Every one of [allergens] that is in it. Empty means none, not unknown.
  final List<String> allergens;

  /// Where it was taken from, and its license. Null for our own.
  final String? source;

  /// Worked out from the ingredients.
  final Amounts perServing;

  double get calories => perServing[Nutrient.calories.key] ?? 0;
  double get protein => perServing[Nutrient.protein.key] ?? 0;
  double get gramsPerServing =>
      ingredients.fold(0.0, (sum, i) => sum + i.grams) / servings;

  Food get asFood => Food(
    ref: 'recipe:$id',
    name: name,
    amounts: perServing,
    portions: [Portion('serving', 1, grams: gramsPerServing)],
  );

  Recipe withNutrition(Amounts perServing) => Recipe(
    id: id,
    name: name,
    slots: slots,
    ingredients: ingredients,
    steps: steps,
    minutes: minutes,
    servings: servings,
    vegetarian: vegetarian,
    vegan: vegan,
    halal: halal,
    allergens: allergens,
    source: source,
    perServing: perServing,
  );
}

/// Adds up the ingredients. [foods] holds the amounts in 100 g by USDA id.
///
/// A nutrient counts as unknown for the recipe when it is unknown for an
/// ingredient that is more than a pinch, so a gap is never shown as zero.
Amounts nutritionOf(Recipe recipe, Map<int, Amounts> foods) {
  final total = recipe.ingredients.fold(0.0, (sum, i) => sum + i.grams);
  final sums = <String, double>{};
  final unknown = <String>{};
  for (final i in recipe.ingredients) {
    final per100 = foods[i.food] ?? const {};
    for (final n in Nutrient.values) {
      final value = per100[n.key];
      if (value != null) {
        sums[n.key] = (sums[n.key] ?? 0) + value * i.grams / 100;
      } else if (i.grams > total * 0.02) {
        unknown.add(n.key);
      }
    }
  }
  return {
    for (final n in Nutrient.values)
      if (sums[n.key] != null && !unknown.contains(n.key))
        n.key: tidy(sums[n.key]! / recipe.servings),
  };
}

Map<String, Object?> recipeToJson(Recipe r) => {
  'id': r.id,
  'name': r.name,
  'slots': [for (final s in r.slots) s.wire],
  'ingredients': [
    for (final i in r.ingredients)
      {
        'name': i.name,
        'amount': i.amount,
        'unit': i.unit,
        'grams': i.grams,
        'aisle': i.aisle.name,
        'food': i.food,
      },
  ],
  'steps': r.steps,
  'minutes': r.minutes,
  'servings': r.servings,
  'vegetarian': r.vegetarian,
  'vegan': r.vegan,
  'halal': r.halal,
  'allergens': r.allergens,
  'source': r.source,
  'per_serving': r.perServing,
};

final _idPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// Reads a recipe, and throws [InvalidRecord] naming the first field that is
/// missing or makes no sense.
Recipe recipeFromJson(Object? json) {
  if (json is! Map) throw const InvalidRecord('recipe', 'must be an object');
  Never bad(String field, String message) =>
      throw InvalidRecord(field, message);

  String? text(Object? value, String field, int max) {
    if (value == null) return null;
    if (value is! String || value.length > max) {
      bad(field, 'must be text of up to $max characters');
    }
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  int whole(String field, int min, int max) {
    final value = json[field];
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

  double number(Object? value, String field, double max) {
    if (value is! num || !value.isFinite || value <= 0 || value > max) {
      bad(field, 'must have an amount and grams above 0');
    }
    return value.toDouble();
  }

  final id = text(json['id'], 'id', 60);
  if (id == null || !_idPattern.hasMatch(id)) {
    bad('id', 'must be small letters, numbers and dashes');
  }
  final name = text(json['name'], 'name', 80) ?? bad('name', 'is needed');
  final slots = json['slots'];
  if (slots is! List ||
      slots.isEmpty ||
      slots.toSet().length != slots.length ||
      slots.any((s) => MealSlot.fromWire(s) == null)) {
    bad('slots', 'must have at least one meal');
  }
  final ingredients = json['ingredients'];
  if (ingredients is! List || ingredients.isEmpty || ingredients.length > 40) {
    bad('ingredients', 'must be 1 to 40');
  }
  final steps = json['steps'];
  if (steps is! List ||
      steps.isEmpty ||
      steps.length > 20 ||
      steps.any((s) => s is! String || s.trim().isEmpty || s.length > 500)) {
    bad('steps', 'must be 1 to 20 short steps');
  }
  final contains = json['allergens'];
  if (contains is! List ||
      contains.toSet().length != contains.length ||
      !contains.every(allergens.containsKey)) {
    bad('allergens', 'must be answered');
  }
  final aisles = Aisle.values.asNameMap();
  final vegetarian = flag('vegetarian'), vegan = flag('vegan');
  if (vegan && !vegetarian) bad('vegetarian', 'must be yes for a vegan recipe');
  if (vegan &&
      contains.any(const {'milk', 'egg', 'fish', 'shellfish'}.contains)) {
    bad('vegan', 'does not fit with milk, eggs or fish');
  }
  if (vegetarian && contains.any(const {'fish', 'shellfish'}.contains)) {
    bad('vegetarian', 'does not fit with fish');
  }
  return Recipe(
    id: id,
    name: name,
    slots: [for (final s in slots) MealSlot.fromWire(s)!],
    ingredients: [
      for (final i in ingredients)
        if (i is Map)
          Ingredient(
            text(i['name'], 'ingredients', 80) ??
                bad('ingredients', 'must all have a name'),
            number(i['amount'], 'ingredients', 10000),
            text(i['unit'], 'ingredients', 20) ?? '',
            number(i['grams'], 'ingredients', 20000),
            aisles[i['aisle']] ?? bad('ingredients', 'must all have an aisle'),
            food: i['food'] is int
                ? i['food'] as int
                : bad('ingredients', 'must all be matched to a USDA food'),
          )
        else
          bad('ingredients', 'must be a list'),
    ],
    steps: [for (final s in steps) (s as String).trim()],
    minutes: whole('minutes', 1, 600),
    servings: whole('servings', 1, 24),
    vegetarian: vegetarian,
    vegan: vegan,
    halal: flag('halal'),
    allergens: contains.cast<String>(),
    source: text(json['source'], 'source', 500),
    perServing: amountsFrom(json['per_serving'] ?? const {}) ?? const {},
  );
}

/// The answers that decide who is offered a recipe. A dietitian confirms them
/// before they change what people get.
String recipeSafety(Recipe r) => [
  r.vegetarian,
  r.vegan,
  r.halal,
  (r.allergens.toList()..sort()).join('+'),
  // A different ingredient can bring a different allergen.
  (r.ingredients.map((i) => '${i.food}').toList()..sort()).join('+'),
].join('/');

/// The same id for the same week, so two devices cannot make two plans.
String mealPlanId(String userId, String weekStart) =>
    derivedId(userId, 'meals/$weekStart');
