import 'recipe.dart';

/// The nine major food allergens in US law.
const allergens = {
  'milk': 'Milk',
  'egg': 'Eggs',
  'fish': 'Fish',
  'shellfish': 'Shellfish',
  'tree_nuts': 'Tree nuts',
  'peanuts': 'Peanuts',
  'wheat': 'Wheat',
  'soy': 'Soy',
  'sesame': 'Sesame',
};

/// What meals must leave out. Kept on the device, and sent only to make a
/// meal plan. The server never stores it.
class FoodLimits {
  const FoodLimits({this.allergies = const {}, this.avoid = const []});

  /// From [allergens].
  final Set<String> allergies;

  /// Words such as "mushroom", in small letters.
  final List<String> avoid;

  static const maxAvoid = 30;

  /// Splits what a person typed, such as "Mushrooms, blue cheese".
  static List<String> parseAvoid(String text) => {
    for (final part in text.toLowerCase().split(RegExp('[,;\n]')))
      if (part.trim().isNotEmpty) part.trim(),
  }.take(maxAvoid).toList();

  /// Returns null when [json] is not a valid answer.
  static FoodLimits? fromJson(Object? json) {
    if (json is! Map) return null;
    final allergies = json['allergies'], avoid = json['avoid'];
    if (allergies is! List || avoid is! List) return null;
    if (!allergies.every(allergens.containsKey)) return null;
    if (avoid.length > maxAvoid ||
        avoid.any((a) => a is! String || a.trim().isEmpty || a.length > 60)) {
      return null;
    }
    return FoodLimits(
      allergies: allergies.cast<String>().toSet(),
      avoid: avoid.cast<String>().toList(),
    );
  }

  Map<String, Object?> toJson() => {
    'allergies': allergies.toList()..sort(),
    'avoid': avoid,
  };

  bool allows(Recipe r) =>
      !r.allergens.any(allergies.contains) &&
      !avoid.any((word) => _names(word, r));

  static bool _names(String word, Recipe r) {
    // "Mushrooms" also finds "mushroom", and "berries" finds "berry".
    final stem = word.endsWith('ies') && word.length > 4
        ? word.substring(0, word.length - 3)
        : word.endsWith('oes')
        ? word.substring(0, word.length - 2)
        : word.endsWith('s') && word.length > 3
        ? word.substring(0, word.length - 1)
        : word;
    final starts = RegExp('(^|[^a-z])${RegExp.escape(stem)}');
    return starts.hasMatch(r.name.toLowerCase()) ||
        r.ingredients.any((i) => starts.hasMatch(i.name.toLowerCase()));
  }
}

/// Whether [r] fits the way someone eats. "Other" is not known to us, so it
/// relies on the foods they asked to avoid.
bool fitsDiet(Recipe r, String? dietType) => switch (dietType) {
  'vegetarian' => r.vegetarian,
  'vegan' => r.vegan,
  'halal' => r.halal,
  _ => true,
};
