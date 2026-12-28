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

  /// How much of the food data an import has put here.
  Future<FoodListState> state() => _pool.runTx((tx) async {
    await tx.execute('set local role fitness_api');
    final row = (await tx.execute(
      'select exists (select 1 from food.foods), '
      'exists (select 1 from food.foods where barcode is not null)',
    )).single;
    return row[1] as bool
        ? FoodListState.all
        : row[0] as bool
        ? FoodListState.plainOnly
        : FoodListState.empty;
  });

  /// USDA has its own words for these. "Boiled chicken" is stewed there.
  static const _sameMeaning = [
    {'boiled', 'stewed', 'poached', 'simmered', 'steamed'},
    {'grilled', 'broiled', 'barbecued'},
    {'roasted', 'baked'},
    {'fried', 'sauteed'},
    {'skinless', 'boneless'},
  ];

  /// Forms that people mean only when they say so.
  static const _special = [
    'dried',
    'dehydrated',
    'powder',
    'powdered',
    'frozen',
    'canned',
    'pasteurized',
    'babyfood',
    'substitute',
    'imitation',
    'skin eaten',
    'with sauce',
    'coated',
    'puerto rican style',
  ];

  /// Plain foods first, then packaged ones. Every word has to match, and the
  /// last may be unfinished, because people see results while typing. When
  /// nothing has every word, plain foods with most of them come instead.
  Future<List<Food>> search(String text, {int limit = 40}) async {
    final words = RegExp(
      r"[\p{L}\p{N}]+",
      unicode: true,
    ).allMatches(text.toLowerCase()).map((m) => m[0]!).take(8).toList();
    if (words.isEmpty || words.join().length < 2) return const [];
    String term(String w) {
      final same = _sameMeaning.where((s) => s.contains(w)).firstOrNull;
      if (same != null) return '(${same.join(' | ')})';
      return w == words.last ? '$w:*' : w;
    }

    // "chicken breasts" also starts "Chicken, breast, raw", and "boiled eggs"
    // is about eggs.
    final things = [
      for (final w in words)
        if (!_sameMeaning.any((s) => s.contains(w))) w,
    ];
    final stems = [
      for (final w in things.isEmpty ? words : things)
        w.length > 3 && w.endsWith('s') ? w.substring(0, w.length - 1) : w,
    ];
    // USDA writes "Oil, olive" and "Rice, brown".
    final phrase = [
      stems,
      if (stems.length > 1) [stems.last, ...stems.take(stems.length - 1)],
    ].map((s) => s.join('(e?s)?,? ')).join('|');
    final values = {
      'q': words.map(term).join(' & '),
      'head': '^((nuts|seeds|fish|cheese|beans), )?($phrase)(e?s)?(,|\$)',
      'start': '^($phrase)',
      'special':
          '\\m(${[for (final s in _special)
            if (!words.any(s.contains)) s].join('|')})\\M',
      'n': limit,
    };
    // The food itself before dishes with it in the name, its plain form before
    // others, those with everyday portions before those in grams only, and
    // short names, which are the most general foods, before long.
    const order =
        'order by (name ~* @head) desc, (name ~* @start) desc, '
        '(name ~* @special), '
        "(name ~* '\\m(raw|nfs|plain|cooked|boiled|brewed|whole)\\M') desc, "
        "(portions = '[]'), (source = 'sr_legacy')::int, length(name), id "
        'limit @n';
    final common = _foods(
      'select $_columns from food.foods '
      "where source <> 'branded' "
      "and to_tsvector('english', name) @@ to_tsquery('english', @q) $order",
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
      {...values}..remove('special'),
    );
    final found = [
      ..._different(await common).take(limit ~/ 2),
      ..._different(await brands).take(limit ~/ 2),
    ];
    if (found.isNotEmpty || words.length < 2) return found;

    final terms = words.map(term).toList();
    return _different(
      await _foods(
        'with found as (select *, '
        "(select count(*) from unnest(@terms) t where to_tsvector('english', name) "
        "@@ to_tsquery('english', t)) as hits from food.foods "
        "where source <> 'branded' "
        "and to_tsvector('english', name) @@ to_tsquery('english', @q)) "
        'select $_columns from found where hits * 2 > @words '
        '${order.replaceFirst('order by ', 'order by hits desc, ')}',
        {
          ...values,
          'q': terms.join(' | '),
          'terms': TypedValue(Type.textArray, terms),
          'words': words.length,
        },
      ),
    ).take(limit ~/ 2).toList();
  }

  /// The data has some foods from more than one study: "Bananas, raw" and
  /// "Banana, raw". The first of each stays.
  static List<Food> _different(List<Food> foods) {
    final seen = <String>{};
    return [
      for (final f in foods)
        if (seen.add(
          '${f.name} ${f.brand ?? ''}'
              .toLowerCase()
              .replaceAll(RegExp(r'[^\p{L}\p{N}% ]', unicode: true), '')
              .split(' ')
              .map((w) => w.replaceFirst(RegExp(r'(?<=...)(es|s)$'), ''))
              .join(' '),
        ))
          f,
    ];
  }

  Future<Food?> byBarcode(String code) async => (await _foods(
    'select $_columns from food.foods where barcode = @code limit 1',
    {'code': code},
  )).firstOrNull;

  Future<List<Food>> byIds(Iterable<int> ids) => _foods(
    'select $_columns from food.foods where id = any(@ids)',
    {'ids': TypedValue(Type.bigIntegerArray, ids.toList())},
  );

  /// Who hands a food out says nothing to someone who eats it.
  static final _program = RegExp(r"\s*\(Includes foods for USDA's.*$");

  static Food _food(Map<String, dynamic> row) {
    final unit = row['liquid'] as bool ? 'ml' : 'g';
    return Food(
      ref: 'usda:${row['id']}',
      name: (row['name'] as String).replaceFirst(_program, ''),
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
