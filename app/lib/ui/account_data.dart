import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../config.dart';
import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/insights.dart';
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
    follow(store.watchConsents(), (v) => consents = v);
    follow(store.watchEntitlement(), (v) => entitlement = v);
    follow(store.watchOutbox(), (v) => outbox = v);
    sync.phase.addListener(_phaseChanged);
    unawaited(_checkSynced());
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
