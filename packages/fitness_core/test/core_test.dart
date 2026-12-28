import 'dart:math';

import 'package:fitness_core/fitness_core.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 28, 10);
  final user = newId();

  test('every pound and tenth of an inch reads back unchanged', () {
    for (var tenths = 500; tenths <= 8000; tenths++) {
      final shown = formatNumber(tenths / 10);
      expect(formatNumber(kgToLb(lbToKg(tenths / 10))), shown);
      expect(formatNumber(cmToInches(inchesToCm(tenths / 10))), shown);
    }
  });

  test('height never shows 12 inches', () {
    expect(formatHeight(182.8, UnitSystem.us), '6 ft 0 in');
    expect(
      formatHeight(feetInchesToCm(5, 11.5), UnitSystem.us),
      '5 ft 11.5 in',
    );
    expect(formatHeight(180, UnitSystem.metric), '180 cm');
  });

  test('BMI and Navy body fat match worked examples', () {
    expect(bmi(weightKg: 87, heightCm: 178), closeTo(27.46, 0.01));
    // The Navy also publishes the method in inches, with separately rounded
    // constants. Both forms should land within half a percent.
    double log10(double x) => log(x) / ln10;
    final man = navyBodyFat(
      female: false,
      heightCm: 178,
      neckCm: 38,
      abdomenCm: 92,
    );
    expect(
      man,
      closeTo(
        86.010 * log10((92 - 38) / 2.54) - 70.041 * log10(178 / 2.54) + 36.76,
        0.5,
      ),
    );
    final woman = navyBodyFat(
      female: true,
      heightCm: 165,
      neckCm: 33,
      abdomenCm: 75,
      hipsCm: 98,
    );
    expect(
      woman,
      closeTo(
        163.205 * log10((75 + 98 - 33) / 2.54) -
            97.684 * log10(165 / 2.54) -
            78.387,
        0.5,
      ),
    );
    expect(
      navyBodyFat(female: true, heightCm: 165, neckCm: 33, abdomenCm: 75),
      isNull,
    );
    expect(
      navyBodyFat(female: false, heightCm: 178, neckCm: 40, abdomenCm: 40),
      isNull,
    );
  });

  test('the birthday month itself does not count as 18', () {
    expect(isAdult(birthYear: 2008, birthMonth: 12, now: now), isFalse);
    expect(isAdult(birthYear: 2008, birthMonth: 11, now: now), isTrue);
  });

  test('times and dates are strict', () {
    expect(
      formatInstant(DateTime.utc(2026, 1, 2, 3, 4, 5)),
      '2026-01-02T03:04:05.000Z',
    );
    expect(parseInstant('2026-02-31T00:00:00Z'), isNull);
    expect(parseInstant('2026-01-01T00:00:00+02:00'), isNull);
    expect(parseDate('2026-02-29'), isNull);
    expect(parseDate('2028-02-29'), isNotNull);
  });

  test('an edit is always stamped after the version it changes', () {
    final seen = now.add(const Duration(hours: 1));
    expect(nextEditTime(now, seen).isAfter(seen), isTrue);
    expect(nextEditTime(now, null), now);
  });

  group('validation', () {
    Map<String, Object?> profile() => {
      'name': ' Sam ',
      'birth_year': 1990,
      'birth_month': 4,
      'sex': 'female',
      'height_cm': 165,
      'units': 'us',
      'styles': ['yoga', 'gym', 'yoga'],
    };
    Map<String, Object?> clean(
      SyncTable t,
      Map<String, Object?> d, {
      String? id,
    }) => t.normalize(id: id ?? user, userId: user, data: d, now: now);

    test('puts a profile in standard form', () {
      final p = clean(profilesTable, profile());
      expect(p['name'], 'Sam');
      expect(p['styles'], ['gym', 'yoga']);
      expect(p['height_cm'], isA<double>());
      expect(p.containsKey('level'), isTrue);
    });
    test('refuses under 18, a foreign id and unknown choices', () {
      expect(
        () => clean(profilesTable, profile()..['birth_year'] = 2012),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        () => clean(profilesTable, profile(), id: newId()),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        () => clean(profilesTable, profile()..['styles'] = ['chess']),
        throwsA(isA<InvalidRecord>()),
      );
    });
    test('checks measurement ranges by kind', () {
      Map<String, Object?> m(String kind, Object? v, [String? label]) => {
        'kind': kind,
        'value': v,
        'label': label,
        'measured_on': '2026-12-28',
        'measured_at': '2026-12-28T10:00:00.000Z',
      };
      expect(clean(measurementsTable, m('weight', 87))['value'], 87.0);
      expect(
        () => clean(measurementsTable, m('weight', 8700)),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        () => clean(measurementsTable, m('weight', double.nan)),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        () => clean(measurementsTable, m('custom', 17)),
        throwsA(isA<InvalidRecord>()),
      );
      expect(
        clean(measurementsTable, m('custom', 17, 'Wrist'))['label'],
        'Wrist',
      );
    });
    test('a target can be set for anything the app measures', () {
      Map<String, Object?> t(String kind, double start, double target) => {
        'kind': kind,
        'label': kind == 'custom' ? 'Wrist' : null,
        'start_value': start,
        'target_value': target,
        'set_at': '2026-12-28T10:00:00.000Z',
      };
      for (final k in MeasurementKind.values) {
        clean(targetsTable, t(k.wire, k.min, k.max));
        clean(targetsTable, t(k.wire, k.max, k.min));
        for (final bad in [
          t(k.wire, k.min, k.max + 1),
          t(k.wire, k.max + 1, k.min),
          t(k.wire, k.min, k.max)
            ..['label'] = k == MeasurementKind.custom ? null : 'Wrist',
        ]) {
          expect(
            () => clean(targetsTable, bad),
            throwsA(isA<InvalidRecord>()),
            reason: k.wire,
          );
        }
      }
    });
    test('error text never repeats the value', () {
      try {
        clean(profilesTable, profile()..['sex'] = 'secret-value');
        fail('should be refused');
      } on InvalidRecord catch (e) {
        expect(e.toString(), isNot(contains('secret-value')));
      }
    });
  });

  test('the winner does not depend on arrival order', () {
    final random = Random(1);
    Version any() => Version(
      editedAt: now.add(Duration(seconds: random.nextInt(3))),
      deleted: random.nextInt(4) == 0,
      data: {'value': random.nextInt(3)},
    );
    Object? key(Version v) => v.deleted ? 'deleted' : '${v.editedAt} ${v.data}';
    for (var i = 0; i < 2000; i++) {
      final versions = [any(), any(), any()];
      Version settle(List<Version> order) =>
          order.reduce((a, b) => incomingWins(a, b) ? b : a);
      final first = key(settle(versions));
      expect(key(settle(versions.reversed.toList())), first);
      expect(key(settle([versions[1], versions[2], versions[0]])), first);
    }
  });
}
