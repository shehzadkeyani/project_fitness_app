import '../units.dart';
import 'recipe.dart';

class GroceryItem {
  GroceryItem(this.name, this.unit, this.aisle);
  final String name;
  final String unit;
  final Aisle aisle;
  double amount = 0;
  double grams = 0;
}

/// One shopping list for several meals, in store order.
Map<Aisle, List<GroceryItem>> groceriesFor(
  Iterable<({Recipe recipe, double servings})> meals,
) {
  final items = <String, GroceryItem>{};
  for (final m in meals) {
    for (final i in m.recipe.ingredients) {
      final share = m.servings / m.recipe.servings;
      // One line for each way of measuring, because cups and tablespoons of
      // the same thing do not add up on paper.
      final item = items.putIfAbsent(
        '${i.name.toLowerCase()}|${i.unit}',
        () => GroceryItem(i.name, i.unit, i.aisle),
      );
      item.amount += i.amount * share;
      item.grams += i.grams * share;
    }
  }
  final byAisle = <Aisle, List<GroceryItem>>{};
  for (final aisle in Aisle.values) {
    final here = [
      for (final i in items.values)
        if (i.aisle == aisle) i,
    ]..sort((a, b) => a.name.compareTo(b.name));
    if (here.isNotEmpty) byAisle[aisle] = here;
  }
  return byAisle;
}

const _fractions = [
  (0.25, '1/4'),
  (1 / 3, '1/3'),
  (0.5, '1/2'),
  (2 / 3, '2/3'),
  (0.75, '3/4'),
];

/// The way cooks write amounts: 1 1/2, 1/3, 2.
String formatAmount(double value) {
  if (value >= 10) return '${value.round()}';
  final whole = value.floor();
  final rest = value - whole;
  if (rest < 0.1 && whole > 0) return '$whole';
  if (rest > 0.9) return '${whole + 1}';
  if (value < 0.2) return '1/8';
  final (_, text) = _fractions.reduce(
    (a, b) => (b.$1 - rest).abs() < (a.$1 - rest).abs() ? b : a,
  );
  return whole == 0 ? text : '$whole $text';
}

/// 12 oz, 1.5 lb, 340 g, 1.2 kg.
String formatFoodWeight(double grams, UnitSystem units) {
  if (units == UnitSystem.metric) {
    return grams < 1000
        ? '${grams.round()} g'
        : '${formatNumber(grams / 1000)} kg';
  }
  final oz = grams / (kgPerLb * 1000 / 16);
  return oz < 16 ? '${formatNumber(oz)} oz' : '${formatNumber(oz / 16)} lb';
}

const _plural = {'cup', 'clove', 'slice', 'stalk', 'can'};

/// Such as "1/2 cup (45 g)", "2 (3.5 oz)" or "6 oz".
String describeAmount(
  double amount,
  String unit,
  double grams,
  UnitSystem units,
) {
  // Weights are shown in the person's own units.
  if (unit == 'g' || unit == 'oz') return formatFoodWeight(grams, units);
  final shown = formatAmount(amount);
  // "2 cups" and "1 1/2 cups", but "1/2 cup". Tablespoons stay "tbsp".
  final many = amount > 1 && shown != '1' && _plural.contains(unit);
  final count = [
    shown,
    if (unit.isNotEmpty) many ? '${unit}s' : unit,
  ].join(' ');
  // A pinch or a teaspoon needs no scale.
  return grams < 15 ? count : '$count (${formatFoodWeight(grams, units)})';
}
