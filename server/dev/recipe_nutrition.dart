import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_core/src/food/built_in_recipes.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

/// Works out the nutrition of the built-in recipes from the USDA data in the
/// database, and writes it into fitness_core. Run it after changing a recipe:
///
///   dart run dev/recipe_nutrition.dart
Future<void> main() async {
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final pool = Pool<void>.withEndpoints([
    endpoint,
  ], settings: PoolSettings(sslMode: sslModeFor(endpoint)));
  final wanted = {
    for (final r in writtenRecipes)
      for (final i in r.ingredients) i.food!,
  };
  final foods = {
    for (final f in await FoodStore(pool).byIds(wanted))
      int.parse(f.ref.substring(5)): f.amounts,
  };
  await pool.close();
  final missing = wanted.difference(foods.keys.toSet());
  if (missing.isNotEmpty) {
    stderr.writeln('Not in the food data: ${missing.join(', ')}');
    exit(1);
  }
  final out = StringBuffer()
    ..writeln('// Written by server/dev/recipe_nutrition.dart. Do not edit.')
    ..writeln("import 'nutrients.dart';")
    ..writeln()
    ..writeln('/// For one serving, by recipe id.')
    ..writeln('const recipeNutrition = <String, Amounts>{');
  for (final r in writtenRecipes) {
    final n = nutritionOf(r, foods);
    out.writeln("'${r.id}': {");
    n.forEach((key, value) => out.writeln("'$key': $value,"));
    out.writeln('},');
    stdout.writeln(
      '${r.id.padRight(34)} ${n['calories']!.round()} kcal '
      '${n['protein']!.round()} g protein  Na ${n['sodium']?.round()}  '
      '${r.vegan
          ? 'vegan'
          : r.vegetarian
          ? 'vegetarian'
          : '-'}  ${r.allergens.join(' ')}  '
      'unknown: ${[for (final x in Nutrient.values)
        if (!n.containsKey(x.key)) x.key].join(' ')}',
    );
  }
  out.writeln('};');
  final file = File(
    '../packages/fitness_core/lib/src/food/recipe_nutrition.g.dart',
  );
  await file.writeAsString('$out');
  await Process.run('dart', ['format', file.path], runInShell: true);
}
