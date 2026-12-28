import 'dart:math';

/// These are worked out when shown and never stored.
double bmi({required double weightKg, required double heightCm}) =>
    weightKg / pow(heightCm / 100, 2);

double waistToHeight({required double waistCm, required double heightCm}) =>
    waistCm / heightCm;

/// US Navy tape method (Hodgdon and Beckett, 1984), metric form.
///
/// Men use the tape at the belly button, women at the narrowest waist plus the
/// hips. Returns null when the readings are outside what the formula covers.
double? navyBodyFat({
  required bool female,
  required double heightCm,
  required double neckCm,
  required double abdomenCm,
  double? hipsCm,
}) {
  final double girth;
  if (female) {
    if (hipsCm == null) return null;
    girth = abdomenCm + hipsCm - neckCm;
  } else {
    girth = abdomenCm - neckCm;
  }
  if (girth <= 0 || heightCm <= 0) return null;
  double log10(double x) => log(x) / ln10;
  final density = female
      ? 1.29579 - 0.35004 * log10(girth) + 0.22100 * log10(heightCm)
      : 1.0324 - 0.19077 * log10(girth) + 0.15456 * log10(heightCm);
  final percent = 495 / density - 450;
  return percent.isFinite && percent >= 2 && percent <= 75 ? percent : null;
}

/// Whether someone is certainly 18, knowing only their birth month and year.
/// The month they turn 18 does not count until it is over.
bool isAdult({
  required int birthYear,
  required int birthMonth,
  required DateTime now,
}) => (now.year * 12 + now.month) - (birthYear * 12 + birthMonth) > 18 * 12;
