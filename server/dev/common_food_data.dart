import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

/// Copies the nutrition of the common foods from the USDA data in the
/// database into fitness_core. It needs the full import. Run it after adding
/// a common food:
///
///   dart run dev/common_food_data.dart
Future<void> main() async {
  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final pool = Pool<void>.withEndpoints([
    endpoint,
  ], settings: PoolSettings(sslMode: sslModeFor(endpoint)));
  final wanted = {
    for (final f in commonFoods)
      for (final w in f.ways) w.usda,
  };
  final foods = {
    for (final f in await FoodStore(pool).byIds(wanted))
      int.parse(f.ref.substring(5)): f,
  };
  await pool.close();
  final missing = wanted.difference(foods.keys.toSet());
  if (missing.isNotEmpty) {
    stderr.writeln('Not in the food data: ${missing.join(', ')}');
    exit(1);
  }
  final out = StringBuffer()
    ..writeln('// Written by server/dev/common_food_data.dart. Do not edit.')
    ..writeln("import 'nutrients.dart';")
    ..writeln()
    ..writeln('/// For 100 g, by USDA id.')
    ..writeln('const commonFoodAmounts = <int, Amounts>{');
  for (final f in commonFoods) {
    for (final w in f.ways) {
      final data = foods[w.usda]!;
      stdout.writeln(
        '${'${f.name} ${w.label}'.padRight(40)} '
        '${data.amounts['calories']!.round().toString().padLeft(4)}  '
        '${data.amounts.length}  ${data.name}',
      );
      out.writeln('// ${data.name}');
      out.writeln('${w.usda}: {');
      data.amounts.forEach((key, value) => out.writeln("'$key': $value,"));
      out.writeln('},');
    }
  }
  out.writeln('};');
  final file = File(
    '../packages/fitness_core/lib/src/food/common_food_data.g.dart',
  );
  await file.writeAsString('$out');
  await Process.run('dart', ['format', file.path], runInShell: true);
}
