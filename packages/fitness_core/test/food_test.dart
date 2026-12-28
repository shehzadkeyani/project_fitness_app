import 'package:fitness_core/fitness_core.dart';
import 'package:test/test.dart';

void main() {
  final week = [for (var i = 0; i < 7; i++) DateTime.utc(2027, 1, 4 + i)];

  group('daily needs', () {
    test('calories and protein match a worked example', () {
      // A man of 35, 178 cm and 87 kg:
      // 10 × 87 + 6.25 × 178 - 5 × 35 + 5 = 1812.5 at rest.
      expect(
        restingCalories(female: false, weightKg: 87, heightCm: 178, age: 35),
        1812.5,
      );
      expect(
        restingCalories(female: true, weightKg: 87, heightCm: 178, age: 35),
        1646.5,
      );
      // 45 minutes of strength: 2.5 × 87 × 0.75 = 163.125 more than resting.
      final gym = sessionCalories(TrainingKind.strength, 45, 87);
      expect(gym, 163.125);
      final t = dietTargets(
        female: false,
        age: 35,
        heightCm: 178,
        weightKg: 87,
        activity: 'sitting',
        goal: 'lose_fat',
        workoutCalories: [gym, gym, gym, gym],
      );
      // 1812.5 × 1.4 + 4 × 163.125 / 7 = 2630.7, less 400.
      expect((t.maintenance, t.average), (2630, 2230));
      // Three rest days and four training days, 100 apart, average 2230.7.
      expect((t.restDay, t.trainingDay), (2170, 2270));
      expect(t.proteinG, 153); // 0.8 g for each of 191.8 lb
      expect(t.raisedToMinimum, isFalse);
    });

    test('nobody is planned below the safe minimum, or in deficit while '
        'pregnant', () {
      DietTargets small({bool pregnant = false}) => dietTargets(
        female: true,
        age: 60,
        heightCm: 152,
        weightKg: 50,
        activity: 'sitting',
        goal: 'lose_fat',
        workoutCalories: [80, 80],
        pregnant: pregnant,
      );
      final t = small();
      expect(t.raisedToMinimum, isTrue);
      expect(t.restDay, greaterThanOrEqualTo(1200));
      final p = small(pregnant: true);
      expect(p.average, p.maintenance);
    });

    test('vitamins and minerals follow sex, age and pregnancy', () {
      DailyTarget of(Nutrient n, bool female, int age, {bool p = false}) =>
          dailyTargets(
            female: female,
            age: age,
            calories: 2000,
            proteinG: 100,
            pregnant: p,
          )[n]!;
      expect(of(Nutrient.iron, true, 35).goal, 18);
      expect(of(Nutrient.iron, true, 51).goal, 8);
      expect(of(Nutrient.iron, false, 35).goal, 8);
      expect(of(Nutrient.iron, true, 35, p: true).goal, 27);
      expect(of(Nutrient.folate, true, 28, p: true).goal, 600);
      expect(of(Nutrient.calcium, false, 71).goal, 1200);
      expect(of(Nutrient.sodium, false, 30).stayUnder, 2300);
      expect(of(Nutrient.saturatedFat, false, 30).stayUnder, closeTo(22.2, .1));
      // Magnesium in food is harmless. Its limit is for supplements.
      expect(of(Nutrient.magnesium, false, 30).isOver(900), isFalse);
      expect(of(Nutrient.zinc, false, 30).isOver(41), isTrue);
      expect(intakeLevel(99.6, const DailyTarget(goal: 100)), IntakeLevel.met);
    });

    test('a gap in the data is never counted as zero', () {
      final total = NutritionTotal([
        {'calories': 100, 'iron': 2},
        {'calories': 50},
      ]);
      expect(total.of(Nutrient.iron), 2);
      expect(total.missing(Nutrient.iron), 1);
      expect(total.isUnknown(Nutrient.iron), isFalse);
      expect(total.isUnknown(Nutrient.zinc), isTrue);
    });
  });

  test('barcodes are checked and brought to one form', () {
    expect(normalBarcode('036000291452'), '00036000291452');
    expect(normalBarcode('0 36000 29145 2'), '00036000291452');
    expect(normalBarcode('036000291453'), isNull);
    expect(normalBarcode('00000000'), isNull);
    // Printed as 0 425261 4 on a small package.
    expect(expandUpcE('04252614'), '042100005264');
    expect(typedBarcode('0 425261 4'), '00042100005264');
    expect(typedBarcode('4006381333931'), '04006381333931');
    expect(typedBarcode('12345'), isNull);
  });

  group('recipes', () {
    test('all are complete and pass the rules for published ones', () {
      expect(builtInRecipes, hasLength(greaterThanOrEqualTo(48)));
      expect(
        builtInRecipes.values.map((r) => r.name).toSet(),
        hasLength(builtInRecipes.length),
      );
      for (final r in builtInRecipes.values) {
        final read = recipeFromJson(recipeToJson(r));
        expect(recipeToJson(read), recipeToJson(r), reason: r.id);
        // Energy from protein, carbs and fat agrees with the calories.
        final n = r.perServing;
        final sum = n['protein']! * 4 + n['carbs']! * 4 + n['fat']! * 9;
        expect(sum / r.calories, inInclusiveRange(0.9, 1.25), reason: r.id);
        expect(r.calories, inInclusiveRange(90, 700), reason: r.id);
        expect(n['sodium'], lessThan(1300), reason: r.id);
      }
    });

    test('names of foods agree with diets and allergens', () {
      const signs = {
        'milk': ['Milk', 'yogurt', 'Feta', 'Mozzarella', 'cheese'],
        'egg': ['Egg whites', 'Eggs'],
        'fish': ['Salmon', 'Cod', 'Tilapia', 'tuna'],
        'shellfish': ['Shrimp'],
        'tree_nuts': ['Almond', 'Walnuts', 'Pistachios'],
        'peanuts': ['Peanut'],
        'wheat': ['heat', 'Bulgur', 'Couscous', 'Soy sauce'],
        'soy': ['tofu', 'Tempeh', 'Soy', 'Edamame'],
        'sesame': ['Sesame', 'Hummus'],
      };
      const meat = ['Chicken', 'turkey', 'beef', 'steak'];
      for (final r in builtInRecipes.values) {
        bool has(List<String> words) =>
            r.ingredients.any((i) => words.any(i.name.contains));
        for (final MapEntry(:key, :value) in signs.entries) {
          expect(
            r.allergens.contains(key),
            has(value),
            reason: '${r.id}: $key',
          );
        }
        final fish = has([...signs['fish']!, ...signs['shellfish']!]);
        expect(r.vegetarian, !fish && !has(meat), reason: r.id);
        expect(
          r.vegan,
          r.vegetarian && !has([...signs['milk']!, ...signs['egg']!, 'Honey']),
          reason: r.id,
        );
      }
    });

    test('nutrition is the sum of the ingredients', () {
      const recipe = Recipe(
        id: 'a',
        name: 'A',
        slots: [MealSlot.lunch],
        minutes: 5,
        servings: 2,
        vegetarian: true,
        vegan: true,
        halal: true,
        allergens: [],
        steps: ['Eat.'],
        ingredients: [
          Ingredient('Rice', 1, 'cup', 200, Aisle.grains, food: 1),
          Ingredient('Peas', 1, 'cup', 100, Aisle.frozen, food: 2),
          Ingredient('Pepper', 1, 'tsp', 2, Aisle.spices, food: 3),
        ],
      );
      expect(
        nutritionOf(recipe, {
          1: {'calories': 120, 'iron': 0.5, 'zinc': 1},
          2: {'calories': 80, 'iron': 2},
          3: {'calories': 250},
        }),
        // Zinc is not known for the peas. A pinch of pepper hides nothing.
        {'calories': 162.5, 'iron': 1.5},
      );
    });

    test('a wrong recipe is refused with the field to fix', () {
      final good = recipeToJson(builtInRecipes['spinach-feta-scramble']!);
      for (final (field, value) in [
        ('name', ' '),
        ('slots', ['brunch']),
        ('ingredients', <Object>[]),
        ('allergens', null),
        ('allergens', ['gluten']),
        ('vegan', true),
        ('servings', 0),
      ]) {
        expect(
          () => recipeFromJson({...good, field: value}),
          throwsA(isA<InvalidRecord>().having((e) => e.field, 'field', field)),
          reason: '$field: $value',
        );
      }
    });
  });

  group('meal planner', () {
    List<PlannedMeal> plan({
      String? diet,
      FoodLimits limits = const FoodLimits(),
      int calories = 2000,
      int protein = 120,
      int perDay = 4,
      int seed = 1,
      Set<String> disliked = const {},
      Set<DateTime> training = const {},
    }) => planMeals(
      days: week,
      recipes: suitableRecipes(
        builtInRecipes.values,
        dietType: diet,
        limits: limits,
      ),
      targets: DietTargets(
        maintenance: calories,
        restDay: calories,
        trainingDay: calories + 100,
        average: calories,
        proteinG: protein,
        raisedToMinimum: false,
      ),
      nutrients: dailyTargets(
        female: true,
        age: 35,
        calories: calories.toDouble(),
        proteinG: protein.toDouble(),
      ),
      trainingDays: training,
      mealsPerDay: perDay,
      seed: seed,
      disliked: disliked,
    );

    double caloriesOn(DateTime day, List<PlannedMeal> meals) => meals
        .where((m) => m.day == day)
        .fold(0, (sum, m) => sum + m.recipe.calories * m.servings);

    test('every diet with every single allergy gets a full week', () {
      for (final diet in [null, 'vegetarian', 'vegan', 'halal']) {
        for (final allergy in [null, ...allergens.keys]) {
          for (final calories in [1200, 2000, 3300]) {
            final why = '$diet, no $allergy, $calories kcal';
            final meals = plan(
              diet: diet,
              limits: FoodLimits(allergies: {?allergy}),
              calories: calories,
              protein: (calories * 0.2 / 4).round(),
            );
            expect(meals, hasLength(28), reason: why);
            for (final m in meals) {
              expect(m.recipe.allergens, isNot(contains(allergy)), reason: why);
              if (diet == 'vegan') expect(m.recipe.vegan, isTrue);
              if (diet == 'vegetarian') expect(m.recipe.vegetarian, isTrue);
            }
            for (final day in week) {
              expect(
                caloriesOn(day, meals),
                closeTo(calories, calories * 0.05),
                reason: why,
              );
            }
          }
        }
      }
    });

    test('meets protein, varies dinners and gives more on training days', () {
      final meals = plan(training: {week[0], week[2]});
      expect(caloriesOn(week[0], meals), closeTo(2100, 60));
      expect(caloriesOn(week[1], meals), closeTo(2000, 60));
      for (final day in week) {
        final protein = meals
            .where((m) => m.day == day)
            .fold(0.0, (sum, m) => sum + m.recipe.protein * m.servings);
        expect(protein, greaterThan(120 * 0.95));
      }
      final dinners = meals.where((m) => m.slot == MealSlot.dinner);
      expect(
        dinners.map((m) => m.recipe.id).toSet().length,
        greaterThanOrEqualTo(6),
      );
    });

    test('is the same for the same week and differs in the next', () {
      List<String> ids(List<PlannedMeal> m) => [
        for (final x in m) '${x.recipe.id} ${x.servings}',
      ];
      expect(ids(plan()), ids(plan()));
      expect(ids(plan(seed: 2)), isNot(ids(plan())));
    });

    test('follows meals a day, foods to avoid and earlier swaps', () {
      for (var n = 1; n <= 6; n++) {
        expect(plan(perDay: n), hasLength(7 * n));
      }
      final meals = plan(
        limits: FoodLimits(avoid: FoodLimits.parseAvoid('Eggs, berries; COD')),
      );
      for (final m in meals) {
        for (final i in m.recipe.ingredients) {
          expect(i.name.toLowerCase(), isNot(matches(r'\b(egg|berr|cod)')));
        }
      }
      final first = plan().map((m) => m.recipe.id).toSet();
      final often = first.take(2).toSet();
      final after = plan(disliked: often).map((m) => m.recipe.id);
      expect(after.where(often.contains).length, lessThanOrEqualTo(1));
    });

    test('a meal with no suitable recipe gives no week', () {
      final none = plan(
        diet: 'vegan',
        limits: const FoodLimits(
          avoid: ['bean', 'lentil', 'chickpea', 'tofu', 'tempeh', 'edamame'],
        ),
      );
      expect(none, isEmpty);
    });

    test('other choices for a meal keep its calories', () {
      final now = builtInRecipes['salmon-sweet-potato']!;
      final others = mealAlternatives(
        now,
        1.25,
        slot: MealSlot.dinner,
        suitable: builtInRecipes.values,
      );
      expect(others.map((o) => o.recipe.id), isNot(contains(now.id)));
      expect(others, hasLength(greaterThan(10)));
      final best = others.first;
      expect(
        best.recipe.calories * best.servings,
        closeTo(now.calories * 1.25, 80),
      );
    });
  });

  test('the grocery list adds up what the week needs', () {
    final oats = builtInRecipes['blueberry-overnight-oats']!;
    final soup = builtInRecipes['lentil-vegetable-soup']!;
    final list = groceriesFor([
      (recipe: oats, servings: 1),
      (recipe: oats, servings: 1.5),
      (recipe: soup, servings: 2),
    ]);
    GroceryItem item(String name) =>
        list.values.expand((l) => l).singleWhere((i) => i.name == name);
    expect(item('Rolled oats').amount, 1.25);
    expect(item('Rolled oats').grams, closeTo(101.25, 0.01));
    // Two of the four servings that the recipe makes.
    expect(item('Carrot').amount, 1.5);
    expect(list.keys.first, Aisle.produce);
  });

  test('amounts read the way cooks write them', () {
    String show(double n, String unit, double grams) =>
        describeAmount(n, unit, grams, UnitSystem.metric);
    expect(show(0.5, 'cup', 40.5), '1/2 cup (41 g)');
    expect(show(1.5, 'cup', 222), '1 1/2 cups (222 g)');
    expect(show(2, '', 100), '2 (100 g)');
    expect(show(1, 'clove', 3), '1 clove');
    expect(show(3, 'clove', 9), '3 cloves');
    expect(show(5, 'oz', 141.75), '142 g');
    expect(describeAmount(5, 'oz', 141.75, UnitSystem.us), '5 oz');
    expect(show(0.125, 'tsp', 0.75), '1/8 tsp');
  });

  test('foods for a gap fit what someone eats', () {
    List<String> b12(String? diet, [Set<String> allergies = const {}]) =>
        foodsRichIn(
          Nutrient.b12,
          dietType: diet,
          limits: FoodLimits(allergies: allergies),
        );
    expect(b12(null).first, contains('salmon'));
    expect(b12('vegan'), ['fortified soy milk', 'fortified nutritional yeast']);
    expect(b12('vegan', {'soy'}), ['fortified nutritional yeast']);
    expect(foodsRichIn(Nutrient.calories, dietType: null), isEmpty);
  });

  group('common foods', () {
    test('each has nutrition and portions that make sense', () {
      final names = <String>{};
      for (final f in commonFoods) {
        expect(names.add(f.name), isTrue, reason: f.name);
        expect(f.ways.map((w) => w.label).toSet(), hasLength(f.ways.length));
        for (final w in f.ways) {
          final food = f.as(w);
          expect(isFoodRef(food.ref), isTrue);
          expect(food.portions.last.label, 'g');
          for (final p in food.portions) {
            expect(p.grams, inInclusiveRange(1, 400), reason: food.name);
          }
          final a = food.amounts;
          expect(a.length, greaterThan(20), reason: food.name);
          // Protein and carbs give 4 kcal a gram and fat 9, near enough.
          final from = a['protein']! * 4 + a['carbs']! * 4 + a['fat']! * 9;
          expect(
            a['calories'],
            inInclusiveRange(from * 0.6 - 5, from * 1.15 + 5),
            reason: food.name,
          );
        }
      }
      for (final g in CommonFoodGroup.values) {
        expect(commonFoods.where((f) => f.group == g), isNotEmpty);
      }
    });

    test('words find the food and the way it was cooked', () {
      String first(String text) {
        final m = searchCommonFoods(text).first;
        return m.food.as(m.way).name;
      }

      for (final (text, name) in const [
        ('boiled eggs', 'Egg, boiled'),
        ('eggs', 'Egg, boiled'),
        ('boiled chicken breast', 'Chicken breast, no skin, boiled'),
        ('Fried Fish', 'Fish, any kind, fried'),
        ('grilled salmon', 'Salmon, grilled'),
        ('apples', 'Apple'),
        ('banana', 'Banana'),
        ('nuts', 'Brazil nuts, raw'),
        ('almonds', 'Almonds, raw'),
        ('roasted almonds', 'Almonds, roasted'),
        ('dates', 'Dates, medjool'),
        ('cooking oil', 'Olive oil'),
        ('oil', 'Olive oil'),
        ('tomatoes', 'Tomato, raw'),
        ('strawberries', 'Strawberries'),
        ('daal', 'Lentils, cooked'),
      ]) {
        expect(first(text), name, reason: text);
      }
      for (final none in ['', '  ', 'pizza', 'chicken pizza']) {
        expect(searchCommonFoods(none), isEmpty, reason: none);
      }
    });

    test('one tap holds what the USDA data says', () {
      final egg = commonFoods.first.as(commonFoods.first.ways.first);
      expect(egg.portions.first.label, '1 egg');
      expect(
        egg.amounts['calories']! * egg.portions.first.share,
        closeTo(77.5, 0.01),
      );
    });
  });
}
