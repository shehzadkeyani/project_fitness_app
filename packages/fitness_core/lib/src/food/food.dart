import '../ids.dart';
import 'nutrients.dart';

enum MealSlot {
  breakfast('breakfast', 'Breakfast'),
  lunch('lunch', 'Lunch'),
  dinner('dinner', 'Dinner'),
  snack('snack', 'Snack');

  const MealSlot(this.wire, this.label);
  final String wire;
  final String label;

  static MealSlot? fromWire(Object? value) =>
      values.where((s) => s.wire == value).firstOrNull;
}

/// A way to measure a food, such as "1 cup" or "g".
class Portion {
  const Portion(this.label, this.share, {this.grams});
  final String label;

  /// How much of [Food.amounts] one of these holds.
  final double share;
  final double? grams;

  Map<String, Object?> toJson() => {
    'label': label,
    'share': share,
    'grams': grams,
  };
}

/// Something that can be logged: from the USDA data, added by hand, or made
/// from a recipe.
class Food {
  const Food({
    required this.ref,
    required this.name,
    required this.amounts,
    required this.portions,
    this.brand,
    this.barcode,
    this.ingredients,
  });

  /// Where it comes from: `usda:171077`, `custom:<id>` or `recipe:<id>`.
  final String ref;
  final String name;
  final String? brand;
  final String? barcode;

  /// The maker's own list, for packaged foods.
  final String? ingredients;

  /// What one basis of the food holds: 100 g for USDA foods, otherwise one
  /// serving.
  final Amounts amounts;

  /// Never empty. The first is the one offered.
  final List<Portion> portions;

  Map<String, Object?> toJson() => {
    'ref': ref,
    'name': name,
    'brand': brand,
    'barcode': barcode,
    'ingredients': ingredients,
    'amounts': amounts,
    'portions': [for (final p in portions) p.toJson()],
  };

  factory Food.fromJson(Map<String, Object?> json) => Food(
    ref: json['ref']! as String,
    name: json['name']! as String,
    brand: json['brand'] as String?,
    barcode: json['barcode'] as String?,
    ingredients: json['ingredients'] as String?,
    amounts: amountsFrom(json['amounts'])!,
    portions: [
      for (final p in json['portions']! as List)
        Portion(
          (p as Map)['label']! as String,
          (p['share']! as num).toDouble(),
          grams: (p['grams'] as num?)?.toDouble(),
        ),
    ],
  );
}

/// How much of the USDA data a server has.
enum FoodListState {
  empty('empty'),

  /// Without packaged foods and their barcodes.
  plainOnly('plain_only'),
  all('all');

  const FoodListState(this.wire);
  final String wire;

  /// Servers from before this was sent say nothing.
  static FoodListState fromWire(Object? value) =>
      values.where((s) => s.wire == value).firstOrNull ?? all;
}

final _refPattern = RegExp(r'^(usda:\d{1,12}|recipe:[a-z0-9-]{1,60})$');

bool isFoodRef(String ref) =>
    _refPattern.hasMatch(ref) ||
    (ref.startsWith('custom:') && isUuid(ref.substring(7)));

final _digits = RegExp(r'^\d+$');

/// One 14-digit form for every kind of retail barcode, so the 12-digit and
/// 13-digit spellings of a code match. Null when [code] is not one.
String? normalBarcode(String code) {
  final clean = code.replaceAll(RegExp(r'[\s-]'), '');
  if (!_digits.hasMatch(clean)) return null;
  if (!const {8, 12, 13, 14}.contains(clean.length)) return null;
  final full = clean.padLeft(14, '0');
  return _checkDigitFits(full) && int.parse(full) != 0 ? full : null;
}

bool _checkDigitFits(String code) {
  var sum = 0;
  for (var i = 0; i < 13; i++) {
    sum += int.parse(code[i]) * (i.isEven ? 3 : 1);
  }
  return (10 - sum % 10) % 10 == int.parse(code[13]);
}

/// The full 12-digit form of an 8-digit UPC-E code, which phone cameras
/// report as it is printed. Null when [code] is not one.
String? expandUpcE(String code) {
  if (code.length != 8 || !_digits.hasMatch(code)) return null;
  final system = code[0], d = code.substring(1, 7), check = code[7];
  if (system != '0' && system != '1') return null;
  final body = switch (d[5]) {
    '0' || '1' || '2' => '${d.substring(0, 2)}${d[5]}0000${d.substring(2, 5)}',
    '3' => '${d.substring(0, 3)}00000${d.substring(3, 5)}',
    '4' => '${d.substring(0, 4)}00000${d[4]}',
    _ => '${d.substring(0, 5)}0000${d[5]}',
  };
  final full = '$system$body$check';
  return normalBarcode(full) == null ? null : full;
}

/// The barcode for digits that someone typed. Eight digits that start with 0
/// or 1 are read as UPC-E first, which is what small US packages carry.
String? typedBarcode(String digits) {
  final clean = digits.replaceAll(RegExp(r'[\s-]'), '');
  return normalBarcode(expandUpcE(clean) ?? clean);
}
