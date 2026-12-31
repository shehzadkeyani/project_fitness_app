import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// The clock with this name, or null when this version does not know it.
tz.Location? locationOf(String? zone) {
  if (zone == null) return null;
  if (!tz.timeZoneDatabase.isInitialized) tz.initializeTimeZones();
  return tz.timeZoneDatabase.locations[zone];
}

/// The time [time] as the clocks at [zone] show it.
DateTime timeIn(String zone, DateTime time) => switch (locationOf(zone)) {
  null => time.toLocal(),
  final location => tz.TZDateTime.from(time, location),
};

/// A time of day on the same clock as [now].
DateTime onClockOf(
  DateTime now,
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
]) => now is tz.TZDateTime
    ? tz.TZDateTime(now.location, year, month, day, hour, minute)
    : DateTime(year, month, day, hour, minute);

Country? countryOf(String? code) =>
    countries.where((c) => c.code == code).firstOrNull;

/// How far the device's own clock is from UTC at a time. Tests replace it.
@visibleForTesting
Duration Function(DateTime time) deviceOffset = (time) =>
    DateTime.fromMillisecondsSinceEpoch(time.millisecondsSinceEpoch)
        .timeZoneOffset;

/// Whether the device's own clock shows another time than [now] does.
bool deviceDiffers(DateTime now) => deviceOffset(now) != now.timeZoneOffset;

/// The place in [country] whose clocks agree with the device over the coming
/// year, so that nobody has to be asked. The only place if there is just one,
/// and null when the device is set to somewhere else.
Place? placeFor(Country country, DateTime now) {
  if (country.places.length == 1) return country.places.single;
  final days = [
    for (var d = 0; d < 365; d += 7) now.toUtc().add(Duration(days: d)),
  ];
  return country.places
      .where(
        (p) => days.every(
          (d) => timeIn(p.zone, d).timeZoneOffset == deviceOffset(d),
        ),
      )
      .firstOrNull;
}

/// Other names people search for.
const _alsoCalled = {
  'US': 'USA America',
  'GB': 'UK Britain England Scotland Wales Northern Ireland',
  'AE': 'UAE Dubai Abu Dhabi',
  'NL': 'Holland',
  'TR': 'Turkey',
  'CZ': 'Czech Republic',
  'CI': 'Ivory Coast',
  'SZ': 'Swaziland',
  'TL': 'Timor-Leste',
  'CV': 'Cabo Verde',
  'KR': 'Korea',
};

/// Those with a word that begins with [query]. An exact short name comes
/// first, so that UK finds the United Kingdom before Ukraine.
List<Country> findCountries(String query) {
  final typed = query.trim().toLowerCase();
  final begins = RegExp('(^|[ (])${RegExp.escape(typed)}');
  final exact = <Country>[], others = <Country>[];
  for (final c in countries) {
    final also = (_alsoCalled[c.code] ?? '').toLowerCase();
    if (also.split(' ').contains(typed)) {
      exact.add(c);
    } else if (begins.hasMatch(c.name.toLowerCase()) || begins.hasMatch(also)) {
      others.add(c);
    }
  }
  return [...exact, ...others];
}
