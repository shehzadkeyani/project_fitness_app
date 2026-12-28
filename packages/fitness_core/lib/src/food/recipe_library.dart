import 'built_in_recipes.dart';
import 'recipe.dart';
import 'recipe_nutrition.g.dart';

/// What ships inside the app, so that it works before the first sync.
final builtInRecipes = <String, Recipe>{
  for (final r in writtenRecipes)
    r.id: r.withNutrition(recipeNutrition[r.id] ?? const {}),
};

Map<String, Recipe> _library = builtInRecipes;
Set<String> _hidden = const {};

/// Every known recipe, with published changes. It includes hidden ones, so
/// meals that were planned earlier keep their names.
Map<String, Recipe> get recipeLibrary => _library;

/// Recipes that new meal plans may use.
Iterable<Recipe> get openRecipes =>
    _library.values.where((r) => !_hidden.contains(r.id));

/// Puts published recipes in place of, or next to, what is built in. Calling
/// it again replaces the earlier call.
void publishRecipes(Iterable<Recipe> changed, {Set<String> hidden = const {}}) {
  _library = {...builtInRecipes, for (final r in changed) r.id: r};
  _hidden = hidden;
}
