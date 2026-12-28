import 'food_limits.dart';
import 'nutrients.dart';

class _Tip {
  const _Tip(this.food, {this.vegan = true, this.contains = const []})
    : vegetarian = true;
  const _Tip.dairy(this.food)
    : vegetarian = true,
      vegan = false,
      contains = const ['milk'];
  const _Tip.fish(this.food)
    : vegetarian = false,
      vegan = false,
      contains = const ['fish'];
  const _Tip.meat(this.food)
    : vegetarian = false,
      vegan = false,
      contains = const [];

  final String food;
  final bool vegetarian;
  final bool vegan;
  final List<String> contains;
}

const _eggs = _Tip('eggs', vegan: false, contains: ['egg']);
const _tofu = _Tip('tofu', contains: ['soy']);
const _almonds = _Tip('almonds', contains: ['tree_nuts']);
const _soyMilk = _Tip('fortified soy milk', contains: ['soy']);
const _cereal = _Tip('fortified breakfast cereal', contains: ['wheat']);
const _greens = _Tip('spinach or kale');
const _beans = _Tip('beans or lentils');

/// Everyday foods that are rich in each nutrient, best first. No pork or
/// alcohol, so they also fit a halal diet. No supplements.
const _tips = <Nutrient, List<_Tip>>{
  Nutrient.fiber: [
    _beans,
    _Tip('berries'),
    _Tip('oats'),
    _Tip('pears or apples with the skin'),
  ],
  Nutrient.vitaminA: [
    _Tip('sweet potato'),
    _Tip('carrots'),
    _greens,
    _Tip('butternut squash'),
  ],
  Nutrient.vitaminC: [
    _Tip('bell peppers'),
    _Tip('oranges or kiwi'),
    _Tip('strawberries'),
    _Tip('broccoli'),
  ],
  Nutrient.vitaminD: [
    _Tip.fish('salmon'),
    _Tip.dairy('fortified milk'),
    _eggs,
    _soyMilk,
    _Tip('mushrooms exposed to UV light'),
  ],
  Nutrient.vitaminE: [
    _Tip('sunflower seeds'),
    _almonds,
    _Tip('avocado'),
    _greens,
  ],
  Nutrient.vitaminK: [_greens, _Tip('broccoli'), _Tip('Brussels sprouts')],
  Nutrient.thiamin: [
    _beans,
    _Tip('brown rice'),
    _Tip('green peas'),
    _Tip('sunflower seeds'),
  ],
  Nutrient.riboflavin: [
    _Tip.dairy('milk or yogurt'),
    _eggs,
    _almonds,
    _Tip('mushrooms'),
  ],
  Nutrient.niacin: [
    _Tip.meat('chicken or turkey'),
    _Tip.fish('tuna'),
    _Tip('brown rice'),
    _Tip('peanuts', contains: ['peanuts']),
    _Tip('mushrooms'),
  ],
  Nutrient.b6: [
    _Tip.meat('chicken or turkey'),
    _Tip('potatoes'),
    _Tip.fish('salmon'),
    _Tip('bananas'),
    _Tip('chickpeas'),
  ],
  Nutrient.b12: [
    _Tip.fish('salmon or tuna'),
    _Tip.meat('lean beef'),
    _Tip.dairy('milk or yogurt'),
    _eggs,
    _soyMilk,
    _Tip('fortified nutritional yeast'),
  ],
  Nutrient.folate: [_beans, _greens, _Tip('asparagus'), _Tip('avocado')],
  Nutrient.calcium: [
    _Tip.dairy('yogurt or milk'),
    _Tip('tofu made with calcium', contains: ['soy']),
    _soyMilk,
    _Tip('kale'),
  ],
  Nutrient.iron: [
    _Tip.meat('lean beef'),
    _beans,
    _tofu,
    _cereal,
    _Tip('spinach'),
  ],
  Nutrient.magnesium: [
    _Tip('pumpkin seeds'),
    _almonds,
    _Tip('spinach'),
    _Tip('black beans'),
  ],
  Nutrient.zinc: [
    _Tip.meat('lean beef'),
    _Tip('pumpkin seeds'),
    _beans,
    _Tip.dairy('yogurt'),
  ],
  Nutrient.potassium: [
    _Tip('potatoes'),
    _beans,
    _Tip('bananas'),
    _Tip('spinach'),
  ],
  Nutrient.phosphorus: [
    _Tip.dairy('yogurt or milk'),
    _beans,
    _Tip.fish('salmon'),
    _Tip('pumpkin seeds'),
  ],
  Nutrient.selenium: [
    _Tip.fish('tuna'),
    _eggs,
    _Tip.meat('chicken or turkey'),
    _Tip('whole-wheat bread', contains: ['wheat']),
    _Tip('brown rice'),
  ],
  Nutrient.omega3: [
    _Tip('ground flaxseed'),
    _Tip('chia seeds'),
    _Tip('walnuts', contains: ['tree_nuts']),
    _Tip('canola oil'),
  ],
};

/// Up to three foods this person eats that fill a gap in [n]. Empty when the
/// nutrient has no tips.
List<String> foodsRichIn(
  Nutrient n, {
  required String? dietType,
  FoodLimits limits = const FoodLimits(),
}) => [
  for (final t in _tips[n] ?? const <_Tip>[])
    if ((dietType != 'vegetarian' || t.vegetarian) &&
        (dietType != 'vegan' || t.vegan) &&
        !t.contains.any(limits.allergies.contains) &&
        !limits.avoid.any(
          (a) => t.food.contains(
            a.endsWith('s') && a.length > 3 ? a.substring(0, a.length - 1) : a,
          ),
        ))
      t.food,
].take(3).toList();
