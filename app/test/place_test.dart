import 'package:drift/native.dart';
import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/logic/place.dart';
import 'package:fitness_app/reminders/reminders.dart';
import 'package:fitness_app/ui/labels.dart';
import 'package:fitness_app/ui/measure_form.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Evening in New York, and already the next morning in Karachi.
  final moment = DateTime.utc(2026, 12, 31, 2, 16);

  test('every place has a clock the app and server accept', () {
    expect({for (final c in countries) c.code}, hasLength(countries.length));
    for (final c in countries) {
      expect(c.places, isNotEmpty, reason: c.name);
      for (final p in c.places) {
        expect(locationOf(p.zone), isNotNull, reason: p.zone);
        expect(p.zone.length, lessThanOrEqualTo(40));
      }
    }
  });

  test('the same moment has a different date in different countries', () {
    String dateIn(String zone) => longDate(timeIn(zone, moment));
    expect(dateIn('Asia/Karachi'), 'Thursday, December 31, 2026');
    expect(dateIn('America/New_York'), 'Wednesday, December 30, 2026');
    final earlier = DateTime.utc(2026, 12, 31, 10, 30);
    expect(
      [
        for (final zone in [
          'Pacific/Pago_Pago',
          'Europe/London',
          'Pacific/Kiritimati',
        ])
          formatDate(timeIn(zone, earlier)),
      ],
      ['2026-12-30', '2026-12-31', '2027-01-01'],
    );
  });

  test('in a country with several clocks, the device says which', () {
    final us = countryOf('US')!;
    final own = deviceOffset;
    addTearDown(() => deviceOffset = own);
    Place? on(String zone) {
      deviceOffset = (t) => timeIn(zone, t).timeZoneOffset;
      return placeFor(us, moment);
    }

    expect(on('America/Detroit')!.cities, contains('New York'));
    // The same time in winter, but only one of them changes its clocks.
    expect(on('America/Denver')!.cities, contains('Denver'));
    expect(on('America/Phoenix')!.cities, contains('Phoenix'));
    expect(on('Asia/Karachi'), isNull);
    // One clock in the whole country needs no question, wherever the device is.
    expect(placeFor(countryOf('PK')!, moment)!.zone, 'Asia/Karachi');
  });

  test('countries are found by the names people use', () {
    String? first(String query) => findCountries(query).firstOrNull?.code;
    expect(first('pak'), 'PK');
    expect(first('usa'), 'US');
    expect(first('UK'), 'GB');
    expect(first('Emirates'), 'AE');
    expect(first('zz'), isNull);
    expect(findCountries(''), hasLength(countries.length));
  });

  test('days and reminders follow the chosen place', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = LocalStore(db, userId: newId(), now: () => moment);
    store.useTimeZone('America/New_York');
    expect(formatDate(store.now()), '2026-12-30');
    expect(formatInstant(store.now()), formatInstant(moment));
    expect(store.dayOf('2027-01-30T03:00:00.000Z'), '2027-01-29');
    // Midday there, for a reading of an earlier day.
    expect(
      formatInstant(timeOn(DateTime(2026, 12, 28), store.now())),
      '2026-12-28T17:00:00.000Z',
    );

    List<String> foodReminders() => [
      for (final r in remindersAhead(
        const ReminderSettings({ReminderKind.food: 20 * 60}),
        now: store.now(),
        sessions: const [],
        workouts: const [],
        foodLogs: const [],
        weighed: null,
        measured: null,
      ).take(2))
        formatInstant(r.at),
    ];
    // 8 in the evening in New York is over, and in Karachi still to come.
    expect(foodReminders(), [
      '2027-01-01T01:00:00.000Z',
      '2027-01-02T01:00:00.000Z',
    ]);
    store.useTimeZone('Asia/Karachi');
    expect(formatDate(store.now()), '2026-12-31');
    expect(foodReminders(), [
      '2026-12-31T15:00:00.000Z',
      '2027-01-01T15:00:00.000Z',
    ]);
  });

  test('a reminder keeps its time of day when the clocks change', () {
    final times = [
      for (final r in remindersAhead(
        const ReminderSettings({ReminderKind.food: 20 * 60}),
        now: timeIn('America/New_York', DateTime.utc(2027, 3, 13, 15)),
        sessions: const [],
        workouts: const [],
        foodLogs: const [],
        weighed: null,
        measured: null,
      ).take(2))
        formatInstant(r.at),
    ];
    expect(times, ['2027-03-14T01:00:00.000Z', '2027-03-15T00:00:00.000Z']);
  });
}
