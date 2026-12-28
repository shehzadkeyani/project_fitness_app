import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../config.dart';
import '../data/local_store.dart';
import '../ui/labels.dart';
import 'insights.dart';

/// What each file in the export holds, by table.
const _files = {
  'profiles': 'profile',
  'goals': 'goals',
  'targets': 'targets',
  'measurements': 'measurements',
  'plans': 'exercise plans, weeks',
  'plan_sessions': 'exercise plans, workouts',
  'plan_session_items': 'exercise plans, exercises',
  'workout_logs': 'workouts done',
  'workout_sets': 'workouts done, sets',
  'meal_plans': 'meal plans, weeks',
  'plan_meals': 'meal plans, meals',
  'food_logs': 'food eaten',
  'water_logs': 'water',
  'favorites': 'favorite foods',
  'custom_foods': 'my foods',
  'custom_plans': 'my plans',
  'custom_plan_workouts': 'my plans, workouts',
  'custom_plan_exercises': 'my plans, exercises',
  'custom_plan_foods': 'my plans, foods',
  'plan_choices': 'plans followed',
  'predictions': 'predictions',
  'consents': 'consents',
  'entitlements': 'subscription',
};

/// Everything in the account, plus what only this device knows, as one ZIP
/// file: a spreadsheet file for each kind of record and a summary to print.
Future<Uint8List> exportEverything(
  LocalStore store, {
  required String email,
}) async {
  final zip = Archive();
  void add(String name, List<int> bytes) =>
      zip.addFile(ArchiveFile.bytes(name, bytes));
  // The mark tells Excel that the text is UTF-8.
  void addCsv(String name, List<List<Object?>> rows) =>
      add('$name.csv', utf8.encode('\u{FEFF}${csv(rows)}'));

  for (final table in syncTables.values) {
    final records = await store.all(table);
    if (records.isEmpty) continue;
    addCsv(_files[table.name] ?? table.name, [
      ['id', for (final f in table.fields) f.name, 'changed_at'],
      for (final r in records)
        [
          r.id,
          for (final f in table.fields) r.data[f.name],
          formatInstant(r.editedAt),
        ],
    ]);
  }
  final health = await store.watchLimits().first;
  final food = await store.watchFoodLimits().first;
  if (health != null || food != null) {
    addCsv('answers kept on this device', [
      ['question', 'answer'],
      for (final e in {...?health?.toJson(), ...?food?.toJson()}.entries)
        [e.key, e.value],
    ]);
  }
  add('summary.pdf', await _summary(store, email));
  add(
    'read me.txt',
    utf8.encode(
      'Everything in your $appName account $email, saved ${formatInstant(store.now())}.\r\n\r\n'
      'summary.pdf is an overview to read or print. The .csv files hold every record and open in Excel, '
      'Numbers or Google Sheets.\r\n'
      'Weights are in kilograms, lengths in centimeters, food in grams. Times are in UTC.\r\n',
    ),
  );
  return ZipEncoder().encodeBytes(zip);
}

/// Rows as text that spreadsheets read, following RFC 4180.
String csv(List<List<Object?>> rows) {
  String cell(Object? value) {
    final text = switch (value) {
      null => '',
      String() => value,
      List() when value.every((v) => v is String) => value.join(', '),
      List() || Map() => jsonEncode(value),
      _ => '$value',
    };
    return text.contains(RegExp('[",\r\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [for (final row in rows) '${row.map(cell).join(',')}\r\n'].join();
}

Future<Uint8List> _summary(LocalStore store, String email) async {
  final profile = await store.watchProfile().first;
  final goal = await store.watchGoal().first;
  final targets = currentTargets(await store.watchTargets().first);
  final measured = await store.watchMeasurements().first;
  final workouts = [
    for (final w in await store.watchWorkouts().first)
      if (w.endedAt != null) w,
  ];
  final units = profile?.units == 'metric' ? UnitSystem.metric : UnitSystem.us;
  String value(double v, MeasurementKind kind) =>
      formatValue(v, kind.quantity, units);

  // Newest first in the list, so the first one seen is the latest.
  final series = <SeriesKey, List<(String, double)>>{};
  for (final m in measured) {
    final key = seriesOf(m);
    if (key != null) (series[key] ??= []).add((m.measuredOn, m.value));
  }

  final document = pw.Document(title: '$appName summary');
  pw.Widget table(List<String> headers, List<List<String>> rows) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: [
          for (final r in rows) [for (final c in r) _plain(c)],
        ],
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey400, width: .5),
        ),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        cellAlignment: pw.Alignment.centerLeft,
        headerAlignment: pw.Alignment.centerLeft,
      );
  pw.Widget title(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
    ),
  );

  final byMonth = <String, int>{};
  for (final w in workouts) {
    byMonth.update(
      w.performedOn.substring(0, 7),
      (n) => n + 1,
      ifAbsent: () => 1,
    );
  }
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      footer: (context) => pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
      ),
      build: (_) => [
        pw.Text(
          _plain(profile?.name ?? email),
          style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          _plain(
            [
              email,
              if (profile != null)
                'height ${formatHeight(profile.heightCm, units)}',
              'saved ${showDate(formatDate(store.now()))}',
            ].join(', '),
          ),
        ),
        if (goal != null) ...[
          title('Goal'),
          pw.Text(_plain(goalLabels[goal.type] ?? goal.type)),
        ],
        if (targets.isNotEmpty) ...[
          title('Targets'),
          table(
            ['Measurement', 'Start', 'Target'],
            [
              for (final MapEntry(:key, value: t) in targets.entries)
                [
                  seriesName(key),
                  value(t.startValue, key.kind),
                  value(t.targetValue, key.kind),
                ],
            ],
          ),
        ],
        if (series.isNotEmpty) ...[
          title('Measurements'),
          table(
            ['Measurement', 'First', 'Latest', 'Times measured'],
            [
              for (final MapEntry(:key, value: list) in series.entries)
                [
                  seriesName(key),
                  for (final (day, v) in [list.last, list.first])
                    '${value(v, key.kind)}, ${showDate(day)}',
                  '${list.length}',
                ],
            ],
          ),
        ],
        if (byMonth.isNotEmpty) ...[
          title('Workouts done'),
          table(
            ['Month', 'Workouts'],
            [
              for (final e in byMonth.entries) [e.key, '${e.value}'],
            ],
          ),
        ],
        pw.SizedBox(height: 18),
        pw.Text(
          'The .csv files next to this summary hold every record.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return document.save();
}

/// The fonts built into PDF know only western European letters. The .csv
/// files keep everything as it was typed.
String _plain(String text) => String.fromCharCodes([
  for (final c in text.replaceAll('’', "'").runes) c < 256 ? c : 0x3F,
]);
