import 'package:fitness_core/fitness_core.dart';

import '../data/database.dart';

/// Suggested routine: weight every week, tape measurements every 2 weeks.
const weighEveryDays = 7;
const tapeEveryDays = 14;

/// Faster loss than this is flagged: 2 lb a week.
const fastestLossKgPerWeek = 2 * kgPerLb;

/// What a series of measurements is called: its kind, plus the person's own
/// name for custom ones.
typedef SeriesKey = ({MeasurementKind kind, String? label});

SeriesKey? seriesOf(Measurement m) {
  final kind = MeasurementKind.fromWire(m.kind);
  return kind == null ? null : (kind: kind, label: m.label);
}

String seriesName(SeriesKey key) => key.label ?? key.kind.label;

/// The newest reading of [kind]. [newestFirst] is every measurement.
Measurement? latestOf(List<Measurement> newestFirst, MeasurementKind kind) =>
    newestFirst.where((m) => m.kind == kind.wire).firstOrNull;

/// The newest reading of exactly [series], including custom ones.
Measurement? latestIn(List<Measurement> newestFirst, SeriesKey series) =>
    newestFirst.where((m) => seriesOf(m) == series).firstOrNull;

int compareSeries(SeriesKey a, SeriesKey b) => a.kind != b.kind
    ? a.kind.index - b.kind.index
    : (a.label ?? '').compareTo(b.label ?? '');

/// The target in use for each thing measured. [latestFirst] is every target.
Map<SeriesKey, Target> currentTargets(List<Target> latestFirst) {
  final found = <SeriesKey, Target>{};
  for (final t in latestFirst) {
    final kind = MeasurementKind.fromWire(t.kind);
    if (kind != null) found.putIfAbsent((kind: kind, label: t.label), () => t);
  }
  return {
    for (final key in found.keys.toList()..sort(compareSeries))
      key: found[key]!,
  };
}

/// The measurements worth offering first as targets for each goal.
const suggestedTargets = <String, List<MeasurementKind>>{
  'lose_fat': [
    MeasurementKind.weight,
    MeasurementKind.belly,
    MeasurementKind.waist,
    MeasurementKind.bodyFat,
  ],
  'build_muscle': [
    MeasurementKind.shoulders,
    MeasurementKind.chest,
    MeasurementKind.upperArm,
    MeasurementKind.weight,
  ],
  'tone_up': [
    MeasurementKind.belly,
    MeasurementKind.waist,
    MeasurementKind.bodyFat,
    MeasurementKind.upperArm,
  ],
  'get_stronger': [
    MeasurementKind.chest,
    MeasurementKind.upperArm,
    MeasurementKind.thigh,
    MeasurementKind.weight,
  ],
  'flexibility': [MeasurementKind.weight, MeasurementKind.waist],
  'stay_fit': [
    MeasurementKind.weight,
    MeasurementKind.waist,
    MeasurementKind.restingHeartRate,
  ],
};

const _muscles = {
  MeasurementKind.chest,
  MeasurementKind.shoulders,
  MeasurementKind.neck,
  MeasurementKind.upperArm,
  MeasurementKind.forearm,
  MeasurementKind.thigh,
  MeasurementKind.calf,
};

/// The direction to start from. The person can always change it.
bool usuallyIncreases(MeasurementKind kind, String? goalType) {
  final building = goalType == 'build_muscle' || goalType == 'get_stronger';
  if (kind == MeasurementKind.weight) return building;
  return _muscles.contains(kind) && (building || goalType == 'tone_up');
}

/// Growth in one body part cannot be forecast, so no date is asked for.
bool canHaveDate(MeasurementKind kind, {required bool increase}) =>
    !(increase && kind.quantity == Quantity.length);

/// Where progress counts from: the original start, unless the new target is
/// on the other side of it or it has already been passed.
double startFor({
  required double current,
  required double target,
  double? previousStart,
}) {
  if (previousStart == null) return current;
  return (target - previousStart).sign == (target - current).sign
      ? previousStart
      : current;
}

/// How far along the goal is, from 0 to 1, or null without enough readings.
double? goalProgress({
  required double? start,
  required double? target,
  required double? current,
}) {
  if (start == null || target == null || current == null) return null;
  if (start == target) return current == target ? 1 : 0;
  return ((current - start) / (target - start)).clamp(0, 1).toDouble();
}

/// A caution about the pace a weight target needs, or null when it is fine.
String? paceWarning({
  required MeasurementKind kind,
  required double current,
  required double target,
  required DateTime today,
  required DateTime by,
  required UnitSystem units,
}) {
  if (kind != MeasurementKind.weight || target >= current) return null;
  final weeks =
      DateTime.utc(
        by.year,
        by.month,
        by.day,
      ).difference(DateTime.utc(today.year, today.month, today.day)).inDays /
      7;
  final loss = current - target;
  if (weeks > 0 && loss / weeks <= fastestLossKgPerWeek + 1e-9) return null;
  final needed = (loss / fastestLossKgPerWeek).ceil();
  final pace = units == UnitSystem.us ? '2 lb' : '0.9 kg';
  return 'That date needs more than $pace a week, which is faster than is usually safe. '
      'Allow at least $needed ${needed == 1 ? 'week' : 'weeks'}.';
}

bool isDue(Measurement? last, int everyDays, DateTime today) {
  final date = last == null ? null : parseDate(last.measuredOn);
  if (date == null) return true;
  return DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).difference(date).inDays >=
      everyDays;
}

/// The newest tape measurement of any body part.
Measurement? latestTape(List<Measurement> newestFirst) => newestFirst
    .where((m) => MeasurementKind.fromWire(m.kind)?.quantity == Quantity.length)
    .firstOrNull;

int trialDaysLeft(String trialEndsAt, DateTime now) {
  final left = DateTime.parse(trialEndsAt).difference(now);
  return left.isNegative ? 0 : (left.inMinutes / (24 * 60)).ceil();
}

/// Entered body fat if there is any, otherwise the Navy tape estimate.
({double percent, bool estimated})? bodyFat(
  Profile profile,
  List<Measurement> newestFirst,
) {
  final entered = latestOf(newestFirst, MeasurementKind.bodyFat);
  if (entered != null) return (percent: entered.value, estimated: false);
  final female = profile.sex == 'female';
  final neck = latestOf(newestFirst, MeasurementKind.neck);
  final abdomen = latestOf(
    newestFirst,
    female ? MeasurementKind.waist : MeasurementKind.belly,
  );
  if (neck == null || abdomen == null) return null;
  final percent = navyBodyFat(
    female: female,
    heightCm: profile.heightCm,
    neckCm: neck.value,
    abdomenCm: abdomen.value,
    hipsCm: latestOf(newestFirst, MeasurementKind.hips)?.value,
  );
  return percent == null ? null : (percent: percent, estimated: true);
}
