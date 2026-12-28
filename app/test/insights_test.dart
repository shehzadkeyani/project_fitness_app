import 'package:fitness_app/logic/insights.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goal progress works in both directions and stays in range', () {
    // The example in the product spec: 192 to 181 lb with a target of 175.
    expect(
      goalProgress(start: 192, target: 175, current: 181),
      closeTo(0.647, 0.001),
    );
    expect(goalProgress(start: 150, target: 160, current: 155), 0.5);
    expect(goalProgress(start: 192, target: 175, current: 195), 0);
    expect(goalProgress(start: 192, target: 175, current: 170), 1);
    expect(goalProgress(start: 175, target: 175, current: 175), 1);
    expect(goalProgress(start: 192, target: 175, current: null), isNull);
  });

  test('losing more than 2 lb a week gets a caution', () {
    String? warn(double target, DateTime by) => paceWarning(
      kind: MeasurementKind.weight,
      current: lbToKg(192),
      target: lbToKg(target),
      today: DateTime(2026, 12, 28, 22),
      by: by,
      units: UnitSystem.us,
    );
    expect(warn(182, DateTime(2027, 2, 1)), isNull); // Exactly 2 lb a week.
    expect(warn(182, DateTime(2027, 1, 31)), contains('at least 5 weeks'));
    expect(warn(200, DateTime(2027, 1, 1)), isNull);
  });

  test('trial days count down to zero', () {
    final end = formatInstant(DateTime.utc(2027, 1, 27, 10));
    expect(trialDaysLeft(end, DateTime.utc(2026, 12, 28, 10)), 30);
    expect(trialDaysLeft(end, DateTime.utc(2027, 1, 27, 9)), 1);
    expect(trialDaysLeft(end, DateTime.utc(2027, 1, 28)), 0);
  });
}
