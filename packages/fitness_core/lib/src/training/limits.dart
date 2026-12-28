import 'exercise.dart';

/// What a plan must work around. Kept on the device, and sent only to build
/// a plan. The server never stores it.
class HealthLimits {
  const HealthLimits({
    this.areas = const {},
    this.takeItEasy = false,
    this.pregnant = false,
  });

  /// Injured or painful areas, from [bodyAreas].
  final Set<String> areas;

  /// A heart condition, or a doctor has limited exercise.
  final bool takeItEasy;
  final bool pregnant;

  /// Returns null when [json] is not a valid answer.
  static HealthLimits? fromJson(Object? json) {
    if (json is! Map) return null;
    final areas = json['areas'],
        easy = json['easy'],
        pregnant = json['pregnant'];
    if (areas is! List || easy is! bool || pregnant is! bool) return null;
    if (!areas.every(bodyAreas.contains)) return null;
    return HealthLimits(
      areas: areas.cast<String>().toSet(),
      takeItEasy: easy,
      pregnant: pregnant,
    );
  }

  Map<String, Object?> toJson() => {
    'areas': areas.toList()..sort(),
    'easy': takeItEasy,
    'pregnant': pregnant,
  };

  bool allows(Exercise e) =>
      !e.strains.any(areas.contains) &&
      (!takeItEasy || e.gentle) &&
      (!pregnant || e.pregnancySafe);
}

/// Everything about a person that decides which exercises suit them.
class Suitability {
  const Suitability({
    required this.level,
    required this.gear,
    this.limits = const HealthLimits(),
  });
  final int level;
  final Set<String> gear;
  final HealthLimits limits;

  bool allows(Exercise e) =>
      e.level <= level &&
      (e.gear.isEmpty ||
          gear.contains('full_gym') ||
          e.gear.any(gear.contains)) &&
      limits.allows(e);
}
