import 'dart:io';
import 'dart:typed_data';

import 'package:fitness_core/fitness_core.dart';
import 'package:postgres/postgres.dart';

import 'csv_reader.dart';

/// Which USDA nutrient ids give each value, best first, with what to multiply
/// by to get our unit.
const _sources = <Nutrient, List<(int, double)>>{
  // Newer Foundation foods give calories only by the Atwater factors.
  Nutrient.calories: [(1008, 1), (2048, 1), (2047, 1)],
  Nutrient.protein: [(1003, 1)],
  Nutrient.carbs: [(1005, 1), (1050, 1)],
  Nutrient.fiber: [(1079, 1), (2033, 1)],
  Nutrient.sugar: [(2000, 1), (1063, 1)],
  Nutrient.addedSugar: [(1235, 1)],
  Nutrient.fat: [(1004, 1), (1085, 1)],
  Nutrient.saturatedFat: [(1258, 1)],
  // Some labels give vitamin A in IU, which cannot be converted without
  // knowing where the vitamin came from. Those stay unknown.
  Nutrient.vitaminA: [(1106, 1)],
  Nutrient.vitaminC: [(1162, 1)],
  Nutrient.vitaminD: [(1114, 1), (1110, 1 / 40)],
  Nutrient.vitaminE: [(1109, 1)],
  Nutrient.vitaminK: [(1185, 1)],
  Nutrient.thiamin: [(1165, 1)],
  Nutrient.riboflavin: [(1166, 1)],
  Nutrient.niacin: [(1167, 1)],
  Nutrient.b6: [(1175, 1)],
  Nutrient.b12: [(1178, 1)],
  Nutrient.folate: [(1190, 1), (1177, 1)],
  Nutrient.calcium: [(1087, 1)],
  Nutrient.iron: [(1089, 1)],
  Nutrient.magnesium: [(1090, 1)],
  Nutrient.zinc: [(1095, 1)],
  Nutrient.potassium: [(1092, 1)],
  Nutrient.sodium: [(1093, 1)],
  Nutrient.phosphorus: [(1091, 1)],
  Nutrient.selenium: [(1103, 1)],
  Nutrient.water: [(1051, 1)],
  // Older foods give 18:3 without saying which kind. Nearly all of it is ALA.
  Nutrient.omega3: [(1404, 1), (1270, 1)],
};

const _types = {
  'foundation_food': 'foundation',
  'sr_legacy_food': 'sr_legacy',
  'survey_fndds_food': 'survey',
  'branded_food': 'branded',
};

class _Food {
  _Food(this.id, this.source, this.name);
  final int id;
  final String source;
  String name;
  String? brand;
  String? barcode;
  String? ingredients;
  bool liquid = false;
  final portions = <(String, double)>[];
}

/// Which list a nutrient value sits in, and how good its source is.
typedef _Slot = ({int column, int rank, double factor});

/// Reads the USDA files and puts them in the database. People can search the
/// earlier data until the last moment.
class FoodImport {
  FoodImport(this._db, {void Function(String line)? log})
    : _log = log ?? ((_) {});

  final Connection _db;
  final void Function(String line) _log;

  static const _batch = 1000;

  /// Returns how many foods there are now.
  Future<int> run(List<File> archives) async {
    // Made next to the table in use, and swapped in when it is complete.
    await _db.execute('drop table if exists food.foods_new');
    await _db.execute(
      'create table food.foods_new (like food.foods including defaults '
      'including constraints)',
    );
    final seen = <int>{};
    var count = 0;
    for (final file in archives) {
      count += await _load(await ZipReader.open(file), seen);
    }
    if (count == 0) {
      await _db.execute('drop table food.foods_new');
      throw const FormatException('There are no foods in these files');
    }
    _log('Building the search index');
    for (final sql in [
      'alter table food.foods_new add primary key (id)',
      'create index on food.foods_new (barcode) where barcode is not null',
      "create index on food.foods_new using gin (to_tsvector('english', name)) "
          "where source <> 'branded'",
      'create index on food.foods_new using gin '
          "(to_tsvector('english', name || ' ' || coalesce(brand, ''))) "
          "where source = 'branded'",
      'grant select on food.foods_new to fitness_api, fitness_content',
    ]) {
      await _db.execute(sql);
    }
    await _db.runTx((tx) async {
      await tx.execute('drop table food.foods');
      await tx.execute('alter table food.foods_new rename to foods');
      await tx.execute(
        Sql.named(
          'insert into food.imports (files, foods, finished_at) '
          'values (@files, @foods, now())',
        ),
        parameters: {
          'files': [for (final f in archives) f.uri.pathSegments.last]
              .join(', '),
          'foods': count,
        },
      );
    });
    await _db.execute('analyze food.foods');
    return count;
  }

  Future<int> _load(ZipReader zip, Set<int> seen) async {
    final foods = <int, _Food>{};
    if (zip.has('branded_food.csv')) {
      _log('Reading the packaged foods');
      await _brands(zip, foods);
    }
    _log('Reading the food names');
    await readCsv(zip.read('food.csv'), (row) {
      final source = _types[row.text(row.column('data_type'))];
      final id = row.integer(row.column('fdc_id'));
      if (source == null || id < 0) return;
      final name = row.text(row.column('description'));
      if (source == 'branded') {
        foods[id]?.name = name;
      } else {
        foods[id] = _Food(id, source, name);
      }
    });
    foods.removeWhere((id, f) => f.name.isEmpty || seen.contains(id));
    if (zip.has('food_portion.csv')) await _portions(zip, foods);
    _log('Reading vitamins and minerals for ${foods.length} foods');
    final amounts = await _amounts(zip, foods);
    seen.addAll(foods.keys);
    return _save(foods, amounts);
  }

  /// Takes what is on the label, only from the newest entry of each barcode.
  /// Companies send a product again with every change.
  Future<void> _brands(ZipReader zip, Map<int, _Food> foods) async {
    final newest = <String, int>{};
    await readCsv(zip.read('branded_food.csv'), (row) {
      final id = row.integer(row.column('fdc_id'));
      if (id < 0) return;
      String? short(String column, int max) {
        final text = row.text(row.column(column));
        return text.isEmpty
            ? null
            : text.length > max
            ? text.substring(0, max)
            : text;
      }

      final country = row.text(row.column('market_country'));
      final code = normalBarcode(row.text(row.column('gtin_upc')));
      if (code == null || (country.isNotEmpty && country != 'United States')) {
        return;
      }
      final before = newest[code];
      if (before != null) {
        if (before > id) return;
        foods.remove(before);
      }
      newest[code] = id;
      final food = foods[id] = _Food(id, 'branded', '');
      food
        ..barcode = code
        ..brand = short('brand_name', 120) ?? short('brand_owner', 120)
        ..ingredients = short('ingredients', 1000);
      final size = row.number(row.column('serving_size'));
      final unit = row.text(row.column('serving_size_unit')).toLowerCase();
      food.liquid = unit == 'ml' || unit == 'mlt';
      if (size != null && size > 0 && size <= 5000) {
        final household = short('household_serving_fulltext', 60);
        final weight = '${formatNumber(size)} ${food.liquid ? 'ml' : 'g'}';
        food.portions.add((
          household == null
              ? weight
              : '${household.toLowerCase().replaceFirst('onz', 'oz')} ($weight)',
          size,
        ));
      }
    });
  }

  Future<void> _portions(ZipReader zip, Map<int, _Food> foods) async {
    final units = <int, String>{};
    if (zip.has('measure_unit.csv')) {
      await readCsv(zip.read('measure_unit.csv'), (row) {
        units[row.integer(row.column('id'))] = row.text(row.column('name'));
      });
    }
    final found = <int, List<(int, String, double)>>{};
    await readCsv(zip.read('food_portion.csv'), (row) {
      final id = row.integer(row.column('fdc_id'));
      final grams = row.number(row.column('gram_weight'));
      final food = foods[id];
      if (food == null || grams == null || grams <= 0 || grams > 5000) return;
      final label = _portionLabel(
        amount: row.number(row.column('amount')),
        unit: units[row.integer(row.column('measure_unit_id'))],
        description: row.text(row.column('portion_description')),
        // The survey foods have a code number here instead of words.
        modifier: food.source == 'survey'
            ? ''
            : row.text(row.column('modifier')),
      );
      if (label == null) return;
      (found[id] ??= []).add((
        row.integer(row.column('seq_num')),
        label,
        grams,
      ));
    });
    for (final MapEntry(key: id, value: list) in found.entries) {
      // A medium banana is a better first offer than a cup of mashed ones.
      int rank((int, String, double) p) =>
          p.$2.startsWith('1 medium') ? 0 : 1 + p.$1;
      list.sort((a, b) => rank(a).compareTo(rank(b)));
      final labels = <String>{};
      for (final (_, label, grams) in list.take(12)) {
        if (labels.add(label)) foods[id]!.portions.add((label, grams));
      }
    }
  }

  static String? _portionLabel({
    required double? amount,
    required String? unit,
    required String description,
    required String modifier,
  }) {
    if (description.toLowerCase().contains('not specified')) return null;
    if (description.isNotEmpty) return _cut(description);
    final known = unit == null || unit == 'undetermined' ? '' : unit;
    final words = [
      if (known.isNotEmpty) known,
      if (modifier.isNotEmpty) modifier,
    ].join(', ');
    if (words.isEmpty) return null;
    return _cut('${formatNumber(amount ?? 1)} $words');
  }

  static String _cut(String text) =>
      text.length > 80 ? '${text.substring(0, 79)}…' : text;

  /// One row of [Nutrient.values] for each food, NaN where unknown.
  Future<Map<int, Float32List>> _amounts(
    ZipReader zip,
    Map<int, _Food> foods,
  ) async {
    final slots = <int, _Slot>{
      for (final MapEntry(key: n, value: list) in _sources.entries)
        for (final (rank, (id, factor)) in list.indexed)
          id: (column: n.index, rank: rank, factor: factor),
    };
    final width = Nutrient.values.length;
    final amounts = <int, Float32List>{};
    final ranks = <int, Uint8List>{};
    int? food, nutrient, value;
    await readCsv(zip.read('food_nutrient.csv'), (row) {
      final slot = slots[row.integer(nutrient ??= row.column('nutrient_id'))];
      if (slot == null) return;
      final id = row.integer(food ??= row.column('fdc_id'));
      if (!foods.containsKey(id)) return;
      final amount = row.number(value ??= row.column('amount'));
      if (amount == null || !amount.isFinite || amount < 0) return;
      final list = amounts[id] ??= Float32List(width)
        ..fillRange(0, width, double.nan);
      final rank = ranks[id] ??= Uint8List(width)..fillRange(0, width, 255);
      if (slot.rank >= rank[slot.column]) return;
      rank[slot.column] = slot.rank;
      list[slot.column] = amount * slot.factor;
    });
    return amounts;
  }

  Future<int> _save(
    Map<int, _Food> foods,
    Map<int, Float32List> amounts,
  ) async {
    final batch = <Map<String, Object?>>[];
    var saved = 0;
    Future<void> flush() async {
      if (batch.isEmpty) return;
      await _db.execute(
        Sql.named(
          'insert into food.foods_new '
          '(id, source, name, brand, barcode, ingredients, liquid, portions, amounts) '
          'select id, source, name, brand, barcode, ingredients, liquid, portions, amounts '
          'from jsonb_populate_recordset(null::food.foods_new, @rows)',
        ),
        parameters: {'rows': TypedValue(Type.jsonb, batch)},
      );
      saved += batch.length;
      batch.clear();
      if (saved % 50000 == 0) _log('Saved $saved foods');
    }

    for (final f in foods.values) {
      final values = amounts[f.id];
      // A food without calories cannot be logged in a useful way.
      if (values == null || values[Nutrient.calories.index].isNaN) continue;
      batch.add({
        'id': f.id,
        'source': f.source,
        'name': f.name.length > 200 ? f.name.substring(0, 200) : f.name,
        'brand': f.brand,
        'barcode': f.barcode,
        'ingredients': f.ingredients,
        'liquid': f.liquid,
        'portions': [
          for (final (label, grams) in f.portions) [label, grams],
        ],
        'amounts': [
          for (final v in values) v.isNaN ? null : tidy(v.toDouble()),
        ],
      });
      if (batch.length == _batch) await flush();
    }
    await flush();
    return saved;
  }
}

/// Downloads [url] to [file]. When the connection drops or no data comes for
/// [patience], it goes on from where it stopped. It gives up after [tries] in
/// a row that brought nothing, and a later call goes on from there.
Future<void> downloadTo(
  Uri url,
  File file, {
  void Function(int received, int? total)? onProgress,
  void Function(int received)? onResume,
  Duration patience = const Duration(seconds: 60),
  Duration pause = const Duration(seconds: 5),
  int tries = 5,
}) async {
  final part = File('${file.path}.part');
  Future<int> have() async => await part.exists() ? await part.length() : 0;
  for (var left = tries - 1; ; left--) {
    final before = await have();
    try {
      return await _downloadOnce(url, file, part, patience, onProgress);
    } on IOException {
      final now = await have();
      if (now > before) left = tries;
      if (left <= 0) rethrow;
      await Future<void>.delayed(pause);
      onResume?.call(now);
    }
  }
}

Future<void> _downloadOnce(
  Uri url,
  File file,
  File part,
  Duration patience,
  void Function(int received, int? total)? onProgress,
) async {
  final client = HttpClient()..connectionTimeout = patience;
  final stalled = HttpException(
    'No data came for ${patience.inSeconds} seconds',
    uri: url,
  );
  try {
    final have = await part.exists() ? await part.length() : 0;
    final request = await client.getUrl(url);
    if (have > 0) request.headers.set('range', 'bytes=$have-');
    final response = await request.close().timeout(
      patience,
      onTimeout: () => throw stalled,
    );
    final goesOn = response.statusCode == 206;
    if (response.statusCode != 200 && !goesOn) {
      // The part may belong to another release.
      if (response.statusCode == 416) await part.delete();
      throw HttpException('The answer was ${response.statusCode}', uri: url);
    }
    var received = goesOn ? have : 0;
    final total = response.contentLength < 0
        ? null
        : received + response.contentLength;
    final out = await part.open(
      mode: goesOn ? FileMode.append : FileMode.write,
    );
    try {
      await for (final chunk in response.timeout(
        patience,
        onTimeout: (sink) => sink
          ..addError(stalled)
          ..close(),
      )) {
        await out.writeFrom(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
    } finally {
      await out.close();
    }
    if (total != null && received != total) {
      throw HttpException('The download stopped early', uri: url);
    }
    await part.rename(file.path);
  } finally {
    client.close(force: true);
  }
}

/// Whether [file] is an archive with everything an import cannot do without.
Future<bool> isFoodFile(File file) async {
  try {
    final zip = await ZipReader.open(file);
    return zip.has('food.csv') && zip.has('food_nutrient.csv');
  } on FormatException {
    return false;
  }
}

String describeBytes(int bytes) =>
    '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
