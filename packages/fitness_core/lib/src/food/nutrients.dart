enum NutrientGroup {
  energy('Energy and macros'),
  vitamins('Vitamins'),
  minerals('Minerals'),
  other('Other');

  const NutrientGroup(this.label);
  final String label;
}

/// Everything the nutrition view shows. The server stores a food's values in
/// this order, so add new ones at the end and import the foods again.
enum Nutrient {
  calories('calories', 'Calories', 'kcal', NutrientGroup.energy),
  protein('protein', 'Protein', 'g', NutrientGroup.energy),
  carbs('carbs', 'Carbs', 'g', NutrientGroup.energy),
  fiber('fiber', 'Fiber', 'g', NutrientGroup.energy),
  sugar('sugar', 'Total sugar', 'g', NutrientGroup.energy),
  addedSugar('added_sugar', 'Added sugar', 'g', NutrientGroup.energy),
  fat('fat', 'Fat', 'g', NutrientGroup.energy),
  saturatedFat('saturated_fat', 'Saturated fat', 'g', NutrientGroup.energy),
  vitaminA('vitamin_a', 'Vitamin A', 'mcg', NutrientGroup.vitamins),
  vitaminC('vitamin_c', 'Vitamin C', 'mg', NutrientGroup.vitamins),
  vitaminD('vitamin_d', 'Vitamin D', 'mcg', NutrientGroup.vitamins),
  vitaminE('vitamin_e', 'Vitamin E', 'mg', NutrientGroup.vitamins),
  vitaminK('vitamin_k', 'Vitamin K', 'mcg', NutrientGroup.vitamins),
  thiamin('thiamin', 'Vitamin B1 (thiamin)', 'mg', NutrientGroup.vitamins),
  riboflavin(
    'riboflavin',
    'Vitamin B2 (riboflavin)',
    'mg',
    NutrientGroup.vitamins,
  ),
  niacin('niacin', 'Vitamin B3 (niacin)', 'mg', NutrientGroup.vitamins),
  b6('b6', 'Vitamin B6', 'mg', NutrientGroup.vitamins),
  b12('b12', 'Vitamin B12', 'mcg', NutrientGroup.vitamins),
  folate('folate', 'Folate', 'mcg', NutrientGroup.vitamins),
  calcium('calcium', 'Calcium', 'mg', NutrientGroup.minerals),
  iron('iron', 'Iron', 'mg', NutrientGroup.minerals),
  magnesium('magnesium', 'Magnesium', 'mg', NutrientGroup.minerals),
  zinc('zinc', 'Zinc', 'mg', NutrientGroup.minerals),
  potassium('potassium', 'Potassium', 'mg', NutrientGroup.minerals),
  sodium('sodium', 'Sodium', 'mg', NutrientGroup.minerals),
  phosphorus('phosphorus', 'Phosphorus', 'mg', NutrientGroup.minerals),
  selenium('selenium', 'Selenium', 'mcg', NutrientGroup.minerals),
  water('water', 'Water in food', 'g', NutrientGroup.other),
  omega3('omega_3', 'Omega-3 (ALA)', 'g', NutrientGroup.other);

  const Nutrient(this.key, this.label, this.unit, this.group);

  /// Its name in stored records and in the API. Never changes.
  final String key;
  final String label;
  final String unit;
  final NutrientGroup group;

  static final byKey = {for (final n in values) n.key: n};
}

/// Nutrient amounts by [Nutrient.key]. A nutrient that is not there is
/// unknown, which is not the same as zero.
typedef Amounts = Map<String, double>;

/// Keeps six digits, so sums made on different devices read the same.
double tidy(double value) => double.parse(value.toStringAsPrecision(6));

/// Known nutrients in the standard order, or null when [json] is not valid.
Amounts? amountsFrom(Object? json) {
  if (json is! Map) return null;
  final result = <String, double>{};
  for (final n in Nutrient.values) {
    final value = json[n.key];
    if (value == null) continue;
    if (value is! num || !value.isFinite || value < 0 || value > 1000000) {
      return null;
    }
    result[n.key] = tidy(value.toDouble());
  }
  return result;
}

Amounts scaled(Amounts amounts, double by) => {
  for (final MapEntry(:key, :value) in amounts.entries) key: tidy(value * by),
};

/// The sum of several foods, and for which of them a nutrient is unknown.
class NutritionTotal {
  NutritionTotal(Iterable<Amounts> foods) {
    for (final food in foods) {
      count++;
      for (final n in Nutrient.values) {
        final value = food[n.key];
        if (value == null) {
          _missing[n] = (_missing[n] ?? 0) + 1;
        } else {
          _sums[n] = (_sums[n] ?? 0) + value;
        }
      }
    }
  }

  final _sums = <Nutrient, double>{};
  final _missing = <Nutrient, int>{};
  int count = 0;

  /// What is known. The real amount is higher when [missing] is not 0.
  double of(Nutrient n) => _sums[n] ?? 0;

  /// How many of the foods have no value for [n].
  int missing(Nutrient n) => _missing[n] ?? 0;

  bool isUnknown(Nutrient n) => count > 0 && missing(n) == count;
}
