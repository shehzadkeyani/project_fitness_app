/// How the gym sessions of a week are divided. Without one, the app picks what
/// fits the number of days.
enum GymProgram {
  doubleBodyPart('double_body_part'),
  pushPullLegs('push_pull_legs');

  const GymProgram(this.wire);
  final String wire;

  /// How many sessions it takes to train the whole body once.
  static const round = 3;

  static GymProgram? fromWire(Object? value) =>
      values.where((p) => p.wire == value).firstOrNull;
}
