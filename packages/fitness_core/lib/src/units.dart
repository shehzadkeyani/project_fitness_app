/// Everything is stored in metric at full precision and only rounded on
/// screen, so 192 lb always reads back as 192 lb.
enum UnitSystem { us, metric }

const kgPerLb = 0.45359237;
const cmPerInch = 2.54;

double lbToKg(double lb) => lb * kgPerLb;
double kgToLb(double kg) => kg / kgPerLb;
double inchesToCm(double inches) => inches * cmPerInch;
double cmToInches(double cm) => cm / cmPerInch;

double feetInchesToCm(int feet, double inches) =>
    inchesToCm(feet * 12 + inches);

/// Splits a height into feet and inches, rounded to the nearest half inch.
({int feet, double inches}) cmToFeetInches(double cm) {
  final halfInches = (cmToInches(cm) * 2).round();
  return (feet: halfInches ~/ 24, inches: (halfInches % 24) / 2);
}

/// At most one decimal, without a trailing `.0`.
String formatNumber(double value) {
  final text = value.toStringAsFixed(1);
  if (text == '-0.0') return '0';
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

String formatHeight(double cm, UnitSystem units) {
  if (units == UnitSystem.metric) return '${formatNumber(cm)} cm';
  final h = cmToFeetInches(cm);
  return '${h.feet} ft ${formatNumber(h.inches)} in';
}
