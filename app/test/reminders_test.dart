import 'package:fitness_app/data/database.dart';
import 'package:fitness_app/reminders/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Monday.
  final monday = DateTime(2026, 12, 28, 9);
  const all = ReminderSettings({
    ReminderKind.workout: 450,
    ReminderKind.food: 1200,
    ReminderKind.weigh: 420,
    ReminderKind.tape: 540,
    ReminderKind.week: 1080,
  });

  PlanSession session(String day) => PlanSession(
    id: day,
    editedAt: '',
    rev: 1,
    planId: 'p',
    day: day,
    kind: 'gym',
    title: 'Gym',
    minutes: 45,
  );
  Measurement measured(String day) => Measurement(
    id: day,
    editedAt: '',
    rev: 1,
    kind: 'weight',
    value: 80,
    measuredOn: day,
    measuredAt: '',
  );

  List<DateTime> times(
    ReminderKind kind, {
    ReminderSettings settings = all,
    List<PlanSession> sessions = const [],
    List<WorkoutLog> workouts = const [],
    Measurement? weighed,
    DateTime? now,
  }) => [
    for (final r in remindersAhead(
      settings,
      now: now ?? monday,
      sessions: sessions,
      workouts: workouts,
      foodLogs: const [],
      weighed: weighed,
      measured: null,
    ))
      if (r.kind == kind) r.at,
  ];

  test('workouts are reminded of on their days, unless done or past', () {
    final sessions = [
      session('2026-12-28'),
      session('2026-12-30'),
      session('2027-01-01'),
    ];
    expect(times(ReminderKind.workout, sessions: sessions), [
      DateTime(2026, 12, 30, 7, 30),
      DateTime(2027, 1, 1, 7, 30),
    ]);
    const done = WorkoutLog(
      id: 'w',
      editedAt: '',
      rev: 1,
      kind: 'gym',
      title: 'Gym',
      performedOn: '2026-12-30',
      startedAt: '',
    );
    expect(times(ReminderKind.workout, sessions: sessions, workouts: [done]), [
      DateTime(2027, 1, 1, 7, 30),
    ]);
  });

  test('a weigh-in is due after a week, then weekly', () {
    expect(times(ReminderKind.weigh, weighed: measured('2026-12-26')), [
      DateTime(2027, 1, 2, 7),
    ]);
    expect(times(ReminderKind.weigh, weighed: measured('2026-12-16')), [
      DateTime(2026, 12, 30, 7),
      DateTime(2027, 1, 6, 7),
    ]);
  });

  test('times stay the same on the clock when the clocks change', () {
    // The US moves its clocks on March 14, 2027.
    for (final at in times(ReminderKind.food, now: DateTime(2027, 3, 12))) {
      expect((at.hour, at.minute), (20, 0));
    }
  });

  test('stays under the 64 that an iPhone keeps, and shows no details', () {
    final found = remindersAhead(
      all,
      now: DateTime(2026, 12, 28),
      sessions: [for (var d = 28; d < 32; d++) session('2026-12-$d')],
      workouts: const [],
      foodLogs: const [],
      weighed: null,
      measured: null,
    );
    expect(found.length, lessThan(64));
    expect(found.first.at.isBefore(found.last.at), isTrue);
  });

  test('settings are kept, and an unknown one does no harm', () {
    final changed = ReminderSettings.parse(all.saved)
        .change(ReminderKind.food, null)
        .change(ReminderKind.week, 600);
    expect(changed.times.containsKey(ReminderKind.food), isFalse);
    expect(changed.times[ReminderKind.week], 600);
    expect(ReminderSettings.parse(null).times, isEmpty);
    expect(ReminderSettings.parse('{"sleep":60}').times, isEmpty);
  });
}
