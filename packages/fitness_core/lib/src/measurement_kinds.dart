import 'units.dart';

/// What a stored measurement value is counted in.
enum Quantity { mass, length, percent, beatsPerMinute }

enum MeasurementKind {
  weight(
    'weight',
    'Weight',
    Quantity.mass,
    20,
    400,
    'Same time of day, before eating if you can.',
  ),
  chest(
    'chest',
    'Chest',
    Quantity.length,
    40,
    250,
    'Around the fullest part, arms relaxed.',
  ),
  belly(
    'belly',
    'Belly',
    Quantity.length,
    40,
    250,
    'Around the belly button, after breathing out.',
  ),
  waist(
    'waist',
    'Waist',
    Quantity.length,
    40,
    250,
    'Around the narrowest part, above the belly button.',
  ),
  hips(
    'hips',
    'Hips',
    Quantity.length,
    40,
    250,
    'Around the widest part, feet together.',
  ),
  shoulders(
    'shoulders',
    'Shoulders',
    Quantity.length,
    50,
    250,
    'Around the widest part, arms at your sides.',
  ),
  neck(
    'neck',
    'Neck',
    Quantity.length,
    20,
    80,
    'Just below the Adam’s apple, tape sloping slightly down at the front.',
  ),
  upperArm(
    'upper_arm',
    'Upper arm',
    Quantity.length,
    10,
    100,
    'Halfway between shoulder and elbow, same arm each time.',
  ),
  forearm(
    'forearm',
    'Forearm',
    Quantity.length,
    10,
    70,
    'Around the widest part below the elbow.',
  ),
  thigh(
    'thigh',
    'Thigh',
    Quantity.length,
    20,
    150,
    'Halfway between hip and knee, same leg each time.',
  ),
  calf(
    'calf',
    'Calf',
    Quantity.length,
    15,
    90,
    'Around the widest part, standing.',
  ),
  bodyFat(
    'body_fat',
    'Body fat',
    Quantity.percent,
    2,
    75,
    'From a scan, calipers or a smart scale.',
  ),
  restingHeartRate(
    'resting_heart_rate',
    'Resting heart rate',
    Quantity.beatsPerMinute,
    25,
    200,
    'After sitting still for 5 minutes.',
  ),
  custom(
    'custom',
    'Custom',
    Quantity.length,
    0.1,
    300,
    'Measure the same spot each time.',
  );

  const MeasurementKind(
    this.wire,
    this.label,
    this.quantity,
    this.min,
    this.max,
    this.howTo,
  );

  /// The name used in storage and in the API. Never change one.
  final String wire;
  final String label;
  final Quantity quantity;

  /// Accepted range in metric units, wide enough for any adult.
  final double min;
  final double max;
  final String howTo;

  static MeasurementKind? fromWire(Object? wire) {
    for (final kind in values) {
      if (kind.wire == wire) return kind;
    }
    return null;
  }
}

String unitLabel(Quantity quantity, UnitSystem units) => switch (quantity) {
  Quantity.mass => units == UnitSystem.us ? 'lb' : 'kg',
  Quantity.length => units == UnitSystem.us ? 'in' : 'cm',
  Quantity.percent => '%',
  Quantity.beatsPerMinute => 'bpm',
};

double toDisplay(double stored, Quantity quantity, UnitSystem units) =>
    units == UnitSystem.metric
    ? stored
    : switch (quantity) {
        Quantity.mass => kgToLb(stored),
        Quantity.length => cmToInches(stored),
        _ => stored,
      };

double fromDisplay(double shown, Quantity quantity, UnitSystem units) =>
    units == UnitSystem.metric
    ? shown
    : switch (quantity) {
        Quantity.mass => lbToKg(shown),
        Quantity.length => inchesToCm(shown),
        _ => shown,
      };

String formatValue(double stored, Quantity quantity, UnitSystem units) {
  final number = formatNumber(toDisplay(stored, quantity, units));
  final unit = unitLabel(quantity, units);
  return quantity == Quantity.percent ? '$number$unit' : '$number $unit';
}
