import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart';

/// Looks foods up in our copy of the USDA data. Nothing here is personal, and
/// what someone searched for is never kept.
class FoodStore {
  FoodStore(this._pool);
  final Pool<void> _pool;

  static const _columns =
      'id, source, name, brand, barcode, ingredients, liquid, portions, '
      'amounts::float8[] as amounts';

  Future<List<Food>> _foods(String sql, Map<String, Object?> values) =>
      _pool.runTx((tx) async {
        await tx.execute('set local role fitness_api');
        // The word index is always better here. Reading the whole table means
        // splitting every name into words again.
        await tx.execute('set local enable_seqscan = off');
        final rows = await tx.execute(Sql.named(sql), parameters: values);
        return [for (final r in rows) _food(r.toColumnMap())];
      });

  /// Plain foods first, then packaged ones. Every word has to match, and the
  /// last may be unfinished, because people see results while typing.
  Future<List<Food>> search(String text, {int limit = 40}) async {
    final words = RegExp(
      r"[\p{L}\p{N}]+",
      unicode: true,
    ).allMatches(text.toLowerCase()).map((m) => m[0]!).take(8).toList();
    if (words.isEmpty || words.join().length < 2) return const [];
    final query = [for (final w in words) w == words.last ? '$w:*' : w]
        .join(' & ');
    // "chicken breasts" also starts "Chicken, breast, raw".
    final phrase = [
      for (final w in words)
        w.length > 3 && w.endsWith('s') ? w.substring(0, w.length - 1) : w,
    ].join('(e?s)?,? ');
    final values = {
      'q': query,
      'head': '^$phrase(e?s)?(,|\$)',
      'start': '^$phrase',
      'n': limit ~/ 2,
    };
    // The food itself before dishes with it in the name, its plain form before
    // others, and short names, which are the most general foods, before long.
    final common = _foods(
      'select $_columns from food.foods '
      "where source <> 'branded' "
      "and to_tsvector('english', name) @@ to_tsquery('english', @q) "
      'order by (name ~* @head) desc, (name ~* @start) desc, '
      "(name ~* '\\m(raw|nfs|plain|cooked|boiled|brewed|whole)\\M') desc, "
      "(source = 'sr_legacy')::int, length(name), id limit @n",
      values,
    );
    // A word such as "chocolate" is in tens of thousands of products, so only
    // the first few thousand found are put in order.
    final brands = _foods(
      'with found as (select * from food.foods '
      "where source = 'branded' "
      "and to_tsvector('english', name || ' ' || coalesce(brand, '')) "
      "@@ to_tsquery('english', @q) limit 3000) "
      'select $_columns from found '
      'order by (name ~* @head) desc, (name ~* @start) desc, '
      'length(name), id desc limit @n',
      values,
    );
    return [...await common, ...await brands];
  }

  Future<Food?> byBarcode(String code) async => (await _foods(
    'select $_columns from food.foods where barcode = @code limit 1',
    {'code': code},
  )).firstOrNull;

  Future<List<Food>> byIds(Iterable<int> ids) => _foods(
    'select $_columns from food.foods where id = any(@ids)',
    {'ids': TypedValue(Type.bigIntegerArray, ids.toList())},
  );

  static Food _food(Map<String, dynamic> row) {
    final unit = row['liquid'] as bool ? 'ml' : 'g';
    return Food(
      ref: 'usda:${row['id']}',
      name: row['name'] as String,
      brand: row['brand'] as String?,
      barcode: row['barcode'] as String?,
      ingredients: row['ingredients'] as String?,
      amounts: storedAmounts(row['amounts'] as List),
      portions: [
        for (final p in row['portions'] as List)
          Portion(
            (p as List)[0] as String,
            (p[1] as num) / 100,
            grams: (p[1] as num).toDouble(),
          ),
        Portion(unit, 0.01, grams: 1),
      ],
    );
  }
}

/// Reads what the import stored for one food, in 100 g.
Amounts storedAmounts(List<Object?> stored) => {
  for (final n in Nutrient.values)
    // A newer server can know nutrients that this data does not have.
    if (n.index < stored.length && stored[n.index] != null)
      n.key: tidy((stored[n.index]! as num).toDouble()),
};
