import 'dart:math';

/// The energy balance model of Hall and others (Lancet, 2011), with the values
/// from its web appendix. It is the kind of model behind the NIH Body Weight
/// Planner. Training muscle and the personal correction are our additions.
/// Units: kg, meters, kcal, days.
///
/// `test/prediction/reference.py` is the same model in Python. The tests fail
/// when the two differ by more than 0.01 kg.
const predictionEngineVersion = 1;

const _rhoF = 9440.727, _rhoL = 1816.444, _rhoG = 4206.501;
const _gammaF = 3.107075, _gammaL = 21.98853;
const _etaF = 179.2543, _etaL = 229.4455;
const _tef = 0.10, _adapt = 0.14, _adaptDays = 14.0;
const _sodiumPerLiter = 3220.0, _sodiumLoss = 3000.0, _sodiumCarbs = 4000.0;
const _glycogen = 0.5, _waterPerGlycogen = 3.7;
const _c = 10.4 * _rhoL / _rhoF;

/// Who the prediction is for, on the day it starts.
class Body {
  const Body({
    required this.female,
    required this.age,
    required this.heightM,
    required this.weightKg,
    required this.activity,
    this.fatPercent,
  });
  final bool female;
  final double age;
  final double heightM;
  final double weightKg;

  /// All energy burned before the plan, as a multiple of resting.
  final double activity;

  /// Null uses the average for this age, sex and size.
  final double? fatPercent;

  double get resting =>
      9.99 * weightKg + 625 * heightM - 4.92 * age + (female ? -161 : 5);

  /// What was burned, and eaten, before the plan.
  double get maintenance => resting * activity;

  double get fatKg {
    if (fatPercent case final percent?) return weightKg * percent / 100;
    final (a, b) = female ? (39.96, 102.01) : (37.31, 103.94);
    final percent = 0.14 * age + a * log(weightKg / pow(heightM, 2)) - b;
    // The formula leaves its range for very lean people.
    return weightKg * percent.clamp(female ? 10.0 : 4.0, 70.0) / 100;
  }
}

/// What changes when the plan starts.
class PlanChange {
  const PlanChange({
    this.intake = 0,
    this.activity = 0,
    this.musclePerDay = 0,
    this.carbShare = 0.5,
    this.correction = 0,
  });

  /// Planned calories less [Body.maintenance], a day.
  final double intake;

  /// Extra exercise, in kcal a day for each kg of body weight.
  final double activity;

  /// Muscle gained from training at first, in kg a day. It fades.
  final double musclePerDay;

  /// Of the planned calories.
  final double carbShare;

  /// Extra kcal burned a day, found from the person's own weigh-ins.
  final double correction;

  PlanChange corrected(double kcal) => PlanChange(
    intake: intake,
    activity: activity,
    musclePerDay: musclePerDay,
    carbShare: carbShare,
    correction: correction + kcal,
  );
}

typedef DayState = ({double weight, double fat});

typedef _State = (double f, double l, double g, double e, double at);

/// Weight and fat on each day from 0 to [days], in one-day steps (4th order
/// Runge-Kutta). [stopWhen] ends it early, without the day that it is true for.
List<DayState> simulate(
  Body body,
  PlanChange plan,
  int days, {
  bool Function(DayState day)? stopWhen,
}) {
  const muscleFades = 540.0;
  final fat0 = body.fatKg, lean0 = body.weightKg - fat0;
  final intake0 = body.maintenance, intake = intake0 + plan.intake;
  final delta = body.resting * ((1 - _tef) * body.activity - 1) / body.weightKg;
  final k = intake0 - _gammaF * fat0 - _gammaL * lean0 - delta * body.weightKg;
  final carbs0 = 0.5 * intake0, carbs = plan.carbShare * intake;
  final kg = carbs0 / (_glycogen * _glycogen);
  // Sodium goes up and down with the amount of food.
  final sodium = 4000 * plan.intake / intake0;

  double weightOf(_State s) =>
      s.$1 + s.$2 + _waterPerGlycogen * (s.$3 - _glycogen) + s.$4;

  _State slope(double t, _State s) {
    final (f, l, g, e, at) = s;
    final dg = (carbs - kg * g * g) / _rhoG;
    final de =
        (sodium - _sodiumLoss * e - _sodiumCarbs * (1 - carbs / carbs0)) /
        _sodiumPerLiter;
    final dat = (_adapt * plan.intake - at) / _adaptDays;
    final m = plan.musclePerDay * exp(-t / muscleFades);
    final part = _c / (_c + f);
    final burned =
        k +
        _gammaF * f +
        _gammaL * l +
        (delta + plan.activity) * weightOf(s) +
        _tef * plan.intake +
        at +
        plan.correction;
    // Building tissue costs energy in proportion to the change itself, so the
    // balance is solved for instead of added up.
    final balance =
        (intake - burned - _rhoG * dg - _etaL * m + _etaF * _rhoL * m / _rhoF) /
        (1 + _etaF * (1 - part) / _rhoF + _etaL * part / _rhoL);
    return (
      ((1 - part) * balance - _rhoL * m) / _rhoF,
      part * balance / _rhoL + m,
      dg,
      de,
      dat,
    );
  }

  _State move(_State s, _State by, double h) => (
    s.$1 + h * by.$1,
    s.$2 + h * by.$2,
    s.$3 + h * by.$3,
    s.$4 + h * by.$4,
    s.$5 + h * by.$5,
  );

  final result = <DayState>[];
  _State s = (fat0, lean0, _glycogen, 0, 0);
  for (var d = 0; d <= days; d++) {
    final day = (weight: weightOf(s), fat: s.$1);
    if (d > 0 && (stopWhen?.call(day) ?? false)) break;
    result.add(day);
    final t = d.toDouble();
    final a = slope(t, s);
    final b = slope(t + 0.5, move(s, a, 0.5));
    final c = slope(t + 0.5, move(s, b, 0.5));
    final e = slope(t + 1, move(s, c, 1));
    s = move(move(move(move(s, a, 1 / 6), b, 1 / 3), c, 1 / 3), e, 1 / 6);
  }
  return result;
}

/// How much one weigh-in differs from the real trend, in kg. My guess.
const _dailySwing = 0.8;

/// The spread of energy needs between similar people, from the study.
double usualDoubt(Body body) => 0.05 * body.maintenance;

/// The correction that best explains [weighIns] (days since the start), and
/// how much doubt about it is left. It starts from none and moves only as far
/// as the weigh-ins support.
({double correction, double doubt}) recalibrate(
  Body body,
  PlanChange plan,
  List<({int day, double kg})> weighIns,
) {
  final prior = usualDoubt(body);
  if (weighIns.isEmpty) return (correction: 0, doubt: prior);
  final last = weighIns.map((w) => w.day).reduce(max);
  List<DayState> run(double x) => simulate(body, plan.corrected(x), last);
  double cost(double x) {
    final days = run(x);
    return pow(x / prior, 2) +
        weighIns.fold(
          0.0,
          (sum, w) => sum + pow((days[w.day].weight - w.kg) / _dailySwing, 2),
        );
  }

  var low = -4 * prior, high = 4 * prior;
  for (var i = 0; i < 40; i++) {
    final a = low + (high - low) * 0.382, b = low + (high - low) * 0.618;
    if (cost(a) < cost(b)) {
      high = b;
    } else {
      low = a;
    }
  }
  final best = (low + high) / 2;
  final up = run(best + 10), down = run(best - 10);
  final information = weighIns.fold(1 / (prior * prior), (sum, w) {
    final perKcal = (up[w.day].weight - down[w.day].weight) / 20;
    return sum + pow(perKcal / _dailySwing, 2);
  });
  return (correction: best, doubt: 1 / sqrt(information));
}
