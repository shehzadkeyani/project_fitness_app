import 'dart:convert';
import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/testing.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

/// The layout of the USDA files, with made-up numbers.
const _plain = {
  'food.csv':
      '"fdc_id","data_type","description","food_category_id"\n'
      '"1","foundation_food","Oats, whole grain, rolled","20"\n'
      '"2","sr_legacy_food","Chicken, breast, roasted","5"\n'
      '"3","survey_fndds_food","Oat milk","1"\n'
      '"4","sample_food","Oats, a lab sample","20"\n'
      '"5","sr_legacy_food","Oats without calories","20"\n'
      '"6","sr_legacy_food","Turkey, breast, meat only, cooked, stewed","5"\n'
      '"7","sr_legacy_food","Pea, whole, dried","11"\n'
      '"8","sr_legacy_food","Peas, raw (Includes foods for USDA\'s Food Distribution Program)","11"\n'
      '"9","survey_fndds_food","Pea, raw","11"\n',
  'measure_unit.csv': '"id","name"\n"1000","cup"\n"9999","undetermined"\n',
  'food_portion.csv':
      '"id","fdc_id","seq_num","amount","measure_unit_id",'
      '"portion_description","modifier","gram_weight"\n'
      '"1","1","2","0.5","1000","","dry","40"\n'
      '"2","1","1","1.0","9999","","packet","28"\n'
      '"3","3","1","","9999","1 cup","10205","244"\n'
      '"4","3","2","","9999","Quantity not specified","90000","240"\n',
  'food_nutrient.csv':
      '"id","fdc_id","nutrient_id","amount"\n'
      // General Atwater factors, then the specific ones, which are better.
      '"1","1","2047","381"\n"2","1","2048","379"\n'
      '"3","1","1003","13.5"\n"4","1","9999","5"\n'
      '"5","2","1008","165"\n"6","2","1003","31"\n'
      '"7","3","1008","48"\n"8","3","1114","1.5"\n"9","3","1110","60"\n'
      '"10","4","1008","1"\n"11","5","1003","1"\n'
      '"12","6","1008","150"\n"13","7","1008","340"\n'
      '"14","8","1008","81"\n"15","9","1008","82"\n',
};
const _packaged = {
  'food.csv':
      '"fdc_id","data_type","description"\n'
      '"10","branded_food","OAT BAR, ""HONEY"""\n'
      '"11","branded_food","OAT BAR, NEW RECIPE"\n'
      '"12","branded_food","OAT BAR FROM ELSEWHERE"\n'
      '"13","branded_food","ORANGE SODA"\n',
  'branded_food.csv':
      '"fdc_id","brand_owner","brand_name","gtin_upc","ingredients",'
      '"serving_size","serving_size_unit","household_serving_fulltext",'
      '"market_country"\n'
      '"11","Bars Inc.","","036000291452","OATS, HONEY","40.0","g","1 BAR","United States"\n'
      '"10","Bars Inc.","","00036000291452","OATS","42.0","g","1 BAR","United States"\n'
      '"12","Bars Ltd.","","4006381333931","OATS","42.0","g","","New Zealand"\n'
      '"13","Sodas Inc.","Fizz","012345678905","WATER,\nSUGAR","355.0","ml","1 can","United States"\n',
  'food_nutrient.csv':
      '"id","fdc_id","nutrient_id","amount"\n'
      '"1","10","1008","400"\n"2","11","1008","410"\n"3","12","1008","1"\n'
      '"4","13","1008","50"\n"5","13","1110","40"\n',
};

void main() {
  late TestBackend backend;
  late Directory folder;
  var number = 0;

  File zip(Map<String, String> contents) =>
      writeZip(File('${folder.path}/${number++}.zip'), contents);

  Future<int> load(List<File> files) async {
    final db = await backend.connect();
    try {
      return await FoodImport(db).run(files);
    } finally {
      await db.close();
    }
  }

  Future<http.Response> get(String path, {String? token}) => http.get(
    backend.url.resolve(path),
    headers: {'authorization': 'Bearer ${token ?? testToken(newId())}'},
  );

  Future<List<Food>> search(String text) async {
    final r = await get('/v1/foods/search?q=${Uri.encodeQueryComponent(text)}');
    expect(r.statusCode, 200, reason: r.body);
    return [
      for (final f in (jsonDecode(r.body) as Map)['foods'] as List)
        Food.fromJson(f as Map<String, Object?>),
    ];
  }

  Future<FoodListState> listState() async {
    final r = await get('/v1/foods/search?q=oat');
    return FoodListState.fromWire((jsonDecode(r.body) as Map)['list']);
  }

  setUpAll(() async {
    backend = await TestBackend.start(migrations: 'migrations');
    folder = Directory.systemTemp.createTempSync('foods');
    expect(await load([zip(_plain), zip(_packaged)]), 9);
  });
  tearDownAll(() async {
    await backend.stop();
    folder.deleteSync(recursive: true);
  });

  test('plain foods come first, and half a word is enough', () async {
    final found = await search('oat');
    expect(found.map((f) => f.ref), ['usda:1', 'usda:3', 'usda:11']);
    expect((await search('chick')).single.ref, 'usda:2');
    expect((await search('bars oat')).single.ref, 'usda:11');
    // Search words are words, never part of a query language.
    for (final odd in ["'", '!!', '& | (', 'a', '', "oat' | 'chicken"]) {
      expect(await search(odd), isEmpty, reason: odd);
    }
  });

  test('everyday words find what USDA calls something else', () async {
    expect((await search('boiled turkey breast')).single.ref, 'usda:6');
    // Nothing has every word, so what has most of them comes.
    expect((await search('grandma turkey breast')).first.ref, 'usda:6');
    // The plain food first, once, and without a note about who gives it out.
    final peas = await search('peas');
    expect(peas.map((f) => f.name), ['Pea, raw', 'Pea, whole, dried']);
    expect((await search('dried peas')).single.ref, 'usda:7');
  });

  test('amounts and portions are read as USDA means them', () async {
    final oats = (await search('rolled oats')).single;
    expect(oats.amounts, {'calories': 379.0, 'protein': 13.5});
    expect(oats.portions.map((p) => (p.label, p.grams)), [
      ('1 packet', 28.0),
      ('0.5 cup, dry', 40.0),
      ('g', 1.0),
    ]);
    expect(oats.portions[1].share, 0.4);
    final milk = (await search('oat milk')).single;
    // The amount in micrograms wins over the one in IU.
    expect(milk.amounts['vitamin_d'], 1.5);
    expect(milk.portions.map((p) => p.label), ['1 cup', 'g']);
  });

  test('a barcode finds the newest US label, however it is written', () async {
    for (final code in ['036000291452', '0036000291452', '00036000291452']) {
      final r = await get('/v1/foods/barcode/$code');
      expect(r.statusCode, 200);
      final food = Food.fromJson(jsonDecode(r.body) as Map<String, Object?>);
      expect(food.name, 'OAT BAR, NEW RECIPE');
      expect(food.portions.first.label, '1 bar (40 g)');
    }
    final soda = Food.fromJson(
      jsonDecode((await get('/v1/foods/barcode/012345678905')).body)
          as Map<String, Object?>,
    );
    expect((soda.brand, soda.ingredients), ('Fizz', 'WATER,\nSUGAR'));
    expect(soda.portions.last.label, 'ml');
    expect(soda.amounts['vitamin_d'], 1.0);
    for (final code in ['4006381333931', '036000291453', 'abc']) {
      final r = await get('/v1/foods/barcode/$code');
      expect(r.statusCode, 404);
      expect(jsonDecode(r.body), containsPair('code', 'food_not_found'));
    }
  });

  test('food data needs an account, and searches are not logged', () async {
    for (final path in ['/v1/foods/search?q=oat', '/v1/foods/barcode/1']) {
      expect((await get(path, token: 'wrong')).statusCode, 401);
    }
    backend.logs.clear();
    await search('chicken');
    expect(backend.logs.single, isNot(contains('chicken')));
    expect((await get('/v1/foods/search?q=${'a' * 101}')).statusCode, 400);
  });

  test(
    'a new import replaces the old one, a bad one changes nothing',
    () async {
      await expectLater(
        load([
          zip({
            'food.csv': '"fdc_id","data_type","description"\n',
            'food_nutrient.csv': '"fdc_id","nutrient_id","amount"\n',
          }),
        ]),
        throwsFormatException,
      );
      final text = File('${folder.path}/text.zip')..writeAsStringSync('no');
      await expectLater(load([text]), throwsFormatException);
      expect(await isFoodFile(text), isFalse);
      expect(await isFoodFile(zip({'measure_unit.csv': ''})), isFalse);
      expect(await isFoodFile(zip(_plain)), isTrue);
      expect(await search('oat'), hasLength(3));
      expect(await load([zip(_plain)]), 7);
      expect(await search('bar'), isEmpty);
      // The app can say that packaged foods are not there yet.
      expect(await listState(), FoodListState.plainOnly);
      final code = await get('/v1/foods/barcode/036000291452');
      expect(jsonDecode(code.body), containsPair('code', 'foods_not_loaded'));
      final db = await backend.connect();
      await db.execute('delete from food.foods');
      await db.close();
      expect(await listState(), FoodListState.empty);
      expect(await load([zip(_plain), zip(_packaged)]), 9);
      expect(await search('oat'), hasLength(3));
      expect(await listState(), FoodListState.all);
    },
  );

  group('downloads', () {
    final data = List.generate(3000, (i) => i % 251);
    late HttpServer site;
    late List<String?> asked;

    /// Sends 1,000 bytes at a time and then goes quiet, or hangs up.
    Future<void> serve({required bool quiet, bool never = false}) async {
      asked = [];
      site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => site.close(force: true));
      site.listen((request) async {
        final range = request.headers.value('range');
        asked.add(range);
        final from = range == null
            ? 0
            : int.parse(range.substring(6, range.length - 1));
        final response = request.response
          ..statusCode = range == null ? 200 : 206
          ..contentLength = data.length - from
          ..bufferOutput = false;
        if (!never) response.add(data.sublist(from, from + 1000));
        await response.flush();
        if (from + 1000 == data.length) return response.close();
        if (!quiet) {
          // Closing before everything was sent cuts the connection.
          await response.close().then((_) {}, onError: (_) {});
        }
      });
    }

    Future<void> download(File file) => downloadTo(
      Uri.parse('http://127.0.0.1:${site.port}/f.zip'),
      file,
      patience: const Duration(milliseconds: 300),
      pause: Duration.zero,
      tries: 2,
    );

    for (final quiet in [true, false]) {
      test(
        'goes on after the line ${quiet ? 'goes quiet' : 'drops'}',
        () async {
          await serve(quiet: quiet);
          final file = File('${folder.path}/$quiet.zip');
          await download(file);
          expect(file.readAsBytesSync(), data);
          expect(asked, [null, 'bytes=1000-', 'bytes=2000-']);
        },
      );
    }

    test('gives up when nothing comes at all', () async {
      await serve(quiet: true, never: true);
      await expectLater(
        download(File('${folder.path}/never.zip')),
        throwsA(isA<HttpException>()),
      );
      expect(asked, hasLength(2));
    });
  });
}
