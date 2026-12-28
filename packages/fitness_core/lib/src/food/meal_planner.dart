import 'dart:math';

import 'daily_targets.dart';
import 'energy.dart';
import 'food.dart';
import 'food_limits.dart';
import 'nutrients.dart';
import 'recipe.dart';

/// Raise when the rules below change enough that a week should be rebuilt.
const mealRulesVersion = 1;

const defaultMealsPerDay = 4;

/// The meals of a day for someone who eats [perDay] times.
List<MealSlot> slotsFor(int perDay) => switch (perDay) {
  <= 1 => const [MealSlot.dinner],
  2 => const [MealSlot.breakfast, MealSlot.dinner],
  _ => [
    MealSlot.breakfast,
    MealSlot.lunch,
    MealSlot.dinner,
    for (var i = 3; i < min(perDay, 6); i++) MealSlot.snack,
  ],
};

class PlannedMeal {
  const PlannedMeal({
    required this.day,
    required this.slot,
    required this.position,
    required this.recipe,
    required this.servings,
  });
  final DateTime day;
  final MealSlot slot;

  /// Tells two snacks of a day apart.
  final int position;
  final Recipe recipe;

  /// In quarters.
  final double servings;
}

const _least = 0.5, _most = 3.0, _step = 0.25;

double _quarter(double servings) =>
    (servings / _step).round().clamp(_least ~/ _step, _most ~/ _step) * _step;

/// How much of [recipe] comes closest to [calories].
double servingsFor(Recipe recipe, double calories) =>
    recipe.calories <= 0 ? 1 : _quarter(calories / recipe.calories);

/// Recipes that could be planned for this person.
List<Recipe> suitableRecipes(
  Iterable<Recipe> recipes, {
  required String? dietType,
  required FoodLimits limits,
}) => [
  for (final r in recipes)
    // Without calories a recipe cannot be fitted into a day.
    if (r.calories > 0 && fitsDiet(r, dietType) && limits.allows(r)) r,
];

/// Chooses meals for [days]. Each day lands close to its calories and as near
/// to the protein target as the recipes allow. Among equals it prefers
/// variety and more vitamins and minerals. The same input gives the same week.
///
/// Returns an empty list when some meal of the day has no suitable recipe.
List<PlannedMeal> planMeals({
  required List<DateTime> days,
  required List<Recipe> recipes,
  required DietTargets targets,
  required Map<Nutrient, DailyTarget> nutrients,
  required Set<DateTime> trainingDays,
  int mealsPerDay = defaultMealsPerDay,

  /// Changes the choice from week to week.
  int seed = 0,

  /// Recipes the person swapped away before.
  Set<String> disliked = const {},
}) {
  final slots = slotsFor(mealsPerDay);
  final options = {
    for (final slot in slots.toSet())
      slot: [
        for (final r in recipes)
          if (r.slots.contains(slot)) r,
      ],
  };
  if (options.values.any((o) => o.isEmpty)) return const [];
  final checked = [
    for (final MapEntry(key: n, value: t) in nutrients.entries)
      if (t.goal != null && n.group != NutrientGroup.energy) n,
    Nutrient.fiber,
  ];

  final random = Random(seed);
  final used = <String, int>{};
  final result = <PlannedMeal>[];
  for (final day in days) {
    final calories = targets
        .on(training: trainingDays.contains(day))
        .toDouble();
    ({double cost, List<Recipe> recipes, List<double> servings})? best;
    for (var attempt = 0; attempt < 600; attempt++) {
      final picked = [
        for (final slot in slots)
          options[slot]![random.nextInt(options[slot]!.length)],
      ];
      final servings = _portions(picked, calories);
      final total = _sum(picked, servings);
      double of(Nutrient n) => total[n.key] ?? 0;

      var cost = 0.0;
      // Within 5% of the calories is close enough. Past that it adds up fast.
      final off = (of(Nutrient.calories) - calories).abs() / calories;
      cost += off * 2 + max(0, off - 0.05) * 60;
      final short = max(
        0.0,
        1 - of(Nutrient.protein) / max(targets.proteinG, 1),
      );
      cost += short * 12;
      final salt = nutrients[Nutrient.sodium]?.stayUnder;
      if (salt != null) cost += max(0, of(Nutrient.sodium) / salt - 1) * 2;
      final fat = nutrients[Nutrient.saturatedFat]?.stayUnder;
      if (fat != null) cost += max(0, of(Nutrient.saturatedFat) / fat - 1);
      for (final n in checked) {
        final goal = nutrients[n]!.goal!;
        cost += max(0, 1 - of(n) / goal) * 1.5 / checked.length;
      }
      for (final (i, r) in picked.indexed) {
        // Cooking the same breakfast three times a week is normal. The same
        // dinner is not.
        final often = used[r.id] ?? 0;
        cost += switch (slots[i]) {
          MealSlot.breakfast || MealSlot.snack => max(0, often - 1) * 0.4,
          _ => often * 0.8,
        };
        if (disliked.contains(r.id)) cost += 1.5;
        if (picked.indexOf(r) != i) cost += 5;
        // A plate far from one serving is harder to cook and to finish.
        cost += (servings[i] - 1).abs() * 0.1;
      }
      if (best == null || cost < best.cost) {
        best = (cost: cost, recipes: picked, servings: servings);
      }
    }
    for (final (i, r) in best!.recipes.indexed) {
      used[r.id] = (used[r.id] ?? 0) + 1;
      result.add(
        PlannedMeal(
          day: day,
          slot: slots[i],
          position: i,
          recipe: r,
          servings: best.servings[i],
        ),
      );
    }
  }
  return result;
}

/// Scales the meals together, then moves single meals by a quarter while that
/// brings the day closer to [calories].
List<double> _portions(List<Recipe> meals, double calories) {
  final base = meals.fold(0.0, (sum, r) => sum + r.calories);
  final servings = [for (final _ in meals) _quarter(calories / base)];
  double off() {
    var sum = -calories;
    for (final (i, r) in meals.indexed) {
      sum += r.calories * servings[i];
    }
    return sum;
  }

  for (var i = 0; i < 12; i++) {
    final now = off();
    int? move;
    var closest = now.abs();
    final by = now > 0 ? -_step : _step;
    for (final (m, r) in meals.indexed) {
      final next = servings[m] + by;
      if (next < _least || next > _most) continue;
      final after = (now + r.calories * by).abs();
      if (after < closest - 1e-9) {
        closest = after;
        move = m;
      }
    }
    if (move == null) break;
    servings[move] += by;
  }
  return servings;
}

Map<String, double> _sum(List<Recipe> meals, List<double> servings) {
  final sum = <String, double>{};
  for (final (i, r) in meals.indexed) {
    for (final MapEntry(:key, :value) in r.perServing.entries) {
      sum[key] = (sum[key] ?? 0) + value * servings[i];
    }
  }
  return sum;
}

/// Other recipes for the same meal, with the size that keeps the day's
/// calories, the closest in protein first.
List<({Recipe recipe, double servings})> mealAlternatives(
  Recipe current,
  double servings, {
  required MealSlot slot,
  required Iterable<Recipe> suitable,
}) {
  final calories = current.calories * servings;
  final protein = current.protein * servings;
  final options = [
    for (final r in suitable)
      if (r.id != current.id && r.slots.contains(slot))
        (recipe: r, servings: servingsFor(r, calories)),
  ];
  double apart(({Recipe recipe, double servings}) o) =>
      (o.recipe.calories * o.servings - calories).abs() / 100 +
      (o.recipe.protein * o.servings - protein).abs() / 10;
  options.sort((a, b) {
    final by = apart(a).compareTo(apart(b));
    return by != 0 ? by : a.recipe.id.compareTo(b.recipe.id);
  });
  return options;
}

/// Everything a person said that decides the shape of their meals, in one
/// line, to notice when it changed. Allergies are not in it, because it is
/// stored on the server.
String mealSettingsOf(Map<String, Object?>? profile, String? goal) => [
  mealRulesVersion,
  goal ?? '-',
  profile?['sex'] ?? '-',
  profile?['height_cm'] ?? '-',
  profile?['daily_activity'] ?? '-',
  profile?['diet_type'] ?? '-',
  profile?['meals_per_day'] ?? '-',
].join('/');
