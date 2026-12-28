/// Times travel as UTC text with exactly three decimals, so comparing the text
/// gives the same order as comparing the times.
String formatInstant(DateTime time) {
  final utc = time.toUtc();
  return DateTime.fromMillisecondsSinceEpoch(
    utc.millisecondsSinceEpoch,
    isUtc: true,
  ).toIso8601String();
}

final _instantPattern = RegExp(
  r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,6})?Z$',
);

/// Reads a UTC time, or returns null when [value] is not one.
DateTime? parseInstant(Object? value) {
  if (value is! String || !_instantPattern.hasMatch(value)) return null;
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return null;
  // DateTime rolls 2026-02-31 over to March, so check that nothing moved.
  if (parsed.toIso8601String().substring(0, 19) != value.substring(0, 19)) {
    return null;
  }
  return parsed;
}

/// A calendar date as `yyyy-MM-dd`, using the date parts of [time] as given.
String formatDate(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Reads a calendar date (as UTC midnight), or returns null.
DateTime? parseDate(Object? value) {
  if (value is! String || !_datePattern.hasMatch(value)) return null;
  final parsed = DateTime.tryParse('${value}T00:00:00Z');
  return parsed != null && formatDate(parsed) == value ? parsed : null;
}

/// The time to stamp on an edit. It is always later than the version being
/// edited, so a device whose clock is behind cannot lose its own newest edit.
DateTime nextEditTime(DateTime now, DateTime? previous) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    now.millisecondsSinceEpoch,
    isUtc: true,
  );
  if (previous == null || utc.isAfter(previous)) return utc;
  return previous.toUtc().add(const Duration(milliseconds: 1));
}
