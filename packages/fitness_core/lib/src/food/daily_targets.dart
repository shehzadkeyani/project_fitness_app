import 'nutrients.dart';

/// What an upper limit counts. Ordinary food cannot go over the ones that are
/// about supplements or fortified food, so those give no warning.
enum LimitCovers { allFood, addedFormsOnly }

/// What a person needs of one nutrient in a day.
class DailyTarget {
  const DailyTarget({
    this.goal,
    this.stayUnder,
    this.upper,
    this.upperCovers = LimitCovers.allFood,
  });

  /// The amount to reach.
  final double? goal;

  /// The amount to stay below.
  final double? stayUnder;

  /// The Tolerable Upper Intake Level.
  final double? upper;
  final LimitCovers upperCovers;

  bool isOver(double amount) =>
      (stayUnder != null && amount > stayUnder!) ||
      (upper != null && upperCovers == LimitCovers.allFood && amount > upper!);
}

/// Columns: 18, 19 to 30, 31 to 50, 51 to 70, over 70. One value means the
/// same at every age.
///
/// Dietary Reference Intakes, National Academies: the RDA, or the Adequate
/// Intake where there is no RDA. Compared on December 28, 2026 with the tables
/// that the NIH Office of Dietary Supplements links to (NCBI Bookshelf
/// NBK56068 and NBK545442) and with Health Canada's copy of the same tables.
const _men = <Nutrient, List<double>>{
  Nutrient.fiber: [38, 38, 38, 30, 30],
  Nutrient.vitaminA: [900],
  Nutrient.vitaminC: [75, 90, 90, 90, 90],
  Nutrient.vitaminD: [15, 15, 15, 15, 20],
  Nutrient.vitaminE: [15],
  Nutrient.vitaminK: [75, 120, 120, 120, 120],
  Nutrient.thiamin: [1.2],
  Nutrient.riboflavin: [1.3],
  Nutrient.niacin: [16],
  Nutrient.b6: [1.3, 1.3, 1.3, 1.7, 1.7],
  Nutrient.b12: [2.4],
  Nutrient.folate: [400],
  Nutrient.calcium: [1300, 1000, 1000, 1000, 1200],
  Nutrient.iron: [11, 8, 8, 8, 8],
  Nutrient.magnesium: [410, 400, 420, 420, 420],
  Nutrient.zinc: [11],
  Nutrient.potassium: [3000, 3400, 3400, 3400, 3400],
  Nutrient.phosphorus: [1250, 700, 700, 700, 700],
  Nutrient.selenium: [55],
  Nutrient.omega3: [1.6],
};
const _women = <Nutrient, List<double>>{
  Nutrient.fiber: [26, 25, 25, 21, 21],
  Nutrient.vitaminA: [700],
  Nutrient.vitaminC: [65, 75, 75, 75, 75],
  Nutrient.vitaminD: [15, 15, 15, 15, 20],
  Nutrient.vitaminE: [15],
  Nutrient.vitaminK: [75, 90, 90, 90, 90],
  Nutrient.thiamin: [1, 1.1, 1.1, 1.1, 1.1],
  Nutrient.riboflavin: [1, 1.1, 1.1, 1.1, 1.1],
  Nutrient.niacin: [14],
  Nutrient.b6: [1.2, 1.3, 1.3, 1.5, 1.5],
  Nutrient.b12: [2.4],
  Nutrient.folate: [400],
  Nutrient.calcium: [1300, 1000, 1000, 1200, 1200],
  Nutrient.iron: [15, 18, 18, 8, 8],
  Nutrient.magnesium: [360, 310, 320, 320, 320],
  Nutrient.zinc: [9, 8, 8, 8, 8],
  Nutrient.potassium: [2300, 2600, 2600, 2600, 2600],
  Nutrient.phosphorus: [1250, 700, 700, 700, 700],
  Nutrient.selenium: [55],
  Nutrient.omega3: [1.1],
};

/// The tables stop at 50, and the last column stands for anyone older.
const _pregnant = <Nutrient, List<double>>{
  Nutrient.fiber: [28],
  Nutrient.vitaminA: [750, 770, 770, 770, 770],
  Nutrient.vitaminC: [80, 85, 85, 85, 85],
  Nutrient.vitaminD: [15],
  Nutrient.vitaminE: [15],
  Nutrient.vitaminK: [75, 90, 90, 90, 90],
  Nutrient.thiamin: [1.4],
  Nutrient.riboflavin: [1.4],
  Nutrient.niacin: [18],
  Nutrient.b6: [1.9],
  Nutrient.b12: [2.6],
  Nutrient.folate: [600],
  Nutrient.calcium: [1300, 1000, 1000, 1000, 1000],
  Nutrient.iron: [27],
  Nutrient.magnesium: [400, 350, 360, 360, 360],
  Nutrient.zinc: [12, 11, 11, 11, 11],
  Nutrient.potassium: [2600, 2900, 2900, 2900, 2900],
  Nutrient.phosphorus: [1250, 700, 700, 700, 700],
  Nutrient.selenium: [60],
  Nutrient.omega3: [1.4],
};

const _upper = <Nutrient, List<double>>{
  // Preformed vitamin A only. Foods do not say how much of theirs that is.
  Nutrient.vitaminA: [2800, 3000, 3000, 3000, 3000],
  Nutrient.vitaminC: [1800, 2000, 2000, 2000, 2000],
  Nutrient.vitaminD: [100],
  Nutrient.vitaminE: [800, 1000, 1000, 1000, 1000],
  Nutrient.niacin: [30, 35, 35, 35, 35],
  Nutrient.b6: [80, 100, 100, 100, 100],
  Nutrient.folate: [800, 1000, 1000, 1000, 1000],
  Nutrient.calcium: [3000, 2500, 2500, 2000, 2000],
  Nutrient.iron: [45],
  Nutrient.magnesium: [350],
  Nutrient.zinc: [34, 40, 40, 40, 40],
  Nutrient.phosphorus: [4000, 4000, 4000, 4000, 3000],
  Nutrient.selenium: [400],
};
const _addedFormsOnly = {
  Nutrient.vitaminA,
  Nutrient.vitaminE,
  Nutrient.niacin,
  Nutrient.folate,
  Nutrient.magnesium,
};

/// The level above which cutting back lowers the risk of long-term disease.
const sodiumLimitMg = 2300.0;

/// One person's daily targets. [calories] and [proteinG] come from the goal.
Map<Nutrient, DailyTarget> dailyTargets({
  required bool female,
  required int age,
  required double calories,
  required double proteinG,
  bool pregnant = false,
}) {
  final band = switch (age) {
    < 19 => 0,
    <= 30 => 1,
    <= 50 => 2,
    <= 70 => 3,
    _ => 4,
  };
  double at(List<double> row) => row.length == 1 ? row.first : row[band];
  final needs = pregnant
      ? _pregnant
      : female
      ? _women
      : _men;
  double? upper(Nutrient n) {
    if (pregnant && n == Nutrient.phosphorus) return 3500;
    return _upper[n] == null ? null : at(_upper[n]!);
  }

  // Fat at 30% of calories is in the middle of the accepted 20 to 35%, and
  // carbs are what is left.
  final fat = calories * 0.30 / 9;
  return {
    Nutrient.calories: DailyTarget(goal: calories),
    Nutrient.protein: DailyTarget(goal: proteinG),
    Nutrient.carbs: DailyTarget(goal: (calories - proteinG * 4 - fat * 9) / 4),
    Nutrient.fat: DailyTarget(goal: fat),
    // Both 10% of calories. The Dietary Guidelines for 2025 to 2030 keep that
    // for saturated fat. For added sugar they now give 10 g a meal, so the
    // daily limit here is still the earlier one.
    Nutrient.saturatedFat: DailyTarget(stayUnder: calories * 0.10 / 9),
    Nutrient.addedSugar: DailyTarget(stayUnder: calories * 0.10 / 4),
    Nutrient.sodium: const DailyTarget(stayUnder: sodiumLimitMg),
    for (final MapEntry(key: n, value: row) in needs.entries)
      n: DailyTarget(
        goal: at(row),
        upper: upper(n),
        upperCovers: _addedFormsOnly.contains(n)
            ? LimitCovers.addedFormsOnly
            : LimitCovers.allFood,
      ),
  };
}

enum IntakeLevel { low, close, met, over }

/// How [amount] compares with [target], or null when there is no target.
IntakeLevel? intakeLevel(double amount, DailyTarget? target) {
  if (target == null) return null;
  if (target.isOver(amount)) return IntakeLevel.over;
  final goal = target.goal;
  if (goal == null || goal <= 0) return IntakeLevel.met;
  return switch (amount / goal) {
    < 0.5 => IntakeLevel.low,
    // Rounded the way it is shown, so 99.6% does not read as "100%, close".
    < 0.995 => IntakeLevel.close,
    _ => IntakeLevel.met,
  };
}
