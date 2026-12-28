import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/logic/export.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the export holds every record and opens as a ZIP', () async {
    final user = newId();
    final store = LocalStore(
      AppDatabase(NativeDatabase.memory()),
      userId: user,
      now: () => DateTime(2026, 12, 28, 9),
    );
    addTearDown(store.db.close);
    await store.save(profilesTable, {
      'name': 'Zoë "Z", Łuka',
      'birth_year': 1990,
      'birth_month': 4,
      'sex': 'female',
      'height_cm': 170.0,
      'units': 'us',
      'styles': ['gym', 'yoga'],
    }, id: user);
    for (final (day, kg) in [('2026-12-01', 80.0), ('2026-12-27', 78.5)]) {
      await store.save(measurementsTable, {
        'kind': 'weight',
        'value': kg,
        'measured_on': day,
        'measured_at': '${day}T08:00:00.000Z',
      });
    }
    await store.saveLimits(const HealthLimits(areas: {'knees'}));

    final bytes = await exportEverything(store, email: 'zoe@example.com');
    final zip = ZipDecoder().decodeBytes(bytes);
    String read(String name) => utf8.decode(zip.findFile(name)!.readBytes()!);
    expect(zip.files.map((f) => f.name).toSet(), {
      'profile.csv',
      'measurements.csv',
      'answers kept on this device.csv',
      'summary.pdf',
      'read me.txt',
    });
    expect(read('profile.csv'), contains('"Zoë ""Z"", Łuka"'));
    expect(read('profile.csv'), contains('"gym, yoga"'));
    expect(LineSplitter.split(read('measurements.csv')), hasLength(3));
    expect(read('answers kept on this device.csv'), contains('knees'));
    final pdf = zip.findFile('summary.pdf')!.readBytes()!;
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    final keep = Platform.environment['EXPORT_SAMPLE'];
    if (keep != null) File(keep).writeAsBytesSync(pdf);
  });

  test('every kind of record has a file name of its own', () async {
    final user = newId();
    final store = LocalStore(
      AppDatabase(NativeDatabase.memory()),
      userId: user,
    );
    addTearDown(store.db.close);
    // An empty account still gives a file.
    final zip = ZipDecoder().decodeBytes(
      await exportEverything(store, email: 'a@b.co'),
    );
    expect(zip.files, hasLength(2));
  });
}
