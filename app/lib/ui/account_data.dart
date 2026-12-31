import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../config.dart';
import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/custom_plans.dart';
import '../logic/insights.dart';
import '../logic/training.dart';
import '../reminders/reminders.dart';
import '../sync/sync_engine.dart';

/// The signed-in person's records, kept up to date for every screen.
class AccountData extends ChangeNotifier {
  AccountData(this.account) {
    void follow<T>(Stream<T> stream, void Function(T value) set) {
      final index = _received++;
      _subscriptions.add(
        stream.listen((value) {
          set(value);
          _own = null;
          _arrived.add(index);
          notifyListeners();
        }),
      );
    }

    follow(store.watchProfile(), (v) {
      profile = v;
      store.useTimeZone(v?.timeZone);
      _clock = _readClock();
    });
    follow(store.watchGoal(), (v) {
      goal = v;
      if (v?.targetKind != null) unawaited(store.moveGoalTarget(v!));
    });
    follow(store.watchTargets(), (v) => targets = currentTargets(v));
    follow(store.watchMeasurements(), (v) => measurements = v);
    // Far enough back to show last week, and for lifts to find their last
    // sessions. Older records stay on the device and are read when needed.
    final today = store.now();
    final lastWeek = formatDate(
      weekStart(today).subtract(const Duration(days: 7)),
    );
    final halfYear = formatInstant(today.subtract(const Duration(days: 183)));
    follow(store.watchPlans(), (v) => plans = v);
    follow(store.watchSessions(lastWeek), (v) => suggestedSessions = v);
    follow(store.watchPlanItems(lastWeek), (v) {
      final bySession = <String, List<PlanItem>>{};
      for (final i in v) {
        (bySession[i.planSessionId] ??= []).add(i);
      }
      _suggestedItems = bySession;
    });
    follow(store.watchWorkouts(), (v) => workouts = v);
    follow(store.watchSets(halfYear), (v) => sets = v);
    follow(store.watchLimits(), (v) => limits = v);
    follow(store.watchFoodLimits(), (v) => foodLimits = v);
    follow(
      store.watchReminders(),
      (v) => reminders = ReminderSettings.parse(v),
    );
    follow(store.watchReplan(PlanKind.workouts), (v) => replanDue = v);
    follow(store.watchReplan(PlanKind.meals), (v) => mealReplanDue = v);
    follow(store.watchMealPlans(), (v) => mealPlans = v);
    follow(store.watchPlanMeals(lastWeek), (v) => suggestedMeals = v);
    follow(
      store.watchFoodLogs(
        formatDate(DateTime(today.year, today.month, today.day - 35)),
      ),
      (v) => foodLogs = v,
    );
    follow(store.watchFavorites(), (v) => favorites = v);
    follow(store.watchCustomFoods(), (v) => customFoods = v);
    follow(store.watchWater(lastWeek), (v) => water = v);
    follow(store.watchCustomPlans(), (v) => customPlans = v);
    follow(store.watchCustomWorkouts(), (v) => customWorkouts = v);
    follow(store.watchCustomExercises(), (v) {
      final byWorkout = <String, List<CustomExercise>>{};
      for (final e in v) {
        (byWorkout[e.customWorkoutId] ??= []).add(e);
      }
      customExercises = byWorkout;
    });
    follow(store.watchCustomPlanFoods(), (v) => customPlanFoods = v);
    follow(store.watchPlanChoice(), (v) => planChoice = v);
    follow(store.watchPredictions(), (v) => predictions = v);
    follow(store.watchConsents(), (v) => consents = v);
    follow(store.watchEntitlement(), (v) => entitlement = v);
    follow(store.watchOutbox(), (v) => outbox = v);
    sync.phase.addListener(_phaseChanged);
    for (final k in PlanKind.values) {
      account.plans.phaseOf(k).addListener(notifyListeners);
    }
    account.content.addListener(notifyListeners);
    unawaited(_checkSynced());
    // If the account closes meanwhile, the next start does it.
    unawaited(closeAbandoned(store).catchError((_) {}));
  }

  final Account account;
  LocalStore get store => account.store;
  SyncEngine get sync => account.sync;

  Profile? profile;
  Goal? goal;

  /// One for each thing measured, in the order the app lists measurements.
  Map<SeriesKey, Target> targets = const {};

  /// Newest first.
  List<Measurement> measurements = const [];
  List<Plan> plans = const [];

  /// What the server suggested, from last week on, in order.
  List<PlanSession> suggestedSessions = const [];
  Map<String, List<PlanItem>> _suggestedItems = const {};

  /// The sessions to follow, from last week on, in order: the suggested ones,
  /// or those of the person's own plan from the day it was chosen.
  List<PlanSession> get sessions => _following.sessions;

  /// The exercises of each session, by session id.
  Map<String, List<PlanItem>> get items => _following.items;

  /// Whether the server planned [item], so that it can be swapped.
  bool isSuggested(PlanItem item) =>
      _suggestedItems[item.planSessionId]?.any((i) => i.id == item.id) ?? false;

  /// The exercises of a suggested session.
  List<PlanItem> suggestedItemsOf(String sessionId) =>
      _suggestedItems[sessionId] ?? const [];

  /// In the order they were made.
  List<CustomPlan> customPlans = const [];
  List<CustomWorkout> customWorkouts = const [];

  /// By workout.
  Map<String, List<CustomExercise>> customExercises = const {};
  List<CustomPlanFood> customPlanFoods = const [];
  PlanChoice? planChoice;

  /// Newest first.
  List<SavedPrediction> predictions = const [];

  /// The person's own plan that is followed now, or null for the suggested one.
  CustomPlan? get ownPlan =>
      customPlans.where((p) => p.id == planChoice?.customPlanId).firstOrNull;
  List<CustomWorkout> workoutsOf(String planId) => [
    for (final w in customWorkouts)
      if (w.customPlanId == planId) w,
  ];
  List<CustomPlanFood> foodsOf(String planId) => [
    for (final f in customPlanFoods)
      if (f.customPlanId == planId) f,
  ];

  /// Whether [day] is trained by the person's own plan. A plan without
  /// workouts leaves the suggested ones in place, and the same goes for food.
  bool ownWorkoutsOn(String day) =>
      _isOwn(day) && workoutsOf(ownPlan!.id).isNotEmpty;
  bool ownFoodOn(String day) => _isOwn(day) && foodsOf(ownPlan!.id).isNotEmpty;
  bool _isOwn(String day) =>
      ownPlan != null && day.compareTo(planChoice!.startedOn) >= 0;

  ({List<PlanSession> sessions, Map<String, List<PlanItem>> items})? _own;
  ({List<PlanSession> sessions, Map<String, List<PlanItem>> items})
  get _following => _own ??= _follow();

  ({List<PlanSession> sessions, Map<String, List<PlanItem>> items}) _follow() {
    final suggested = (sessions: suggestedSessions, items: _suggestedItems);
    final own = ownPlan;
    final mine = own == null ? const <CustomWorkout>[] : workoutsOf(own.id);
    if (mine.isEmpty) return suggested;
    final started = parseDate(planChoice!.startedOn)!;
    final thisWeek = weekStart(store.now());
    final lastWeek = thisWeek.subtract(const Duration(days: 7));
    final made = sessionsOf(
      mine,
      customExercises,
      from: started.isAfter(lastWeek) ? started : lastWeek,
      to: thisWeek.add(const Duration(days: 13)),
      level: suits.level,
      limits: suits.limits,
    );
    final begun = {for (final w in workouts) w.planSessionId};
    return (
      sessions: [
        // What came before the switch, or was already under way, stays.
        for (final s in suggestedSessions)
          if (s.day.compareTo(planChoice!.startedOn) < 0 ||
              begun.contains(s.id))
            s.copyWith(
              planId: ownWeekId(own!.id, weekStart(DateTime.parse(s.day))),
            ),
        ...made.sessions,
      ]..sort((a, b) => a.day.compareTo(b.day)),
      items: {..._suggestedItems, ...made.items},
    );
  }

  /// Whether plans of one's own and predictions can be made. True until this
  /// device has heard about the subscription.
  bool get canBuildPlans => switch (entitlement) {
    null => true,
    final e => hasPaidAccess({
      'status': e.status,
      'trial_ends_at': e.trialEndsAt,
      'renews_at': e.renewsAt,
    }, store.now()),
  };

  /// Whether they pay now, or were given a subscription.
  bool get isSubscribed =>
      const {'active', 'grace'}.contains(entitlement?.status) && canBuildPlans;

  /// Null when they subscribed at some time, so days left mean nothing.
  int? get freeDaysLeft => switch (entitlement) {
    final e? when e.status == 'trial' => trialDaysLeft(
      e.trialEndsAt,
      store.now(),
    ),
    _ => null,
  };

  /// Why the paid parts are closed.
  String get closedBecause => entitlement?.status == 'trial'
      ? 'Your free month has ended.'
      : 'Your subscription has ended.';

  /// Newest first.
  List<WorkoutLog> workouts = const [];

  /// From the last half year, oldest first.
  List<WorkoutSet> sets = const [];

  /// Null until answered on this device.
  HealthLimits? limits;
  ReminderSettings reminders = const ReminderSettings({});
  bool replanDue = false;

  /// Null until answered on this device.
  FoodLimits? foodLimits;
  bool mealReplanDue = false;
  List<MealPlan> mealPlans = const [];

  /// What the server suggested, from last week on, in the order they are eaten.
  List<PlanMeal> suggestedMeals = const [];

  /// The suggested meals to follow. None on days when the person's own plan
  /// says what to eat, except those already ticked.
  List<PlanMeal> get planMeals {
    if (ownPlan == null) return suggestedMeals;
    final eaten = {for (final l in foodLogs) l.planMealId};
    return [
      for (final m in suggestedMeals)
        if (!ownFoodOn(m.day) || eaten.contains(m.id)) m,
    ];
  }

  /// From the last five weeks, oldest first.
  List<FoodLog> foodLogs = const [];
  List<Favorite> favorites = const [];
  List<CustomFood> customFoods = const [];

  /// From last week on, oldest first.
  List<WaterLog> water = const [];

  /// Null until the person has said how they like to train.
  TrainingSettings? get training => TrainingSettings.from(
    goal: goal?.type,
    styles: profile?.styles,
    planDays: profile?.planDays,
    minutes: profile?.sessionMinutes,
    level: profile?.level,
    equipment: profile?.equipment,
    gymProgram: profile?.gymProgram,
  );

  Suitability get suits => Suitability(
    level: training?.level ?? 1,
    gear: training?.gear ?? const {},
    limits: limits ?? const HealthLimits(),
  );

  List<Consent> consents = const [];
  Entitlement? entitlement;
  List<OutboxEntry> outbox = const [];

  /// Whether this device has read the account from the server at least once.
  bool hasSynced = false;

  final _subscriptions = <StreamSubscription<void>>[];
  final _arrived = <int>{};
  int _received = 0;
  bool _checked = false;
  bool _disposed = false;

  late (String, Duration) _clock = _readClock();
  (String, Duration) _readClock() {
    final now = store.now();
    return (formatDate(now), now.timeZoneOffset);
  }

  /// Draws everything again when a new day has begun or the clock moved.
  /// Returns whether it had.
  bool checkClock() {
    final clock = _readClock();
    if (clock == _clock) return false;
    _clock = clock;
    _own = null;
    notifyListeners();
    return true;
  }

  bool get isReady => _checked && _arrived.length == _received;

  UnitSystem get units =>
      profile?.units == 'metric' ? UnitSystem.metric : UnitSystem.us;

  Consent? _current(String purpose) => consents
      .where(
        (c) =>
            c.purpose == purpose &&
            c.wordingVersion == consentVersion &&
            c.withdrawnAt == null,
      )
      .firstOrNull;

  Consent? get healthConsent => _current('health_data');
  bool get hasAgreed => healthConsent != null && _current('terms') != null;

  Future<void> _checkSynced() async {
    hasSynced = await sync.hasSynced();
    _checked = true;
    if (!_disposed) notifyListeners();
  }

  void _phaseChanged() {
    if (!hasSynced && sync.phase.value != SyncPhase.syncing) {
      unawaited(_checkSynced());
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    sync.phase.removeListener(_phaseChanged);
    for (final k in PlanKind.values) {
      account.plans.phaseOf(k).removeListener(notifyListeners);
    }
    account.content.removeListener(notifyListeners);
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }
}

/// Makes [AccountData] and [AppState] available to the screens below it.
class AccountScope extends InheritedNotifier<AccountData> {
  const AccountScope({
    super.key,
    required this.app,
    required AccountData data,
    required super.child,
  }) : super(notifier: data);
  final AppState app;

  static AccountData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>()!.notifier!;
  static AppState appOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AccountScope>()!.app;
}
