import 'dart:io';

import 'package:fitness_server/fitness_server.dart';
import 'package:fitness_server/src/settings.dart';
import 'package:postgres/postgres.dart';

const _site = 'https://fdc.nal.usda.gov/fdc-datasets';

/// Every kind of food, packaged ones included.
const _everything = ['$_site/FoodData_Central_csv_2026-10-29.zip'];

/// About 8,000 plain foods such as fruit, meat and grains. A small download.
const _basics = [
  '$_site/FoodData_Central_foundation_food_csv_2026-10-29.zip',
  '$_site/FoodData_Central_sr_legacy_food_csv_2018-04.zip',
];

const _help = '''
Puts the USDA food data in the database. The earlier data stays in use until
the new data is complete.

  dart run bin/import_foods.dart             everything, a 463 MB download
  dart run bin/import_foods.dart --basics    plain foods only, 11 MB, no barcodes
  dart run bin/import_foods.dart <file or link> ...

New releases come out in April and October. Their links are at
https://fdc.nal.usda.gov/download-datasets (choose CSV).

  --keep    leaves the downloaded files in the folder usda-files
''';

Future<void> main(List<String> args) async {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(_help);
    return;
  }
  final named = [
    for (final a in args)
      if (!a.startsWith('--')) a,
  ];
  final sources = named.isNotEmpty
      ? named
      : args.contains('--basics')
      ? _basics
      : _everything;
  final timer = Stopwatch()..start();
  final folder = Directory('usda-files');
  final files = <File>[], downloaded = <File>[];
  for (final source in sources) {
    if (!source.startsWith('https://')) {
      files.add(File(source));
      continue;
    }
    final url = Uri.parse(source);
    folder.createSync();
    final file = File('${folder.path}/${url.pathSegments.last}');
    if (!file.existsSync()) {
      try {
        await _download(url, file);
      } on IOException catch (e) {
        stderr.writeln('$e\nRun this again to go on from where it stopped.');
        exit(1);
      }
    }
    files.add(file);
    downloaded.add(file);
  }

  final endpoint = endpointFrom(requireEnv('DATABASE_URL'));
  final db = await Connection.open(
    endpoint,
    settings: ConnectionSettings(
      sslMode: sslModeFor(endpoint),
      // Building the search index takes a while on a small machine.
      queryTimeout: const Duration(minutes: 30),
    ),
  );
  final int count;
  try {
    count = await FoodImport(db, log: stdout.writeln).run(files);
  } on FormatException catch (e) {
    stderr.writeln(
      '${e.message}. If a download is damaged, delete the folder ${folder.path}.',
    );
    exit(1);
  } finally {
    await db.close();
  }
  if (!args.contains('--keep')) {
    for (final f in downloaded) {
      f.deleteSync();
    }
    if (folder.existsSync() && folder.listSync().isEmpty) folder.deleteSync();
  }
  stdout.writeln('$count foods are ready, after ${timer.elapsed.inSeconds} s');
}

/// USDA has more than one server, and in December 2026 one of them had a copy
/// of the Foundation foods without the food list. Asking again helps.
Future<void> _download(Uri url, File file) async {
  final name = url.pathSegments.last;
  for (var attempt = 1; ; attempt++) {
    stdout.writeln('Downloading $name');
    var shown = 0;
    await downloadTo(
      url,
      file,
      onResume: (received) => stdout.writeln(
        '  The connection stopped. Going on from ${describeBytes(received)}.',
      ),
      onProgress: (received, total) {
        if (received - shown < 25 * 1024 * 1024) return;
        shown = received;
        stdout.writeln(
          '  ${describeBytes(received)}'
          '${total == null ? '' : ' of ${describeBytes(total)}'}',
        );
      },
    );
    if (await isFoodFile(file)) return;
    file.deleteSync();
    if (attempt == 10) {
      throw HttpException('USDA sent an incomplete file', uri: url);
    }
    stdout.writeln('  That copy is incomplete. Trying again.');
    await Future<void>.delayed(const Duration(seconds: 2));
  }
}
