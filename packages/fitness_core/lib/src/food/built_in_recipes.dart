import 'food.dart';
import 'recipe.dart';

/// The recipes that ship with the app. They are original, so there is nobody
/// to credit. A dietitian has not looked at them yet.
///
/// Diet flags and allergens are never typed in for a recipe. They follow from
/// its ingredients, which are listed once, at the end of this file.
final writtenRecipes = <Recipe>[
  // Breakfast.
  _recipe(
    'blueberry-overnight-oats',
    'Blueberry overnight oats',
    _morning,
    5,
    [
      (_oats, 0.5),
      (_greekYogurt, 0.5),
      (_milk, 0.5),
      (_chia, 1),
      (_blueberries, 0.75),
      (_honey, 1),
    ],
    [
      'Stir the oats, yogurt, milk, chia seeds and honey together in a jar.',
      'Close it and leave it in the fridge overnight, or for at least 4 hours.',
      'Top with the blueberries and eat it cold.',
    ],
  ),
  _recipe(
    'banana-walnut-oatmeal',
    'Banana walnut oatmeal',
    _morning,
    10,
    [
      (_oats, 0.5),
      (_soyMilk, 1),
      (_banana, 1),
      (_walnuts, 2),
      (_flax, 1),
      (_cinnamon, 0.5),
    ],
    [
      'Simmer the oats in the soy milk for 5 minutes, stirring often.',
      'Mash in half of the banana with the cinnamon and flaxseed.',
      'Slice the rest over the top and add the walnuts.',
    ],
  ),
  _recipe(
    'spinach-feta-scramble',
    'Spinach and feta scramble',
    _morning,
    10,
    [
      (_egg, 2),
      (_eggWhite, 2),
      (_spinach, 2),
      (_tomato, 0.5),
      (_feta, 1),
      (_oliveOil, 1),
      (_bread, 1),
    ],
    [
      'Toast the bread and beat the eggs with the egg whites.',
      'Warm the oil in a pan and cook the tomatoes and spinach until the leaves wilt.',
      'Pour in the eggs and stir slowly until they are just set.',
      'Crumble the feta over and serve with the toast.',
    ],
  ),
  _recipe(
    'tofu-pepper-scramble',
    'Tofu and pepper scramble',
    _morning,
    15,
    [
      (_tofu, 8),
      (_redPepper, 0.5),
      (_onion, 0.25),
      (_spinach, 1),
      (_oliveOil, 1),
      (_turmeric, 0.25),
      (_cumin, 0.25),
      (_cornTortilla, 2),
    ],
    [
      'Soften the onion and pepper in the oil for 5 minutes.',
      'Crumble in the tofu with the turmeric and cumin and cook for 5 minutes.',
      'Stir in the spinach until it wilts.',
      'Serve in the warmed tortillas.',
    ],
  ),
  _recipe(
    'greek-yogurt-berry-bowl',
    'Greek yogurt and berry bowl',
    _morning,
    5,
    [
      (_greekYogurt, 1),
      (_strawberries, 1),
      (_oats, 0.25),
      (_almonds, 2),
      (_honey, 1),
    ],
    [
      'Spoon the yogurt into a bowl.',
      'Slice the strawberries over it.',
      'Top with the oats, almonds and honey.',
    ],
  ),
  _recipe(
    'avocado-egg-toast',
    'Avocado toast with eggs',
    _morning,
    12,
    [(_bread, 2), (_avocado, 0.5), (_egg, 2), (_tomato, 0.5), (_lemon, 1)],
    [
      'Boil the eggs for 7 minutes, cool them in cold water and peel them.',
      'Toast the bread and mash the avocado with the lemon juice.',
      'Spread the avocado on the toast and top with sliced egg and tomato.',
    ],
  ),
  _recipe(
    'peanut-butter-banana-toast',
    'Peanut butter banana toast',
    _morning,
    5,
    [
      (_bread, 2),
      (_peanutButter, 2),
      (_banana, 1),
      (_chia, 0.5),
      (_soyMilk, 1),
    ],
    [
      'Toast the bread and spread it with the peanut butter.',
      'Slice the banana over it and sprinkle with chia seeds.',
      'Drink the soy milk with it.',
    ],
  ),
  _recipe(
    'sweet-potato-black-bean-hash',
    'Sweet potato and black bean hash',
    _morning,
    25,
    [
      (_sweetPotato, 1.5),
      (_blackBeans, 0.5),
      (_redPepper, 0.5),
      (_onion, 0.25),
      (_kale, 2),
      (_oliveOil, 1),
      (_paprika, 0.5),
      (_pumpkinSeeds, 1),
    ],
    [
      'Cut the sweet potato into small cubes and fry them in the oil for 12 minutes, covered.',
      'Add the onion, pepper and paprika and cook for 5 minutes.',
      'Stir in the drained beans and the kale until the kale wilts.',
      'Scatter the pumpkin seeds over it.',
    ],
  ),
  _recipe(
    'raspberry-chia-pudding',
    'Raspberry chia pudding',
    _morning,
    5,
    [
      (_soyMilk, 1),
      (_chia, 3),
      (_raspberries, 0.75),
      (_maple, 1),
      (_pumpkinSeeds, 1),
    ],
    [
      'Whisk the soy milk, chia seeds and maple syrup, wait 5 minutes and whisk again.',
      'Leave it in the fridge overnight until it is thick.',
      'Top with the thawed raspberries and the pumpkin seeds.',
    ],
  ),
  _recipe(
    'cottage-cheese-pear-bowl',
    'Cottage cheese and pear bowl',
    _morning,
    5,
    [(_cottageCheese, 1), (_pear, 1), (_walnuts, 2), (_cinnamon, 0.25)],
    [
      'Spoon the cottage cheese into a bowl.',
      'Cube the pear over it.',
      'Add the walnuts and cinnamon.',
    ],
  ),
  _recipe(
    'egg-bean-breakfast-tacos',
    'Egg and bean breakfast tacos',
    _morning,
    12,
    [
      (_cornTortilla, 3),
      (_egg, 2),
      (_blackBeans, 0.33),
      (_salsa, 4),
      (_avocado, 0.25),
      (_oliveOil, 0.5),
    ],
    [
      'Warm the tortillas in a dry pan, then the drained beans.',
      'Scramble the eggs in the oil.',
      'Fill the tortillas with beans and eggs, and top with salsa and sliced avocado.',
    ],
  ),
  _recipe(
    'coconut-mango-quinoa-porridge',
    'Mango quinoa porridge',
    _morning,
    20,
    [
      (_quinoa, 0.33),
      (_coconutMilk, 4),
      (_mango, 0.75),
      (_pumpkinSeeds, 2),
      (_maple, 0.5),
    ],
    [
      'Rinse the quinoa and simmer it in two thirds of a cup of water for 15 minutes.',
      'Stir in the coconut milk and maple syrup and warm it through.',
      'Top with the mango and pumpkin seeds.',
    ],
  ),

  // Lunch and dinner.
  _recipe(
    'chicken-quinoa-bowl',
    'Chicken, quinoa and broccoli bowl',
    _main,
    30,
    [
      (_chickenBreast, 5),
      (_quinoa, 0.33),
      (_broccoli, 1.5),
      (_carrot, 1),
      (_oliveOil, 2),
      (_lemon, 1),
      (_garlic, 1),
      (_salt, 0.125),
    ],
    [
      'Simmer the rinsed quinoa in two thirds of a cup of water for 15 minutes.',
      'Cut the chicken into strips and fry it in half the oil for 8 minutes, until no pink is left.',
      'Steam the broccoli and sliced carrot for 5 minutes.',
      'Mix the rest of the oil with the lemon juice, chopped garlic and salt, and pour it over everything.',
    ],
  ),
  _recipe(
    'lentil-vegetable-soup',
    'Lentil and vegetable soup',
    _main,
    40,
    [
      (_lentils, 1.33),
      (_carrot, 3),
      (_celery, 2),
      (_onion, 1),
      (_garlic, 3),
      (_crushedTomatoes, 2),
      (_spinach, 4),
      (_oliveOil, 6),
      (_cumin, 2),
      (_salt, 0.75),
    ],
    [
      'Soften the chopped onion, carrots and celery in the oil for 8 minutes.',
      'Stir in the garlic and cumin for 1 minute.',
      'Add the lentils, tomatoes, salt and 6 cups of water, and simmer for 25 minutes.',
      'Stir in the spinach just before serving.',
    ],
    servings: 4,
  ),
  _recipe(
    'salmon-sweet-potato',
    'Salmon with sweet potato and green beans',
    _dinner,
    35,
    [
      (_salmon, 5),
      (_sweetPotato, 1.5),
      (_greenBeans, 1.5),
      (_oliveOil, 1),
      (_lemon, 1),
      (_salt, 0.125),
    ],
    [
      'Heat the oven to 425°F.',
      'Toss the sweet potato cubes with the oil and salt and roast them for 15 minutes.',
      'Add the salmon and green beans to the tray and roast for 12 minutes, until the salmon flakes.',
      'Squeeze the lemon over it.',
    ],
  ),
  _recipe(
    'turkey-bean-chili',
    'Turkey and bean chili',
    _main,
    40,
    [
      (_turkey, 16),
      (_kidneyBeans, 1.5),
      (_blackBeans, 1),
      (_crushedTomatoes, 3),
      (_onion, 1),
      (_redPepper, 1.5),
      (_garlic, 3),
      (_oliveOil, 3),
      (_chiliPowder, 6),
      (_cumin, 2),
      (_salt, 0.5),
    ],
    [
      'Brown the turkey in the oil with the chopped onion for 8 minutes.',
      'Add the pepper, garlic, chili powder and cumin and stir for 2 minutes.',
      'Add the tomatoes, drained beans, salt and a cup of water, and simmer for 25 minutes.',
    ],
    servings: 4,
  ),
  _recipe(
    'chickpea-spinach-curry',
    'Chickpea and spinach curry',
    _main,
    30,
    [
      (_chickpeas, 3),
      (_spinach, 8),
      (_crushedTomatoes, 2),
      (_coconutMilk, 10),
      (_onion, 1),
      (_garlic, 3),
      (_ginger, 3),
      (_curry, 6),
      (_oliveOil, 3),
      (_salt, 0.5),
      (_brownRice, 1),
    ],
    [
      'Cook the rice in 2 cups of water, about 30 minutes, covered.',
      'Soften the chopped onion in the oil, then stir in the garlic, ginger and curry powder.',
      'Add the tomatoes, coconut milk, chickpeas and salt and simmer for 12 minutes.',
      'Stir in the spinach until it wilts, and serve over the rice.',
    ],
    servings: 4,
  ),
  _recipe(
    'tofu-broccoli-stir-fry',
    'Tofu and broccoli stir-fry',
    _main,
    30,
    [
      (_tofu, 6),
      (_broccoli, 1.5),
      (_redPepper, 0.5),
      (_soySauce, 1.5),
      (_ginger, 1),
      (_garlic, 1),
      (_sesameOil, 2),
      (_brownRice, 0.25),
    ],
    [
      'Cook the rice in half a cup of water, about 30 minutes, covered.',
      'Press the tofu dry, cube it and fry it in half the oil until golden.',
      'Stir-fry the broccoli and pepper in the rest of the oil for 4 minutes.',
      'Add the garlic, ginger, soy sauce and tofu and toss for 1 minute. Serve over the rice.',
    ],
  ),
  _recipe(
    'beef-pepper-fajita-bowl',
    'Beef and pepper fajita bowl',
    _main,
    30,
    [
      (_sirloin, 5),
      (_redPepper, 1),
      (_onion, 0.5),
      (_blackBeans, 0.5),
      (_brownRice, 0.25),
      (_oliveOil, 1),
      (_chiliPowder, 1),
      (_lime, 1),
      (_salsa, 4),
    ],
    [
      'Cook the rice in half a cup of water, about 30 minutes, covered.',
      'Slice the steak thinly, rub it with chili powder and sear it in half the oil for 3 minutes.',
      'Take it out and fry the sliced pepper and onion in the rest of the oil for 6 minutes.',
      'Build the bowl with rice, warm beans, vegetables and steak. Top with salsa and lime juice.',
    ],
  ),
  _recipe(
    'tuna-white-bean-salad',
    'Tuna and white bean salad',
    _lunch,
    10,
    [
      (_tuna, 4),
      (_whiteBeans, 0.75),
      (_romaine, 2),
      (_tomato, 0.75),
      (_cucumber, 1),
      (_onion, 0.125),
      (_oliveOil, 3),
      (_lemon, 2),
    ],
    [
      'Rinse and drain the beans, and drain the tuna.',
      'Chop the lettuce, tomatoes, cucumber and onion.',
      'Toss everything with the oil and lemon juice.',
    ],
  ),
  _recipe(
    'chicken-hummus-wrap',
    'Chicken and hummus wrap',
    _lunch,
    20,
    [
      (_wheatTortilla, 2),
      (_chickenBreast, 4),
      (_hummus, 3),
      (_romaine, 1),
      (_cucumber, 0.5),
      (_carrot, 0.5),
      (_oliveOil, 1),
    ],
    [
      'Fry the chicken in the oil for 6 minutes on each side, until no pink is left, and slice it.',
      'Spread the tortillas with the hummus.',
      'Fill them with the chicken, lettuce, cucumber and grated carrot, and roll them up.',
    ],
  ),
  _recipe(
    'chickpea-greek-salad',
    'Greek salad with chickpeas',
    _lunch,
    12,
    [
      (_chickpeas, 0.75),
      (_cucumber, 1.5),
      (_tomato, 1),
      (_redPepper, 0.5),
      (_feta, 1.5),
      (_olives, 1),
      (_oliveOil, 2),
      (_lemon, 1),
      (_oregano, 0.5),
      (_pita, 1),
    ],
    [
      'Chop the cucumber, tomatoes and pepper.',
      'Toss them with the chickpeas, olives, oil, lemon juice and oregano.',
      'Crumble the feta over and serve with the warm pita.',
    ],
  ),
  _recipe(
    'turkey-zucchini-pasta',
    'Pasta with turkey and zucchini',
    _dinner,
    25,
    [
      (_pasta, 8),
      (_turkey, 16),
      (_zucchini, 3),
      (_crushedTomatoes, 3),
      (_onion, 1),
      (_garlic, 3),
      (_oliveOil, 3),
      (_oregano, 2),
      (_salt, 0.5),
    ],
    [
      'Boil the pasta as the package says.',
      'Brown the turkey and chopped onion in the oil for 8 minutes.',
      'Add the zucchini, garlic and oregano and cook for 4 minutes.',
      'Stir in the tomatoes and salt, simmer for 8 minutes and mix with the pasta.',
    ],
    servings: 4,
  ),
  _recipe(
    'white-bean-kale-pasta',
    'Pasta with white beans and kale',
    _main,
    25,
    [
      (_pasta, 8),
      (_whiteBeans, 2),
      (_kale, 8),
      (_tomato, 2),
      (_garlic, 4),
      (_oliveOil, 9),
      (_lemon, 4),
      (_salt, 0.5),
    ],
    [
      'Boil the pasta as the package says, and keep a cup of the water.',
      'Warm the garlic and tomatoes in the oil until the tomatoes soften.',
      'Add the kale, drained beans, salt and half of the pasta water and cook for 5 minutes.',
      'Toss with the pasta and lemon juice.',
    ],
    servings: 4,
  ),
  _recipe(
    'shrimp-bok-choy-noodles',
    'Shrimp and bok choy noodles',
    _dinner,
    20,
    [
      (_riceNoodles, 2),
      (_shrimp, 5),
      (_bokChoy, 2),
      (_redPepper, 0.5),
      (_soySauce, 0.5),
      (_sesameOil, 2),
      (_garlic, 2),
      (_ginger, 1),
      (_lime, 1),
    ],
    [
      'Soak the noodles in hot water as the package says.',
      'Fry the shrimp in half the oil for 3 minutes, until pink, and take them out.',
      'Stir-fry the bok choy, pepper, garlic and ginger in the rest of the oil for 3 minutes.',
      'Add the noodles, shrimp, soy sauce and lime juice and toss.',
    ],
  ),
  _recipe(
    'cod-potatoes-asparagus',
    'Baked cod with potatoes and asparagus',
    _dinner,
    40,
    [
      (_cod, 7),
      (_potato, 1.5),
      (_asparagus, 1.5),
      (_oliveOil, 3),
      (_lemon, 1),
      (_garlic, 1),
      (_paprika, 0.5),
      (_salt, 0.25),
    ],
    [
      'Heat the oven to 425°F.',
      'Toss the diced potatoes with two thirds of the oil, the paprika and salt, and roast for 20 minutes.',
      'Add the asparagus and cod, brush them with the rest of the oil and garlic, and roast for 12 minutes.',
      'Squeeze the lemon over it.',
    ],
  ),
  _recipe(
    'stuffed-sweet-potato',
    'Sweet potato stuffed with beans',
    _main,
    15,
    [
      (_sweetPotato, 2),
      (_blackBeans, 0.75),
      (_corn, 0.5),
      (_salsa, 4),
      (_avocado, 0.33),
      (_lime, 1),
    ],
    [
      'Prick the whole sweet potato and microwave it for 8 minutes, until soft.',
      'Warm the drained beans with the corn and salsa.',
      'Split the potato, fill it, and top with the avocado and lime juice.',
    ],
  ),
  _recipe(
    'red-lentil-dal',
    'Red lentil dal with rice',
    _main,
    35,
    [
      (_redLentils, 1.33),
      (_brownRice, 1),
      (_onion, 1),
      (_tomato, 1),
      (_garlic, 3),
      (_ginger, 3),
      (_turmeric, 1),
      (_cumin, 2),
      (_oliveOil, 6),
      (_spinach, 4),
      (_salt, 0.75),
    ],
    [
      'Cook the rice in 2 cups of water, about 30 minutes, covered.',
      'Simmer the rinsed lentils with the turmeric and 4 cups of water for 20 minutes.',
      'Fry the chopped onion, garlic, ginger and cumin in the oil until golden, then add the tomatoes.',
      'Stir this into the lentils with the salt and spinach, and serve over the rice.',
    ],
    servings: 4,
  ),
  _recipe(
    'chicken-thigh-couscous',
    'Chicken thighs with chickpea couscous',
    _dinner,
    35,
    [
      (_chickenThigh, 20),
      (_couscous, 1),
      (_chickpeas, 1.5),
      (_zucchini, 3),
      (_redPepper, 1.5),
      (_oliveOil, 6),
      (_paprika, 2),
      (_cumin, 1),
      (_lemon, 3),
      (_salt, 0.75),
    ],
    [
      'Heat the oven to 425°F. Rub the chicken with half the oil, the paprika, cumin and salt.',
      'Roast the chicken with the zucchini and pepper for 25 minutes, until no pink is left.',
      'Pour 1 1/4 cups of boiling water over the couscous, cover it for 5 minutes and fluff it.',
      'Stir in the chickpeas, lemon juice and the rest of the oil, and serve with the chicken.',
    ],
    servings: 4,
  ),
  _recipe(
    'tempeh-peanut-noodles',
    'Peanut noodles with tempeh',
    _main,
    25,
    [
      (_riceNoodles, 2),
      (_tempeh, 0.6),
      (_redCabbage, 1),
      (_carrot, 1),
      (_peanutButter, 1.5),
      (_soySauce, 1),
      (_lime, 1),
      (_ginger, 1),
      (_sesameOil, 1),
    ],
    [
      'Soak the noodles in hot water as the package says.',
      'Cube the tempeh and fry it in the oil until golden.',
      'Whisk the peanut butter, soy sauce, lime juice and ginger with 2 tablespoons of hot water.',
      'Toss the noodles, shredded cabbage, grated carrot and tempeh with the sauce.',
    ],
  ),
  _recipe(
    'beef-barley-mushroom',
    'Beef, barley and mushroom stew',
    _dinner,
    55,
    [
      (_leanBeef, 16),
      (_barley, 0.75),
      (_mushrooms, 4),
      (_carrot, 4),
      (_celery, 2),
      (_onion, 1),
      (_tomatoPaste, 3),
      (_oliveOil, 3),
      (_thyme, 1),
      (_salt, 0.75),
    ],
    [
      'Brown the beef and chopped onion in the oil.',
      'Add the mushrooms, carrots and celery and cook for 5 minutes.',
      'Stir in the tomato paste, thyme, salt, barley and 6 cups of water.',
      'Simmer for 40 minutes, until the barley is tender.',
    ],
    servings: 4,
  ),
  _recipe(
    'tilapia-tacos',
    'Fish tacos with cabbage',
    _main,
    20,
    [
      (_tilapia, 6),
      (_cornTortilla, 3),
      (_cabbage, 1),
      (_avocado, 0.33),
      (_salsa, 2),
      (_lime, 1.5),
      (_oliveOil, 1),
      (_chiliPowder, 1),
    ],
    [
      'Rub the fish with the chili powder and fry it in the oil for 3 minutes on each side.',
      'Toss the shredded cabbage with the lime juice.',
      'Fill the warm tortillas with the flaked fish, cabbage, avocado and salsa.',
    ],
  ),
  _recipe(
    'bulgur-tabbouleh-chicken',
    'Bulgur salad with chicken',
    _lunch,
    30,
    [
      (_bulgur, 0.33),
      (_chickenBreast, 4),
      (_parsley, 0.5),
      (_tomato, 0.75),
      (_cucumber, 1),
      (_lemon, 2),
      (_oliveOil, 2),
      (_salt, 0.125),
    ],
    [
      'Pour two thirds of a cup of boiling water over the bulgur and cover it for 20 minutes.',
      'Fry the chicken in a third of the oil for 6 minutes on each side, until no pink is left, and slice it.',
      'Chop the parsley, tomatoes and cucumber and mix them with the bulgur.',
      'Dress it with the lemon juice, salt and the rest of the oil, and top with the chicken.',
    ],
  ),
  _recipe(
    'egg-fried-rice',
    'Vegetable egg fried rice',
    _main,
    20,
    [
      (_brownRice, 0.33),
      (_egg, 2),
      (_peas, 0.5),
      (_carrot, 1),
      (_scallion, 2),
      (_soySauce, 1),
      (_sesameOil, 1.5),
      (_ginger, 1),
    ],
    [
      'Use rice cooked the day before if you can. Otherwise cook it and let it cool.',
      'Scramble the eggs in a third of the oil and take them out.',
      'Stir-fry the diced carrot, peas and ginger in the rest of the oil for 4 minutes.',
      'Add the rice, soy sauce, eggs and sliced scallions and toss until hot.',
    ],
  ),
  _recipe(
    'black-bean-quinoa-salad',
    'Black bean and corn quinoa salad',
    _main,
    25,
    [
      (_quinoa, 0.33),
      (_blackBeans, 0.75),
      (_corn, 0.5),
      (_redPepper, 0.5),
      (_cilantro, 2),
      (_lime, 2),
      (_oliveOil, 2),
      (_pumpkinSeeds, 1),
      (_salt, 0.125),
    ],
    [
      'Simmer the rinsed quinoa in two thirds of a cup of water for 15 minutes and let it cool.',
      'Mix it with the drained beans, thawed corn and chopped pepper.',
      'Dress it with the lime juice, oil, salt and cilantro, and add the pumpkin seeds.',
    ],
  ),
  _recipe(
    'eggplant-lentil-bake',
    'Eggplant and lentil bake',
    _dinner,
    50,
    [
      (_eggplant, 6),
      (_lentils, 1),
      (_crushedTomatoes, 4),
      (_onion, 1),
      (_garlic, 3),
      (_mozzarella, 6),
      (_oliveOil, 6),
      (_oregano, 2),
      (_salt, 0.5),
    ],
    [
      'Heat the oven to 425°F and roast the cubed eggplant with two thirds of the oil for 20 minutes.',
      'Meanwhile simmer the lentils in 3 cups of water for 20 minutes and drain them.',
      'Soften the onion and garlic in the rest of the oil, and add the tomatoes, oregano and salt.',
      'Mix everything in a dish, top with the mozzarella and bake for 15 minutes.',
    ],
    servings: 4,
  ),
  _recipe(
    'tofu-edamame-bok-choy',
    'Baked tofu with edamame and bok choy',
    _main,
    35,
    [
      (_tofu, 8),
      (_edamame, 0.75),
      (_bokChoy, 3),
      (_mushrooms, 1),
      (_soySauce, 1),
      (_sesameOil, 1),
      (_garlic, 1),
      (_ginger, 1),
      (_scallion, 1),
    ],
    [
      'Heat the oven to 425°F. Press the tofu dry, slice it and bake it for 25 minutes.',
      'Fry the mushrooms in the oil for 4 minutes, then add the garlic and ginger.',
      'Add the bok choy, edamame and soy sauce and cook for 4 minutes.',
      'Serve the tofu on the vegetables with the sliced scallion.',
    ],
  ),
  _recipe(
    'tempeh-broccoli-lentils',
    'Tempeh with lentils and broccoli',
    _main,
    30,
    [
      (_tempeh, 0.6),
      (_lentils, 0.25),
      (_broccoli, 2),
      (_tomato, 0.5),
      (_oliveOil, 1),
      (_lemon, 1.5),
      (_garlic, 1),
      (_paprika, 0.5),
      (_salt, 0.125),
    ],
    [
      'Simmer the lentils in a cup of water for 20 minutes and drain them.',
      'Slice the tempeh and fry it in the oil with the paprika until golden.',
      'Steam the broccoli for 5 minutes.',
      'Toss everything with the tomatoes, lemon juice, chopped garlic and salt.',
    ],
  ),

  // Snacks.
  _recipe(
    'apple-almond-butter',
    'Apple with almond butter',
    _snack,
    3,
    [(_apple, 1), (_almondButter, 1.5)],
    ['Slice the apple.', 'Dip the slices in the almond butter.'],
  ),
  _recipe(
    'hummus-vegetables',
    'Hummus with vegetables',
    _snack,
    5,
    [(_hummus, 4), (_carrot, 1), (_redPepper, 0.5), (_cucumber, 0.5)],
    ['Cut the vegetables into sticks.', 'Dip them in the hummus.'],
  ),
  _recipe(
    'edamame-snack',
    'Warm edamame',
    _snack,
    6,
    [(_edamame, 1), (_salt, 0.125)],
    ['Boil or microwave the edamame for 5 minutes.', 'Sprinkle with the salt.'],
  ),
  _recipe(
    'berry-protein-smoothie',
    'Berry and yogurt smoothie',
    _snack,
    5,
    [(_greekYogurt, 0.75), (_milk, 0.5), (_strawberries, 1), (_banana, 0.5)],
    ['Put everything in a blender.', 'Blend until smooth.'],
  ),
  _recipe(
    'green-mango-smoothie',
    'Green mango smoothie',
    _snack,
    5,
    [(_soyMilk, 1), (_mango, 0.75), (_spinach, 1), (_flax, 1)],
    ['Put everything in a blender.', 'Blend until smooth.'],
  ),
  _recipe(
    'pumpkin-seed-trail-mix',
    'Pumpkin seed and raisin mix',
    _snack,
    2,
    [(_pumpkinSeeds, 2), (_sunflowerSeeds, 1), (_raisins, 2)],
    ['Mix everything.', 'Make a larger batch and keep it in a jar.'],
  ),
  _recipe(
    'cottage-cheese-pineapple',
    'Cottage cheese with pineapple',
    _snack,
    3,
    [(_cottageCheese, 0.75), (_pineapple, 0.5)],
    ['Spoon the cottage cheese into a bowl.', 'Top with the pineapple.'],
  ),
  _recipe(
    'boiled-eggs-tomato',
    'Boiled eggs and tomatoes',
    _snack,
    12,
    [(_egg, 2), (_tomato, 0.5)],
    [
      'Boil the eggs for 9 minutes and cool them in cold water.',
      'Peel them and eat them with the tomatoes.',
    ],
  ),
  _recipe(
    'orange-pistachios',
    'Orange and pistachios',
    _snack,
    3,
    [(_orange, 1), (_pistachios, 1)],
    ['Peel the orange.', 'Eat it with the pistachios.'],
  ),
  _recipe(
    'roasted-chickpeas',
    'Crispy roasted chickpeas',
    _snack,
    35,
    [(_chickpeas, 1.5), (_oliveOil, 3), (_paprika, 1), (_salt, 0.25)],
    [
      'Heat the oven to 425°F and dry the drained chickpeas well.',
      'Toss them with the oil, paprika and salt.',
      'Roast for 30 minutes, shaking the tray once, until crisp.',
    ],
    servings: 3,
  ),
  _recipe(
    'tuna-cucumber-bites',
    'Tuna on cucumber slices',
    _snack,
    7,
    [(_tuna, 3), (_greekYogurt, 0.125), (_cucumber, 1), (_lemon, 1)],
    [
      'Mash the drained tuna with the yogurt and lemon juice.',
      'Spoon it onto thick slices of cucumber.',
    ],
  ),
  _recipe(
    'kiwi-sunflower-yogurt',
    'Yogurt with kiwi and sunflower seeds',
    _snack,
    4,
    [(_greekYogurt, 0.75), (_kiwi, 2), (_sunflowerSeeds, 1)],
    ['Peel and slice the kiwis over the yogurt.', 'Sprinkle with the seeds.'],
  ),
];

const _morning = [MealSlot.breakfast];
const _lunch = [MealSlot.lunch];
const _dinner = [MealSlot.dinner];
const _main = [MealSlot.lunch, MealSlot.dinner];
const _snack = [MealSlot.snack];

Recipe _recipe(
  String id,
  String name,
  List<MealSlot> slots,
  int minutes,
  List<(_Stock, double)> parts,
  List<String> steps, {
  int servings = 1,
}) {
  bool all(bool Function(_Diet d) fits) => parts.every((p) => fits(p.$1.diet));
  return Recipe(
    id: id,
    name: name,
    slots: slots,
    minutes: minutes,
    servings: servings,
    ingredients: [
      for (final (s, amount) in parts)
        Ingredient(
          s.name,
          amount,
          s.unit,
          double.parse((amount * s.grams).toStringAsFixed(1)),
          s.aisle,
          food: s.food,
        ),
    ],
    steps: steps,
    vegetarian: all((d) => d != _Diet.animal),
    vegan: all((d) => d == _Diet.plant),
    halal: true,
    allergens: {for (final (s, _) in parts) ...s.allergens}.toList()..sort(),
  );
}

enum _Diet {
  plant,

  /// Eggs, dairy and honey.
  vegetarian,

  /// Meat and fish. Nothing here is pork.
  animal,
}

/// Something to buy, and what one of its [unit] weighs. The weights are from
/// the portions USDA lists for the same food.
class _Stock {
  const _Stock(
    this.food,
    this.name,
    this.unit,
    this.grams,
    this.aisle, {
    this.diet = _Diet.plant,
    this.allergens = const [],
  });
  final int food;
  final String name;
  final String unit;
  final double grams;
  final Aisle aisle;
  final _Diet diet;
  final List<String> allergens;
}

const _produce = Aisle.produce, _pantry = Aisle.pantry;

// Fruit and vegetables.
const _blueberries = _Stock(171711, 'Blueberries', 'cup', 148, _produce);
const _strawberries = _Stock(167762, 'Strawberries', 'cup', 144, _produce);
const _banana = _Stock(173944, 'Banana', '', 118, _produce);
const _apple = _Stock(168202, 'Apple', '', 169, _produce);
const _pear = _Stock(169118, 'Pear', '', 178, _produce);
const _orange = _Stock(169097, 'Orange', '', 131, _produce);
const _kiwi = _Stock(168153, 'Kiwi', '', 69, _produce);
const _mango = _Stock(169910, 'Mango, cubed', 'cup', 165, _produce);
const _pineapple = _Stock(169124, 'Pineapple, cubed', 'cup', 165, _produce);
const _lemon = _Stock(167747, 'Lemon juice', 'tbsp', 15.25, _produce);
const _lime = _Stock(168156, 'Lime juice', 'tbsp', 15.4, _produce);
const _avocado = _Stock(171706, 'Avocado', '', 136, _produce);
const _spinach = _Stock(168462, 'Spinach', 'cup', 30, _produce);
const _kale = _Stock(168421, 'Kale, chopped', 'cup', 21, _produce);
const _romaine = _Stock(169247, 'Romaine lettuce', 'cup', 47, _produce);
const _tomato = _Stock(170457, 'Cherry tomatoes', 'cup', 149, _produce);
const _onion = _Stock(170000, 'Onion', '', 110, _produce);
const _scallion = _Stock(170005, 'Scallions', '', 15, _produce);
const _garlic = _Stock(169230, 'Garlic', 'clove', 3, _produce);
const _ginger = _Stock(169231, 'Fresh ginger', 'tsp', 2, _produce);
const _redPepper = _Stock(170108, 'Red bell pepper', '', 119, _produce);
const _broccoli = _Stock(170379, 'Broccoli, chopped', 'cup', 91, _produce);
const _carrot = _Stock(170393, 'Carrot', '', 61, _produce);
const _celery = _Stock(169988, 'Celery', 'stalk', 40, _produce);
const _cucumber = _Stock(168409, 'Cucumber, sliced', 'cup', 104, _produce);
const _zucchini = _Stock(169291, 'Zucchini, chopped', 'cup', 124, _produce);
const _eggplant = _Stock(169228, 'Eggplant, cubed', 'cup', 82, _produce);
const _mushrooms = _Stock(169251, 'Mushrooms, sliced', 'cup', 70, _produce);
const _greenBeans = _Stock(169961, 'Green beans', 'cup', 100, _produce);
const _asparagus = _Stock(168389, 'Asparagus', 'cup', 134, _produce);
const _cabbage = _Stock(169975, 'Cabbage, shredded', 'cup', 70, _produce);
const _redCabbage = _Stock(
  169977,
  'Red cabbage, shredded',
  'cup',
  70,
  _produce,
);
const _bokChoy = _Stock(170390, 'Bok choy, shredded', 'cup', 70, _produce);
const _sweetPotato = _Stock(
  168482,
  'Sweet potato, cubed',
  'cup',
  133,
  _produce,
);
const _potato = _Stock(170026, 'Potatoes, diced', 'cup', 150, _produce);
const _parsley = _Stock(170416, 'Parsley, chopped', 'cup', 60, _produce);
const _cilantro = _Stock(169997, 'Cilantro, chopped', 'tbsp', 1, _produce);

// Meat, fish and tofu.
const _chickenBreast = _Stock(
  171077,
  'Chicken breast, skinless',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
);
const _chickenThigh = _Stock(
  173627,
  'Chicken thighs, skinless',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
);
const _turkey = _Stock(
  172850,
  'Ground turkey, 93% lean',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
);
const _leanBeef = _Stock(
  173110,
  'Ground beef, 93% lean',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
);
const _sirloin = _Stock(
  174763,
  'Sirloin steak, trimmed',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
);
const _salmon = _Stock(
  175167,
  'Salmon fillet',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
  allergens: ['fish'],
);
const _cod = _Stock(
  171955,
  'Cod fillet',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
  allergens: ['fish'],
);
const _tilapia = _Stock(
  175176,
  'Tilapia fillet',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
  allergens: ['fish'],
);
const _shrimp = _Stock(
  174210,
  'Shrimp, peeled',
  'oz',
  28.35,
  Aisle.protein, //
  diet: _Diet.animal,
  allergens: ['shellfish'],
);
const _tofu = _Stock(
  172448,
  'Firm tofu',
  'oz',
  28.35,
  Aisle.protein, //
  allergens: ['soy'],
);
const _tempeh = _Stock(
  174272,
  'Tempeh',
  'cup',
  166,
  Aisle.protein, //
  allergens: ['soy'],
);

// Dairy and eggs.
const _egg = _Stock(
  171287,
  'Eggs',
  '',
  50,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['egg'],
);
const _eggWhite = _Stock(
  172183,
  'Egg whites',
  '',
  33,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['egg'],
);
const _milk = _Stock(
  171267,
  'Milk, 2%',
  'cup',
  244,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['milk'],
);
const _greekYogurt = _Stock(
  170894,
  'Greek yogurt, plain nonfat',
  'cup',
  245,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['milk'],
);
const _cottageCheese = _Stock(
  172182,
  'Cottage cheese, 2%',
  'cup',
  226,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['milk'],
);
const _feta = _Stock(
  173420,
  'Feta',
  'oz',
  28.35,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['milk'],
);
const _mozzarella = _Stock(
  170847,
  'Mozzarella, part skim',
  'oz',
  28.35,
  Aisle.dairy, //
  diet: _Diet.vegetarian,
  allergens: ['milk'],
);
const _soyMilk = _Stock(
  2705405,
  'Soy milk, unsweetened and fortified',
  'cup',
  243,
  Aisle.dairy, //
  allergens: ['soy'],
);
const _hummus = _Stock(
  174289,
  'Hummus',
  'tbsp',
  15,
  Aisle.dairy, //
  allergens: ['sesame'],
);

// Bread, grains and pasta.
const _oats = _Stock(173904, 'Rolled oats', 'cup', 81, Aisle.grains);
const _brownRice = _Stock(169703, 'Brown rice, dry', 'cup', 185, Aisle.grains);
const _quinoa = _Stock(168874, 'Quinoa, dry', 'cup', 170, Aisle.grains);
const _barley = _Stock(170284, 'Pearl barley, dry', 'cup', 200, Aisle.grains);
const _riceNoodles = _Stock(
  169742,
  'Rice noodles, dry',
  'oz',
  28.35,
  Aisle.grains, //
);
const _cornTortilla = _Stock(175036, 'Corn tortillas', '', 24, Aisle.grains);
const _bulgur = _Stock(
  170688,
  'Bulgur, dry',
  'cup',
  140,
  Aisle.grains, //
  allergens: ['wheat'],
);
const _couscous = _Stock(
  169699,
  'Couscous, dry',
  'cup',
  173,
  Aisle.grains, //
  allergens: ['wheat'],
);
const _pasta = _Stock(
  169738,
  'Whole-wheat pasta, dry',
  'oz',
  28.35,
  Aisle.grains, //
  allergens: ['wheat'],
);
const _bread = _Stock(
  172688,
  'Whole-wheat bread',
  'slice',
  32,
  Aisle.grains, //
  allergens: ['wheat'],
);
const _pita = _Stock(
  174916,
  'Whole-wheat pita',
  '',
  64,
  Aisle.grains, //
  allergens: ['wheat'],
);
const _wheatTortilla = _Stock(
  174081,
  'Whole-wheat tortillas',
  '',
  41,
  Aisle.grains, //
  allergens: ['wheat'],
);

// Cans, nuts and oils.
const _blackBeans = _Stock(
  175238,
  'Black beans, canned, low sodium',
  'cup',
  240,
  _pantry, //
);
const _kidneyBeans = _Stock(
  175245,
  'Kidney beans, canned, low sodium',
  'cup',
  256,
  _pantry, //
);
const _whiteBeans = _Stock(175204, 'White beans, canned', 'cup', 262, _pantry);
const _chickpeas = _Stock(
  173801,
  'Chickpeas, canned, rinsed',
  'cup',
  152,
  _pantry, //
);
const _lentils = _Stock(172420, 'Lentils, dry', 'cup', 192, _pantry);
const _redLentils = _Stock(174284, 'Red lentils, dry', 'cup', 192, _pantry);
const _crushedTomatoes = _Stock(
  170501,
  'Crushed tomatoes, canned',
  'cup',
  242,
  _pantry, //
);
const _tomatoPaste = _Stock(170459, 'Tomato paste', 'tbsp', 16, _pantry);
const _coconutMilk = _Stock(
  2707568,
  'Coconut milk, canned',
  'tbsp',
  15,
  _pantry, //
);
const _tuna = _Stock(
  173709,
  'Light tuna, canned in water',
  'oz',
  28.35,
  _pantry, //
  diet: _Diet.animal,
  allergens: ['fish'],
);
const _olives = _Stock(169094, 'Black olives, sliced', 'oz', 28.35, _pantry);
const _oliveOil = _Stock(171413, 'Olive oil', 'tsp', 4.5, _pantry);
const _sesameOil = _Stock(
  171016,
  'Sesame oil',
  'tsp',
  4.5,
  _pantry, //
  allergens: ['sesame'],
);
const _peanutButter = _Stock(
  172470,
  'Peanut butter, unsalted',
  'tbsp',
  16,
  _pantry, //
  allergens: ['peanuts'],
);
const _almondButter = _Stock(
  168588,
  'Almond butter, unsalted',
  'tbsp',
  16,
  _pantry, //
  allergens: ['tree_nuts'],
);
const _almonds = _Stock(
  170567,
  'Almonds, sliced',
  'tbsp',
  5.75,
  _pantry, //
  allergens: ['tree_nuts'],
);
const _walnuts = _Stock(
  170187,
  'Walnuts, chopped',
  'tbsp',
  7.3,
  _pantry, //
  allergens: ['tree_nuts'],
);
const _pistachios = _Stock(
  170184,
  'Pistachios, shelled',
  'oz',
  28.35,
  _pantry, //
  allergens: ['tree_nuts'],
);
const _pumpkinSeeds = _Stock(170556, 'Pumpkin seeds', 'tbsp', 8, _pantry);
const _sunflowerSeeds = _Stock(
  170562,
  'Sunflower seeds',
  'tbsp',
  8.75,
  _pantry, //
);
const _chia = _Stock(2707590, 'Chia seeds', 'tbsp', 12, _pantry);
const _flax = _Stock(169414, 'Ground flaxseed', 'tbsp', 7, _pantry);
const _raisins = _Stock(168165, 'Raisins', 'tbsp', 9, _pantry);
const _maple = _Stock(169661, 'Maple syrup', 'tbsp', 20, _pantry);
const _honey = _Stock(
  169640,
  'Honey',
  'tsp',
  7,
  _pantry, //
  diet: _Diet.vegetarian,
);

// Frozen.
const _raspberries = _Stock(
  2709282,
  'Raspberries, frozen',
  'cup',
  140,
  Aisle.frozen, //
);
const _peas = _Stock(170016, 'Green peas, frozen', 'cup', 134, Aisle.frozen);
const _corn = _Stock(168544, 'Sweet corn, frozen', 'cup', 165, Aisle.frozen);
const _edamame = _Stock(
  168411,
  'Edamame, shelled, frozen',
  'cup',
  155,
  Aisle.frozen, //
  allergens: ['soy'],
);

// Herbs, spices and sauces.
const _salsa = _Stock(174524, 'Salsa', 'tbsp', 18, Aisle.spices);
const _soySauce = _Stock(
  172473,
  'Soy sauce, low sodium',
  'tbsp',
  14.2,
  Aisle.spices, //
  allergens: ['soy', 'wheat'],
);
const _salt = _Stock(173468, 'Salt', 'tsp', 6, Aisle.spices);
const _cinnamon = _Stock(171320, 'Ground cinnamon', 'tsp', 2.6, Aisle.spices);
const _cumin = _Stock(170923, 'Ground cumin', 'tsp', 2.1, Aisle.spices);
const _curry = _Stock(170924, 'Curry powder', 'tsp', 2, Aisle.spices);
const _chiliPowder = _Stock(171319, 'Chili powder', 'tsp', 2.7, Aisle.spices);
const _paprika = _Stock(171329, 'Paprika', 'tsp', 2.3, Aisle.spices);
const _turmeric = _Stock(172231, 'Ground turmeric', 'tsp', 3, Aisle.spices);
const _oregano = _Stock(171328, 'Dried oregano', 'tsp', 1, Aisle.spices);
const _thyme = _Stock(170938, 'Dried thyme', 'tsp', 1, Aisle.spices);
