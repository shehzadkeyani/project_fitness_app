import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import '../logic/place.dart';

/// What the app can remind of. The texts never say anything about the person,
/// because they show on a locked screen.
enum ReminderKind {
  workout(
    'Workouts',
    'On days with a workout in your plan',
    (7, 30),
    'Time for today’s workout',
    'It is ready when you are.',
  ),
  food(
    'Food log',
    'In the evening, on days you logged nothing',
    (20, 0),
    'What did you eat today?',
    'Logging a day takes about a minute.',
  ),
  weigh(
    'Weekly weigh-in',
    'A week after your last one',
    (7, 0),
    'Time for your weigh-in',
    'Same time of day, before breakfast.',
  ),
  tape(
    'Measurements',
    '2 weeks after your last ones',
    (9, 0),
    'Time to measure',
    'It takes a tape and two minutes.',
  ),
  week(
    'Next week’s plan',
    'On Sundays',
    (18, 0),
    'See your next week',
    'A look on Sunday evening makes Monday easier.',
  );

  const ReminderKind(this.label, this.when, this.usual, this.title, this.body);
  final String label;
  final String when;

  /// The hour and minute offered first.
  final (int, int) usual;
  final String title;
  final String body;
}

/// The reminders that are on, with their time in minutes after midnight.
class ReminderSettings {
  const ReminderSettings(this.times);
  final Map<ReminderKind, int> times;

  static ReminderSettings parse(String? saved) {
    if (saved == null) return const ReminderSettings({});
    final json = jsonDecode(saved) as Map<String, Object?>;
    return ReminderSettings({
      for (final k in ReminderKind.values)
        if (json[k.name] case final int at) k: at,
    });
  }

  String get saved =>
      jsonEncode({for (final e in times.entries) e.key.name: e.value});

  ReminderSettings change(ReminderKind kind, int? at) => ReminderSettings({
    for (final k in ReminderKind.values) k: ?(k == kind ? at : times[k]),
  });
}

typedef Reminder = ({ReminderKind kind, DateTime at});

/// How far ahead reminders are set. iPhones hold no more than 64 at a time.
const _daysAhead = 10;

/// The reminders to set now, soonest first. They are worked out again after
/// every change, so one for something already done goes away.
List<Reminder> remindersAhead(
  ReminderSettings settings, {
  required DateTime now,
  required Iterable<PlanSession> sessions,
  required Iterable<WorkoutLog> workouts,
  required Iterable<FoodLog> foodLogs,
  required Measurement? weighed,
  required Measurement? measured,
}) {
  final planned = {for (final s in sessions) s.day};
  final trained = {for (final w in workouts) w.performedOn};
  final logged = {for (final f in foodLogs) f.eatenOn};
  // Due after so many days, and then weekly until it is done.
  bool due(Measurement? last, int every, DateTime day) {
    final date = last == null ? null : parseDate(last.measuredOn);
    if (date == null) return day.weekday == DateTime.monday;
    final days = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(date).inDays;
    return days >= every && (days - every) % 7 == 0;
  }

  final found = <Reminder>[];
  for (var n = 0; n < _daysAhead; n++) {
    final day = DateTime.utc(now.year, now.month, now.day + n);
    final date = formatDate(day);
    for (final MapEntry(key: kind, value: minutes) in settings.times.entries) {
      final wanted = switch (kind) {
        ReminderKind.workout =>
          planned.contains(date) && !trained.contains(date),
        ReminderKind.food => !logged.contains(date),
        ReminderKind.weigh => due(weighed, weighEveryDays, day),
        ReminderKind.tape => due(measured, tapeEveryDays, day),
        ReminderKind.week => day.weekday == DateTime.sunday,
      };
      // Built from the calendar, so it stays right when the clocks change.
      final at = onClockOf(now, day.year, day.month, day.day, 0, minutes);
      if (wanted && at.isAfter(now)) found.add((kind: kind, at: at));
    }
  }
  return found..sort((a, b) => a.at.compareTo(b.at));
}
