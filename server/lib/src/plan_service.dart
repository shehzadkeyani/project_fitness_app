import 'package:fitness_core/fitness_core.dart';

import 'api_error.dart';
import 'sync_store.dart';

class PlanRequest {
  const PlanRequest({
    required this.week,
    required this.today,
    required this.limits,
    required this.rebuild,
  });

  factory PlanRequest.fromJson(Map<String, Object?> json) {
    final week = parseDate(json['week_start']),
        today = parseDate(json['today']);
    final limits = HealthLimits.fromJson(json['limits']);
    if (week == null || today == null || limits == null) {
      throw const ApiError(
        400,
        'invalid_request',
        'week_start, today and limits are needed',
      );
    }
    return PlanRequest(
      week: week,
      today: today,
      limits: limits,
      rebuild: json['rebuild'] == true,
    );
  }

  final DateTime week;

  /// The date where the person is, which the server cannot know.
  final DateTime today;

  /// Used to build this plan and then forgotten.
  final HealthLimits limits;
  final bool rebuild;
}

/// Refuses any week other than the ones that are planned on [today].
void checkPlanDates({
  required DateTime week,
  required DateTime today,
  required DateTime now,
}) {
  final serverDay = DateTime.utc(now.year, now.month, now.day);
  if (today.difference(serverDay).inDays.abs() > 1 ||
      !weeksToPlan(today).contains(week)) {
    throw const ApiError(
      400,
      'invalid_request',
      'Plans are made for this week, and from Friday for the next',
    );
  }
}

/// Refuses new plans once the trial or subscription is over.
Future<void> checkPlanAccess(RecordWriter records) async {
  final access = (await records.read(entitlementsTable)).single.data;
  final allowed = switch (access['status']) {
    'active' || 'grace' => true,
    'trial' => DateTime.parse(
      access['trial_ends_at']! as String,
    ).isAfter(records.now),
    _ => false,
  };
  if (!allowed) {
    throw const ApiError(
      402,
      'subscription_required',
      'New weekly plans need a subscription',
    );
  }
}

/// The type of the goal in use, the one chosen last.
Future<String?> currentGoal(RecordWriter records) async {
  final goals = await records.read(goalsTable);
  goals.sort((a, b) {
    final byTime = (b.data['activated_at']! as String).compareTo(
      a.data['activated_at']! as String,
    );
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  });
  return goals.firstOrNull?.data['type'] as String?;
}

/// How many past weeks count toward progress.
const _weeksBack = 26;

/// Builds the suggested training week.
class PlanService {
  const PlanService(this._store);
  final SyncStore _store;

  /// Makes the plan for a week, or finds the one already made. With `rebuild`
  /// the days still to come are planned again, and finished ones stay.
  Future<Map<String, Object?>> weekly(
    String userId,
    PlanRequest request,
  ) => _store.asWriter(userId, (records) async {
    final week = request.week, today = request.today;
    checkPlanDates(week: week, today: today, now: records.now);
    final planId = derivedId(userId, 'plan/${formatDate(week)}');
    final existing = await records.read(
      plansTable,
      where: 'id = @value::uuid',
      value: planId,
    );
    if (existing.isNotEmpty && !request.rebuild) {
      return {'plan_id': planId, 'created': false};
    }
    await checkPlanAccess(records);
    final settings = await _settings(records);
    final started = await records.read(
      workoutLogsTable,
      where: 'performed_on >= @value::date',
      value: formatDate(week.subtract(const Duration(days: 7 * _weeksBack))),
    );
    final logs = [
      for (final l in started)
        if (l.data['ended_at'] != null) l,
    ];
    final plans = await records.read(
      plansTable,
      where: 'week_start >= @value::date',
      value: formatDate(week.subtract(const Duration(days: 7 * _weeksBack))),
    );

    final done = [
      for (final log in logs)
        if (weekStart(parseDate(log.data['performed_on'])!) == week) log,
    ];
    final trainedToday = done.any(
      (l) => l.data['performed_on'] == formatDate(today),
    );
    // Read first, so that swaps in the days about to be replaced count too.
    final history = await _history(records, week, plans, logs);
    if (existing.isNotEmpty) {
      await _clearAhead(records, planId, today, started);
    }
    final sessions = planWeek(
      week: week,
      settings: settings,
      limits: request.limits,
      history: history,
      from: trainedToday ? today.add(const Duration(days: 1)) : today,
      done: [for (final l in done) TrainingKind.fromWire(l.data['kind'])!],
    );

    await records.save(plansTable, id: planId, {
      'source': 'suggested',
      'week_start': formatDate(week),
      'settings': settings.fingerprint,
      'rules_version': planRulesVersion,
    });
    for (final s in sessions) {
      final sessionId = await records.save(planSessionsTable, {
        'plan_id': planId,
        'day': formatDate(s.day),
        'kind': s.kind.wire,
        'title': s.title,
        'minutes': s.minutes,
      });
      for (final (position, item) in s.items.indexed) {
        await records.save(planItemsTable, {
          'plan_session_id': sessionId,
          'block': item.block,
          'position': position,
          'exercise_id': item.exercise.id,
          'sets': item.sets,
          'reps': item.reps,
          'seconds': item.seconds,
          'rest_seconds': item.rest,
          'swapped_from': item.swappedFrom,
        });
      }
    }
    return {'plan_id': planId, 'created': true};
  });

  Future<TrainingSettings> _settings(RecordWriter records) async {
    final profile = (await records.read(profilesTable)).firstOrNull?.data;
    final settings = trainingSettingsOf(profile, await currentGoal(records));
    if (settings == null) {
      throw const ApiError(
        409,
        'setup_needed',
        'Training style and days are needed first',
      );
    }
    return settings;
  }

  /// Removes the sessions from [today] on that nobody has started.
  Future<void> _clearAhead(
    RecordWriter records,
    String planId,
    DateTime today,
    List<RemoteRecord> started,
  ) async {
    final trained = {for (final l in started) l.data['plan_session_id']};
    final sessions = await records.read(
      planSessionsTable,
      where: 'plan_id = @value::uuid',
      value: planId,
    );
    for (final s in sessions) {
      if (trained.contains(s.id) ||
          (s.data['day']! as String).compareTo(formatDate(today)) < 0) {
        continue;
      }
      final items = await records.read(
        planItemsTable,
        where: 'plan_session_id = @value::uuid',
        value: s.id,
      );
      for (final item in items) {
        await records.remove(planItemsTable, item.id);
      }
      await records.remove(planSessionsTable, s.id);
    }
  }

  /// Reads progress from the weeks before [week], and every swap.
  Future<History> _history(
    RecordWriter records,
    DateTime week,
    List<RemoteRecord> plans,
    List<RemoteRecord> logs,
  ) async {
    final weekOfPlan = {
      for (final p in plans) p.id: parseDate(p.data['week_start'])!,
    };
    // Planned sessions, and what came of them, by kind and week.
    final planned = <TrainingKind, Map<DateTime, int>>{};
    final ratings = <TrainingKind, Map<DateTime, List<String?>>>{};
    final sessionWeek = <String, DateTime>{};
    for (final s in await records.read(planSessionsTable)) {
      final at = weekOfPlan[s.data['plan_id']];
      if (at == null) continue;
      sessionWeek[s.id] = at;
      final kind = TrainingKind.fromWire(s.data['kind'])!;
      (planned[kind] ??= {}).update(at, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final l in logs) {
      final at = weekStart(parseDate(l.data['performed_on'])!);
      final kind = TrainingKind.fromWire(l.data['kind'])!;
      ((ratings[kind] ??= {})[at] ??= []).add(l.data['rating'] as String?);
    }
    final steps = {
      for (final MapEntry(key: kind, value: weeks) in ratings.entries)
        kind: progressSteps(kind, [
          for (final MapEntry(key: at, value: list) in weeks.entries)
            if (at.isBefore(week))
              PastWeek(planned: planned[kind]?[at] ?? 0, ratings: list),
        ]),
    };

    final swapped = await records.read(
      planItemsTable,
      where: 'swapped_from is not null',
    );
    swapped.sort((a, b) => a.editedAt.compareTo(b.editedAt));
    return History(
      steps: steps,
      // The latest choice wins.
      swaps: {
        for (final i in swapped)
          if (sessionWeek.containsKey(i.data['plan_session_id']))
            i.data['swapped_from']! as String: i.data['exercise_id']! as String,
      },
    );
  }
}
