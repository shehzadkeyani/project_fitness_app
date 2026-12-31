import 'dart:io';

import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Writes `packages/fitness_core/lib/src/countries.dart` from the public
/// domain lists of the time zone database: `dart run tool/countries.dart`.
/// Parts of a country whose clocks agree from now on become one place.
void main() {
  tz.initializeTimeZones();
  const folder = '/usr/share/zoneinfo';
  List<List<String>> rows(String file) => [
    for (final line in File('$folder/$file').readAsLinesSync())
      if (line.isNotEmpty && !line.startsWith('#')) line.split('\t'),
  ];
  final now = DateTime.now();
  final from = DateTime.utc(now.year, now.month, now.day);
  String clocks(String zone) => [
    for (var day = 0; day < 5 * 365; day++)
      tz
          .getLocation(zone)
          .timeZone(from.add(Duration(days: day)).millisecondsSinceEpoch)
          .offset
          .inMinutes,
  ].join(',');

  final zones = <String, List<String>>{};
  for (final [country, _, zone, ...] in rows('zone.tab')) {
    if (tz.timeZoneDatabase.locations.containsKey(zone)) {
      (zones[country] ??= []).add(zone);
    } else {
      stderr.writeln('Not in the app’s time zone data: $country $zone');
    }
  }
  final countries = [
    for (final [code, name] in rows('iso3166.tab'))
      if (zones.containsKey(code) && code != 'UM')
        (code: code, name: _names[code] ?? name),
  ]..sort((a, b) => a.name.compareTo(b.name));

  final out = StringBuffer('''
// Made by app/tool/countries.dart. Do not edit.

/// A part of a country where all clocks agree.
class Place {
  const Place(this.zone, this.cities);

  /// Its name in the time zone database.
  final String zone;

  /// Well-known cities there, to tell it from the other parts.
  final String cities;
}

class Country {
  const Country(this.code, this.name, this.places);
  final String code;
  final String name;
  final List<Place> places;
}

const countries = [
''');
  String quoted(String s) => s.contains("'") ? '"$s"' : "'$s'";
  for (final c in countries) {
    final places = <String, List<String>>{};
    for (final zone in zones[c.code]!) {
      (places[clocks(zone)] ??= []).add(zone);
    }
    out.writeln("  Country('${c.code}', ${quoted(c.name)}, [");
    final known = _cities.keys.toList();
    int rank(String zone) =>
        _cities.containsKey(zone) ? known.indexOf(zone) : known.length;
    for (final same in places.values) {
      same.sort((a, b) => rank(a).compareTo(rank(b)));
    }
    final ordered = places.values.toList()
      ..sort((a, b) => rank(a.first).compareTo(rank(b.first)));
    for (final same in ordered) {
      final zone = same.first;
      final cities =
          _cities[zone] ??
          same
              .take(3)
              .map((z) => z.split('/').last.replaceAll('_', ' '))
              .join(', ');
      out.writeln("    Place('$zone', ${quoted(cities)}),");
    }
    out.writeln('  ]),');
  }
  out.writeln('];');
  final file = File('../packages/fitness_core/lib/src/countries.dart')
    ..writeAsStringSync('$out');
  Process.runSync('dart', ['format', file.path]);
}

const _names = {
  'US': 'United States',
  'GB': 'United Kingdom',
  'KR': 'South Korea',
  'KP': 'North Korea',
  'CD': 'Congo (Kinshasa)',
  'CG': 'Congo (Brazzaville)',
  'CZ': 'Czechia',
  'TR': 'Türkiye',
  'VI': 'US Virgin Islands',
  'VG': 'British Virgin Islands',
  'AS': 'American Samoa',
  'WS': 'Samoa',
  'MF': 'Saint Martin (French part)',
  'SX': 'Sint Maarten (Dutch part)',
};

/// Zones to put first and name better, because the names in the database are
/// not always the best known cities. The first one listed comes first.
const _cities = {
  'America/New_York': 'New York, Miami, Atlanta',
  'America/Chicago': 'Chicago, Houston, Dallas',
  'America/Denver': 'Denver, Salt Lake City, El Paso',
  'America/Phoenix': 'Phoenix, Tucson',
  'America/Los_Angeles': 'Los Angeles, Seattle, Las Vegas',
  'America/Anchorage': 'Anchorage, Fairbanks, Juneau',
  'Pacific/Honolulu': 'Honolulu, Hilo',
  'America/Adak': 'Adak, Atka',
  'America/Toronto': 'Toronto, Ottawa, Montreal',
  'America/Vancouver': 'Vancouver, Victoria',
  'America/Edmonton': 'Calgary, Edmonton, Regina',
  'America/Winnipeg': 'Winnipeg',
  'America/Halifax': 'Halifax, Moncton',
  'America/St_Johns': "St. John's",
  'Australia/Sydney': 'Sydney, Melbourne, Canberra',
  'Australia/Brisbane': 'Brisbane, Gold Coast',
  'Australia/Perth': 'Perth',
  'Australia/Adelaide': 'Adelaide',
  'Australia/Darwin': 'Darwin',
  'America/Sao_Paulo': 'São Paulo, Rio de Janeiro, Brasília',
  'America/Manaus': 'Manaus, Cuiabá',
  'America/Rio_Branco': 'Rio Branco',
  'America/Mexico_City': 'Mexico City, Guadalajara, Monterrey',
  'America/Tijuana': 'Tijuana, Mexicali',
  'Asia/Jakarta': 'Jakarta, Surabaya, Medan',
  'Asia/Makassar': 'Bali, Makassar',
  'Asia/Jayapura': 'Jayapura, Ambon',
  'Asia/Shanghai': 'Beijing, Shanghai',
  'Europe/Moscow': 'Moscow, Saint Petersburg',
  'Europe/Kyiv': 'Kyiv, Odesa, Lviv',
  'Asia/Almaty': 'Almaty, Astana',
  'Europe/Madrid': 'Madrid, Barcelona',
  'Atlantic/Canary': 'Canary Islands',
  'America/Santiago': 'Santiago, Valparaíso',
  'Pacific/Easter': 'Easter Island',
  'America/Guayaquil': 'Quito, Guayaquil',
  'Pacific/Galapagos': 'Galápagos Islands',
};
