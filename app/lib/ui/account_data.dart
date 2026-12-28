import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../config.dart';
import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/insights.dart';
import '../logic/training.dart';
import '../sync/sync_engine.dart';

/// The signed-in person's records, kept up to date for every screen.
class AccountData extends ChangeNotifier {
  AccountData(this.account) {
    void follow<T>(Stream<T> stream, void Function(T value) set) {
      final index = _received++;
      _subscriptions.add(
        stream.listen((value) {
          set(value);
          _arrived.add(index);
          notifyListeners();
        }),
      );
    }

    follow(store.watchProfile(), (v) => profile = v);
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
    follow(store.watchSessions(lastWeek), (v) => sessions = v);
    follow(store.watchPlanItems(lastWeek), (v) {
      final bySession = <String, List<PlanItem>>{};
      for (final i in v) {
        (bySession[i.planSessionId] ??= []).add(i);
      }
      items = bySession;
    });
    follow(store.watchWorkouts(), (v) => workouts = v);
    follow(store.watchSets(halfYear), (v) => sets = v);
    follow(store.watchLimits(), (v) => limits = v);
    follow(store.watchFoodLimits(), (v) => foodLimits = v);
    follow(store.watchReplan(PlanKind.workouts), (v) => replanDue = v);
    follow(store.watchReplan(PlanKind.meals), (v) => mealReplanDue = v);
    follow(store.watchMealPlans(), (v) => mealPlans = v);
    follow(store.watchPlanMeals(lastWeek), (v) => planMeals = v);
    follow(
      store.watchFoodLogs(
        formatDate(DateTime(today.year, today.month, today.day - 35)),
      ),
      (v) => foodLogs = v,
    );
    follow(store.watchFavorites(), (v) => favorites = v);
    follow(store.watchCustomFoods(), (v) => customFoods = v);
    follow(store.watchWater(lastWeek), (v) => water = v);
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

  /// From last week on, in order.
  List<PlanSession> sessions = const [];

  /// The exercises of each session, by session id.
  Map<String, List<PlanItem>> items = const {};

  /// Newest first.
  List<WorkoutLog> workouts = const [];

  /// From the last half year, oldest first.
  List<WorkoutSet> sets = const [];

  /// Null until answered on this device.
  HealthLimits? limits;
  bool replanDue = false;

  /// Null until answered on this device.
  FoodLimits? foodLimits;
  bool mealReplanDue = false;
  List<MealPlan> mealPlans = const [];

  /// From last week on, in the order they are eaten.
  List<PlanMeal> planMeals = const [];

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
