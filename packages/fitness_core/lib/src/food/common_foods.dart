import 'common_food_data.g.dart';
import 'food.dart';

enum CommonFoodGroup {
  eggsAndDairy('Eggs and dairy'),
  meatAndFish('Meat and fish'),
  fruit('Fruit'),
  nuts('Nuts and dried fruit'),
  oils('Oils and fats'),
  vegetables('Vegetables'),
  grains('Grains and beans');

  const CommonFoodGroup(this.label);
  final String label;
}

/// One way to eat a food. Cooking changes what 100 g of it hold, so each has
/// its own entry in the USDA data.
class CommonFoodWay {
  const CommonFoodWay(this.label, this.usda, [this.portions]);

  /// Such as "Boiled". Empty when the food has only one way.
  final String label;
  final int usda;

  /// Grams by label, where they differ from those of the food.
  final Map<String, double>? portions;
}

/// An everyday food that the app knows by itself, so that it can be logged
/// without a connection and before the server has the full food list.
class CommonFood {
  const CommonFood(
    this.name,
    this.group,
    this.ways,
    this.portions, {
    this.also = '',
  });

  final String name;
  final CommonFoodGroup group;

  /// Never empty. The first is the one offered.
  final List<CommonFoodWay> ways;

  /// Grams by label, the usual one first.
  final Map<String, double> portions;

  /// Other words that people look for it by.
  final String also;

  Food as(CommonFoodWay way) => Food(
    ref: 'usda:${way.usda}',
    name: way.label.isEmpty ? name : '$name, ${way.label.toLowerCase()}',
    amounts: commonFoodAmounts[way.usda]!,
    portions: [
      for (final MapEntry(key: label, value: grams)
          in (way.portions ?? portions).entries)
        Portion(label, grams / 100, grams: grams),
      const Portion('g', 0.01, grams: 1),
    ],
  );
}

/// Words for the same way of cooking.
const _sameCooking = {
  'boiled': 'steamed stewed poached simmered cooked',
  'steamed': 'boiled poached cooked',
  'baked': 'roasted broiled oven cooked',
  'roasted': 'baked oven cooked',
  'grilled': 'broiled barbecued bbq cooked',
  'fried': 'pan sauteed cooked',
  'stir-fried': 'fried pan sauteed cooked',
};

/// The common foods that match every word of [text], each the way the words
/// ask for: "boiled eggs" finds eggs, boiled.
List<({CommonFood food, CommonFoodWay way})> searchCommonFoods(String text) {
  final words = [
    for (final m in RegExp(
      r'[\p{L}\p{N}%]+',
      unicode: true,
    ).allMatches(text.toLowerCase()))
      _singular(m[0]!),
  ];
  if (words.isEmpty) return const [];
  bool found(String word, String within) => within
      .toLowerCase()
      .split(RegExp(r'[^\p{L}\p{N}%]+', unicode: true))
      .any((w) => w.startsWith(word));
  final matches = [
    for (final food in commonFoods)
      for (final way
          in food.ways
              .where(
                (way) => words.every(
                  (w) => found(
                    w,
                    '${food.name} ${food.also} ${way.label} '
                    '${_sameCooking[way.label.toLowerCase()] ?? ''}',
                  ),
                ),
              )
              // "Fried" is a better answer to "fried" than "stir-fried".
              .toList()
            ..sort((a, b) => _named(words, b) - _named(words, a)))
        (food: food, way: way),
  ];
  // The words about cooking say which way, not which food.
  final things = [
    for (final w in words)
      if (!_sameCooking.keys
          .followedBy(_sameCooking.values)
          .any((cooking) => found(w, cooking)))
        w,
  ];
  int rank(CommonFood f) {
    if (things.isEmpty) return 0;
    final head = [
      for (final w in f.name.split(',').first.toLowerCase().split(' '))
        _singular(w),
    ];
    if (head.length == things.length && things.every(head.contains)) return 0;
    if (head.first.startsWith(things.first)) return 1;
    return things.every((t) => head.any((h) => h.startsWith(t))) ? 2 : 3;
  }

  final seen = <CommonFood>{};
  final first = [
    for (final m in matches)
      if (seen.add(m.food)) m,
  ];
  return [
    for (var r = 0; r <= 3; r++)
      for (final m in first)
        if (rank(m.food) == r) m,
  ];
}

int _named(List<String> words, CommonFoodWay way) =>
    words.where((w) => way.label.toLowerCase().startsWith(w)).length;

String _singular(String word) => switch (word) {
  _ when word.length > 4 && word.endsWith('ies') || word.endsWith('oes') =>
    word.substring(0, word.length - (word.endsWith('ies') ? 3 : 2)),
  _ when word.length > 3 && word.endsWith('s') && !word.endsWith('ss') =>
    word.substring(0, word.length - 1),
  _ => word,
};

const _egg = {
  '1 egg': 50.0,
  '2 eggs': 100.0,
  '3 eggs': 150.0,
  '1 small egg': 38.0,
  '1 extra large egg': 56.0,
};
const _breast = {
  '1 medium breast': 120.0,
  '1 small breast': 105.0,
  '1 large breast': 135.0,
  '1 cup, chopped': 140.0,
  '3 oz': 85.0,
};
const _thigh = {
  '1 medium thigh': 70.0,
  '1 small thigh': 65.0,
  '1 large thigh': 90.0,
  '1 cup, chopped': 140.0,
  '3 oz': 85.0,
};
const _fillet = {
  '1 fillet': 90.0,
  '1 large fillet': 135.0,
  '1 whole fish': 270.0,
  '3 oz': 85.0,
};
const _bigFillet = {'1 fillet': 140.0, '1 large fillet': 210.0, '3 oz': 85.0};
const _meat = {'1 serving (3 oz)': 85.0, '6 oz': 170.0, '1 oz': 28.35};
const _oil = {'1 tablespoon': 13.6, '1 teaspoon': 4.5, '1 cup': 218.0};
const _glass = {'1 cup': 244.0, '1/2 cup': 122.0, '1 fl oz': 30.5};
const _yogurt = {'1 cup': 245.0, '1 small tub (6 oz)': 170.0, '1/2 cup': 122.5};
const _cheese = {'1 slice': 28.0, '1 oz': 28.35, '1 cup, shredded': 113.0};
const _handful = {'1 handful (1 oz)': 28.35, '1/2 cup': 68.0, '1 cup': 137.0};
const _oneCup = {'1 cup': 160.0, '1/2 cup': 80.0};
const _beans = {'1 cup': 172.0, '1/2 cup': 86.0};

/// The foods people log most, with weights from the USDA data.
const commonFoods = <CommonFood>[
  // Eggs and dairy
  CommonFood(
    'Egg',
    CommonFoodGroup.eggsAndDairy,
    [
      CommonFoodWay('Boiled', 173424),
      CommonFoodWay('Fried', 173423, {
        '1 egg': 46,
        '2 eggs': 92,
        '3 eggs': 138,
      }),
      CommonFoodWay('Scrambled', 172187, {
        '1 egg': 61,
        '2 eggs': 122,
        '3 eggs': 183,
      }),
      CommonFoodWay('Poached', 172186),
      CommonFoodWay('Omelet', 172185, {
        '1 egg': 61,
        '2 eggs': 122,
        '3 eggs': 183,
      }),
      CommonFoodWay('Raw', 171287),
    ],
    _egg,
    also: 'hard whole',
  ),
  CommonFood(
    'Egg white',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('Raw', 172183)],
    {'1 egg white': 33, '2 egg whites': 66, '1 cup': 243},
  ),
  CommonFood('Milk, whole', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 171265),
  ], _glass),
  CommonFood(
    'Milk, 2% fat',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 171267)],
    _glass,
    also: 'reduced',
  ),
  CommonFood(
    'Milk, fat free',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 171269)],
    _glass,
    also: 'skim nonfat',
  ),
  CommonFood('Almond milk, unsweetened', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 2705409),
  ], _glass),
  CommonFood('Yogurt, plain, whole milk', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 171284),
  ], _yogurt),
  CommonFood('Yogurt, plain, low fat', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 170886),
  ], _yogurt),
  CommonFood(
    'Greek yogurt, plain, fat free',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 170894)],
    _yogurt,
    also: 'nonfat',
  ),
  CommonFood('Greek yogurt, plain, whole milk', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 171304),
  ], _yogurt),
  CommonFood(
    'Cheddar cheese',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 2705709)],
    {'1 slice': 21, '1 oz': 28.35, '1 cup, shredded': 113},
  ),
  CommonFood('Mozzarella cheese', CommonFoodGroup.eggsAndDairy, [
    CommonFoodWay('', 170845),
  ], _cheese),
  CommonFood(
    'Feta cheese',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 173420)],
    {'1 oz': 28.35, '1/4 cup, crumbled': 37.5, '1 cup, crumbled': 150},
  ),
  CommonFood(
    'Cottage cheese, 2% fat',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 172182)],
    {'1/2 cup': 113, '1 cup': 226},
    also: 'low',
  ),
  CommonFood(
    'Paneer',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 2705740)],
    {'1 oz': 28.35, '1/2 cup': 123, '1 cup': 246},
    also: 'cheese',
  ),
  CommonFood(
    'Cream cheese',
    CommonFoodGroup.eggsAndDairy,
    [CommonFoodWay('', 173418)],
    {'1 tablespoon': 14.5, '1 oz': 28.35},
  ),

  // Meat and fish
  CommonFood('Chicken breast, no skin', CommonFoodGroup.meatAndFish, [
    CommonFoodWay('Boiled', 171478),
    CommonFoodWay('Grilled', 2705968),
    CommonFoodWay('Roasted', 171477),
    CommonFoodWay('Fried', 171078),
    CommonFoodWay('Raw', 171077, {'4 oz': 113.4, '8 oz': 226.8}),
  ], _breast),
  CommonFood('Chicken thigh, no skin', CommonFoodGroup.meatAndFish, [
    CommonFoodWay('Boiled', 172389),
    CommonFoodWay('Grilled', 2706040),
    CommonFoodWay('Roasted', 172388),
  ], _thigh),
  CommonFood(
    'Chicken drumstick, no skin',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Roasted', 172376), CommonFoodWay('Boiled', 172852)],
    {'1 drumstick': 95, '2 drumsticks': 190, '3 oz': 85},
    also: 'leg',
  ),
  CommonFood('Turkey breast, no skin', CommonFoodGroup.meatAndFish, [
    CommonFoodWay('Roasted', 171496),
  ], _meat),
  CommonFood(
    'Beef steak, sirloin, lean',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Grilled', 168634)],
    {'1 serving (3 oz)': 85, '1 small steak': 120, '1 regular steak': 160},
  ),
  CommonFood(
    'Ground beef, 93% lean',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Grilled', 174752), CommonFoodWay('Fried', 174755)],
    _meat,
    also: 'mince minced burger patty',
  ),
  CommonFood(
    'Ground beef, 80% lean',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Grilled', 171797), CommonFoodWay('Fried', 171798)],
    _meat,
    also: 'mince minced burger patty',
  ),
  CommonFood(
    'Beef liver',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Fried', 168627, {'1 slice': 81, '3 oz': 85}),
      CommonFoodWay('Boiled', 168626),
    ],
    {'1 slice': 68, '3 oz': 85},
  ),
  CommonFood(
    'Lamb leg, lean',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Roasted', 174314)],
    _meat,
    also: 'mutton',
  ),
  CommonFood(
    'Lamb chop, lean',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Grilled', 172492)],
    {'1 chop': 46, '2 chops': 92, '3 oz': 85},
    also: 'mutton',
  ),
  CommonFood(
    'Goat',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('Roasted', 175304)],
    _meat,
    also: 'mutton meat',
  ),
  CommonFood(
    'Fish, any kind',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Fried', 2706227),
      CommonFoodWay('Baked', 2706225),
      CommonFoodWay('Steamed', 2706228),
    ],
    _fillet,
    also: 'fillet',
  ),
  CommonFood(
    'Salmon',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Baked', 2706286),
      CommonFoodWay('Grilled', 2706287),
      CommonFoodWay('Steamed', 2706290),
      CommonFoodWay('Fried', 2706289),
      CommonFoodWay('Raw', 175167),
    ],
    _bigFillet,
    also: 'fish fillet',
  ),
  CommonFood(
    'Cod',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Baked', 2706241),
      CommonFoodWay('Grilled', 2706242),
      CommonFoodWay('Steamed', 2706245),
      CommonFoodWay('Fried', 2706244),
    ],
    _bigFillet,
    also: 'white fish fillet',
  ),
  CommonFood(
    'Tilapia',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Baked', 175177),
      CommonFoodWay('Grilled', 2706320),
      CommonFoodWay('Steamed', 2706323),
      CommonFoodWay('Fried', 2706322),
    ],
    _fillet,
    also: 'white fish fillet',
  ),
  CommonFood(
    'Catfish',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Baked', 2706235),
      CommonFoodWay('Grilled', 2706236),
      CommonFoodWay('Steamed', 2706239),
      CommonFoodWay('Fried', 2706238),
    ],
    _fillet,
    also: 'fish fillet',
  ),
  CommonFood(
    'Tuna, canned in water',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('', 175158)],
    {'1 can, drained': 172, '3 oz': 85},
    also: 'fish',
  ),
  CommonFood(
    'Tuna, canned in oil',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('', 173708)],
    {'1 can, drained': 171, '3 oz': 85},
    also: 'fish',
  ),
  CommonFood(
    'Sardines, canned in oil',
    CommonFoodGroup.meatAndFish,
    [CommonFoodWay('', 175139)],
    {'1 can, drained': 92, '2 sardines': 24},
    also: 'fish',
  ),
  CommonFood(
    'Shrimp',
    CommonFoodGroup.meatAndFish,
    [
      CommonFoodWay('Boiled', 171971, {'4 large': 22, '3 oz': 85}),
      CommonFoodWay('Fried', 2706364),
    ],
    {'4 large': 60, '3 oz': 85, '1 cup': 135},
    also: 'prawn seafood',
  ),

  // Fruit
  CommonFood(
    'Apple',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 171688)],
    {'1 medium': 182, '1 small': 149, '1 large': 223, '1 cup, slices': 109},
    also: 'raw',
  ),
  CommonFood(
    'Banana',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 173944)],
    {'1 medium': 118, '1 small': 101, '1 large': 136, '1 cup, sliced': 150},
    also: 'raw',
  ),
  CommonFood(
    'Orange',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169097)],
    {'1 medium': 131, '1 small': 96, '1 large': 184, '1 cup, sections': 180},
    also: 'raw',
  ),
  CommonFood(
    'Mandarin orange',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169105)],
    {'1 medium': 88, '1 small': 76, '1 large': 120},
    also: 'raw tangerine clementine',
  ),
  CommonFood(
    'Grapes',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 174683)],
    {'1 cup': 151, '10 grapes': 49},
    also: 'raw',
  ),
  CommonFood(
    'Strawberries',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 167762)],
    {'1 cup, whole': 144, '1 medium': 12, '1 large': 18},
    also: 'raw berry berries',
  ),
  CommonFood(
    'Blueberries',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 171711)],
    {'1 cup': 148, '1/2 cup': 74},
    also: 'raw berry berries',
  ),
  CommonFood(
    'Mango',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169910)],
    {'1 cup, pieces': 165, '1 whole': 336, '1/2 mango': 168},
    also: 'raw',
  ),
  CommonFood(
    'Pineapple',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169124)],
    {'1 cup, chunks': 165, '1 slice': 84},
    also: 'raw',
  ),
  CommonFood(
    'Watermelon',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 167765)],
    {'1 cup, diced': 152, '1 wedge': 286},
    also: 'raw',
  ),
  CommonFood(
    'Cantaloupe',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169092)],
    {'1 cup, cubes': 160, '1 wedge': 69},
    also: 'raw melon',
  ),
  CommonFood(
    'Pear',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169118)],
    {'1 medium': 178, '1 small': 148, '1 large': 230},
    also: 'raw',
  ),
  CommonFood(
    'Peach',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169928)],
    {'1 medium': 150, '1 small': 130, '1 large': 175},
    also: 'raw',
  ),
  CommonFood(
    'Plum',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169949)],
    {'1 plum': 66, '1 cup, sliced': 165},
    also: 'raw',
  ),
  CommonFood(
    'Apricot',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 171697)],
    {'1 apricot': 35, '3 apricots': 105},
    also: 'raw',
  ),
  CommonFood(
    'Cherries',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 171719)],
    {'1 cup': 138, '10 cherries': 82},
    also: 'raw sweet cherry',
  ),
  CommonFood(
    'Kiwi',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 168153)],
    {'1 kiwi': 69, '1 cup, sliced': 180},
    also: 'raw kiwifruit',
  ),
  CommonFood(
    'Papaya',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169926)],
    {'1 cup, pieces': 145, '1 small': 157},
    also: 'raw',
  ),
  CommonFood(
    'Pomegranate',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 169134)],
    {'1/2 cup, seeds': 87, '1 whole': 282},
    also: 'raw',
  ),
  CommonFood(
    'Guava',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 173044)],
    {'1 guava': 55, '1 cup': 165},
    also: 'raw',
  ),
  CommonFood(
    'Grapefruit',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 174673)],
    {'1/2 grapefruit': 123, '1 cup, sections': 230},
    also: 'raw',
  ),
  CommonFood(
    'Avocado',
    CommonFoodGroup.fruit,
    [CommonFoodWay('', 171706)],
    {'1/2 avocado': 68, '1 avocado': 136},
    also: 'raw',
  ),

  // Nuts and dried fruit
  CommonFood(
    'Dates, medjool',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 168191)],
    {'3 dates': 72, '1 date': 24},
    also: 'dried fruit',
  ),
  CommonFood(
    'Dates, small (deglet noor)',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 171726)],
    {'3 dates': 21.3, '1 date': 7.1, '1/4 cup, chopped': 36.75},
    also: 'dried fruit',
  ),
  CommonFood(
    'Almonds',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Raw', 170567), CommonFoodWay('Roasted', 170158)],
    {'1 handful (1 oz)': 28.35, '10 almonds': 12, '1 cup': 143},
    also: 'nuts',
  ),
  CommonFood(
    'Walnuts',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Raw', 170187)],
    {'1 handful (1 oz)': 28.35, '1 cup, halves': 100},
    also: 'nuts',
  ),
  CommonFood(
    'Cashews',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Roasted', 170571), CommonFoodWay('Raw', 170162)],
    _handful,
    also: 'nuts',
  ),
  CommonFood(
    'Pistachios',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Roasted', 170185), CommonFoodWay('Raw', 170184)],
    {'1 handful (1 oz)': 28.35, '1/2 cup': 61.5, '1 cup': 123},
    also: 'nuts',
  ),
  CommonFood(
    'Peanuts',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Roasted', 173806), CommonFoodWay('Raw', 172430)],
    {'1 handful (1 oz)': 28.35, '1/2 cup': 73, '1 cup': 146},
    also: 'nuts groundnuts',
  ),
  CommonFood(
    'Hazelnuts',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Raw', 170581)],
    {'1 handful (1 oz)': 28.35, '10 nuts': 14, '1 cup': 135},
    also: 'nuts',
  ),
  CommonFood(
    'Pecans',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Raw', 170182)],
    {'1 handful (1 oz)': 28.35, '1 cup, halves': 99},
    also: 'nuts',
  ),
  CommonFood(
    'Brazil nuts',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Raw', 170569)],
    {'1 nut': 5, '3 nuts': 15, '1 handful (1 oz)': 28.35},
  ),
  CommonFood(
    'Mixed nuts',
    CommonFoodGroup.nuts,
    [CommonFoodWay('Roasted', 170585)],
    {'1 handful (1 oz)': 28.35, '1/2 cup': 65.5, '1 cup': 131},
  ),
  CommonFood(
    'Peanut butter',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 172470)],
    {'1 tablespoon': 16, '2 tablespoons': 32},
  ),
  CommonFood(
    'Coconut, fresh',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 170169)],
    {'1 piece': 45, '1 cup, shredded': 80},
    also: 'raw nuts',
  ),
  CommonFood(
    'Sunflower seeds',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 170562)],
    {'1 handful (1 oz)': 28.35, '1 tablespoon': 8.75, '1 cup': 140},
    also: 'raw',
  ),
  CommonFood(
    'Pumpkin seeds',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 170556)],
    {'1 handful (1 oz)': 28.35, '1 tablespoon': 8, '1 cup': 129},
    also: 'raw',
  ),
  CommonFood(
    'Flaxseed',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 169414)],
    {'1 tablespoon, ground': 7, '1 tablespoon, whole': 10.3},
    also: 'linseed seeds',
  ),
  CommonFood(
    'Raisins',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 168165)],
    {'1 small box': 43, '1 handful (1 oz)': 28.35, '1/4 cup': 36.25},
    also: 'dried fruit grapes',
  ),
  CommonFood(
    'Figs, dried',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 174665)],
    {'3 figs': 25.2, '1 fig': 8.4},
    also: 'fruit',
  ),
  CommonFood(
    'Apricots, dried',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 173941)],
    {'5 halves': 17.5, '1/4 cup': 32.5},
    also: 'fruit',
  ),
  CommonFood(
    'Prunes',
    CommonFoodGroup.nuts,
    [CommonFoodWay('', 168162)],
    {'3 prunes': 28.5, '1 prune': 9.5},
    also: 'dried fruit plums',
  ),

  // Oils and fats
  CommonFood(
    'Olive oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171413)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Canola oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 172336)],
    _oil,
    also: 'cooking rapeseed',
  ),
  CommonFood(
    'Vegetable oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 172370)],
    _oil,
    also: 'cooking soybean',
  ),
  CommonFood(
    'Sunflower oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171025)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Corn oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171029)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Peanut oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171410)],
    _oil,
    also: 'cooking groundnut',
  ),
  CommonFood(
    'Coconut oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171412)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Avocado oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 173573)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Sesame oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 171016)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Mustard oil',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 172337)],
    _oil,
    also: 'cooking',
  ),
  CommonFood(
    'Ghee',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 2710168)],
    {'1 tablespoon': 14, '1 teaspoon': 4.7},
    also: 'clarified butter',
  ),
  CommonFood(
    'Butter, salted',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 173410)],
    {'1 tablespoon': 14.2, '1 teaspoon': 4.7, '1 pat': 5},
  ),
  CommonFood(
    'Butter, unsalted',
    CommonFoodGroup.oils,
    [CommonFoodWay('', 173430)],
    {'1 tablespoon': 14.2, '1 teaspoon': 4.7, '1 pat': 5},
  ),

  // Vegetables
  CommonFood(
    'Potato',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Boiled', 170438),
      CommonFoodWay('Baked', 170093, {
        '1 medium': 173,
        '1 small': 138,
        '1 large': 299,
      }),
    ],
    {'1 medium': 136, '1/2 cup': 78},
  ),
  CommonFood(
    'French fries',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('', 2709456)],
    {'1 cup': 60, '10 fries': 50},
    also: 'fried potatoes chips',
  ),
  CommonFood(
    'Sweet potato',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Baked', 168483, {
        '1 medium': 114,
        '1 small': 60,
        '1 large': 180,
        '1 cup': 200,
      }),
      CommonFoodWay('Boiled', 168484),
    ],
    {'1 medium': 151, '1 cup, mashed': 328},
  ),
  CommonFood(
    'Broccoli',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Boiled', 169967),
      CommonFoodWay('Raw', 170379, {'1 cup, chopped': 91}),
    ],
    {'1 cup, chopped': 156, '1/2 cup, chopped': 78},
  ),
  CommonFood(
    'Carrot',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 170393),
      CommonFoodWay('Boiled', 170394, {'1 carrot': 46, '1/2 cup, slices': 78}),
    ],
    {'1 medium': 61, '1 cup, chopped': 128, '1 large': 72},
  ),
  CommonFood(
    'Tomato',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 170457),
      CommonFoodWay('Boiled', 170050, {'1 cup': 240, '1/2 cup': 120}),
    ],
    {'1 medium': 123, '1 large': 182, '5 cherry tomatoes': 85, '1 slice': 20},
  ),
  CommonFood(
    'Cucumber',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Raw', 168409)],
    {'1/2 cup, slices': 52, '1 whole': 301},
  ),
  CommonFood(
    'Lettuce, romaine',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Raw', 169247)],
    {'1 cup, shredded': 47, '1 leaf': 28},
    also: 'salad',
  ),
  CommonFood(
    'Spinach',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 168462),
      CommonFoodWay('Boiled', 168463, {'1 cup': 180, '1/2 cup': 90}),
    ],
    {'1 cup': 30, '2 cups': 60},
  ),
  CommonFood(
    'Onion',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 170000),
      CommonFoodWay('Boiled', 170001, {'1 medium': 94, '1 cup': 210}),
    ],
    {'1 medium': 110, '1 small': 70, '1/2 cup, chopped': 80},
  ),
  CommonFood(
    'Red pepper',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 170108),
      CommonFoodWay('Boiled', 170110, {'1 cup, strips': 135}),
    ],
    {'1 medium': 119, '1 cup, chopped': 149},
    also: 'sweet bell',
  ),
  CommonFood(
    'Mushrooms',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 169251),
      CommonFoodWay('Stir-fried', 169253, {'1 cup, sliced': 108}),
      CommonFoodWay('Boiled', 169252, {'1 cup, pieces': 156}),
    ],
    {'1 cup, slices': 70, '1 medium': 18},
  ),
  CommonFood(
    'Green beans',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Boiled', 169141)],
    {'1 cup': 125, '1/2 cup': 62.5},
  ),
  CommonFood('Green peas', CommonFoodGroup.vegetables, [
    CommonFoodWay('Boiled', 170420),
  ], _oneCup),
  CommonFood(
    'Sweet corn',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Boiled', 169999)],
    {'1 medium ear': 103, '1 cup': 149},
    also: 'cob maize',
  ),
  CommonFood(
    'Cauliflower',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Boiled', 170397),
      CommonFoodWay('Raw', 169986, {'1 cup, chopped': 107}),
    ],
    {'1 cup': 124, '1/2 cup': 62},
  ),
  CommonFood(
    'Cabbage',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Raw', 169975),
      CommonFoodWay('Boiled', 169976, {'1/2 cup': 75, '1 cup': 150}),
    ],
    {'1 cup, shredded': 70, '1 cup, chopped': 89},
  ),
  CommonFood(
    'Eggplant',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Boiled', 169229)],
    {'1 cup, cubes': 99},
    also: 'aubergine',
  ),
  CommonFood(
    'Okra',
    CommonFoodGroup.vegetables,
    [CommonFoodWay('Boiled', 169261)],
    {'1/2 cup, slices': 80, '8 pods': 85},
  ),
  CommonFood(
    'Zucchini',
    CommonFoodGroup.vegetables,
    [
      CommonFoodWay('Boiled', 169292),
      CommonFoodWay('Raw', 169291, {'1 medium': 196, '1 cup, sliced': 113}),
    ],
    {'1 cup, sliced': 180},
    also: 'courgette squash',
  ),

  // Grains and beans
  CommonFood(
    'White rice, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 168878)],
    {'1 cup': 158, '1/2 cup': 79},
    also: 'boiled steamed',
  ),
  CommonFood(
    'Brown rice, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 169704)],
    {'1 cup': 202, '1/2 cup': 101},
    also: 'boiled steamed',
  ),
  CommonFood(
    'Pasta, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 169737)],
    {'1 cup': 124, '2 cups': 248},
    also: 'boiled spaghetti macaroni noodles',
  ),
  CommonFood(
    'Whole wheat pasta, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 168910)],
    {'1 cup': 117, '2 cups': 234},
    also: 'boiled spaghetti macaroni noodles',
  ),
  CommonFood(
    'Oats, dry',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 173904)],
    {'1/2 cup': 40.5, '1 cup': 81},
    also: 'rolled raw oatmeal',
  ),
  CommonFood(
    'Oatmeal, cooked in water',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 173905)],
    {'1 cup': 234, '1/2 cup': 117},
    also: 'boiled porridge oats',
  ),
  CommonFood(
    'White bread',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 174924)],
    {'1 slice': 29, '2 slices': 58},
    also: 'toast',
  ),
  CommonFood(
    'Whole wheat bread',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 172688)],
    {'1 slice': 32, '2 slices': 64},
    also: 'toast',
  ),
  CommonFood(
    'Roti or chapati',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 174075)],
    {'1 piece': 43, '2 pieces': 86},
    also: 'bread whole wheat flatbread',
  ),
  CommonFood(
    'Naan, whole wheat',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 174077)],
    {'1 piece': 106, '1/2 piece': 53},
    also: 'bread flatbread',
  ),
  CommonFood(
    'Quinoa, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 168917)],
    {'1 cup': 185, '1/2 cup': 92.5},
    also: 'boiled',
  ),
  CommonFood(
    'Couscous, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 169700)],
    {'1 cup': 157, '1/2 cup': 78.5},
    also: 'boiled',
  ),
  CommonFood(
    'Lentils, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 172421)],
    {'1 cup': 198, '1/2 cup': 99},
    also: 'boiled dal daal',
  ),
  CommonFood(
    'Chickpeas, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 173757)],
    {'1 cup': 164, '1/2 cup': 82},
    also: 'boiled garbanzo chana',
  ),
  CommonFood(
    'Kidney beans, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 173740)],
    {'1 cup': 177, '1/2 cup': 88.5},
    also: 'boiled red rajma',
  ),
  CommonFood(
    'Black beans, cooked',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 173735)],
    _beans,
    also: 'boiled',
  ),
  CommonFood(
    'Tofu, firm',
    CommonFoodGroup.grains,
    [CommonFoodWay('', 172448)],
    {'1/2 cup': 126, '3 oz': 85},
    also: 'soy raw',
  ),
];
