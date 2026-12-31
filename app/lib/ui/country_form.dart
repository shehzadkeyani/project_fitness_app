import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/place.dart';
import 'account_data.dart';
import 'home.dart';
import 'labels.dart';
import 'profile_forms.dart';
import 'widgets.dart';

/// Where someone is. The time zone follows from it and is never asked for.
class Whereabouts {
  const Whereabouts({this.country, this.place});

  Whereabouts.of(String? country, String? zone)
    : this._of(countryOf(country), zone);
  Whereabouts._of(Country? country, String? zone)
    : this(
        country: country,
        // Null when the list has changed since, so that it is asked again.
        place: country?.places.where((p) => p.zone == zone).firstOrNull,
      );

  final Country? country;
  final Place? place;

  bool get isComplete => country != null && place != null;
  Map<String, Object?> get fields => {
    'country': country!.code,
    'time_zone': place!.zone,
  };
}

/// Chooses a country, and a nearby city only where the country has several
/// clocks and the device does not already say which one.
class CountryField extends StatelessWidget {
  const CountryField({
    super.key,
    required this.value,
    required this.now,
    required this.onChanged,
    this.error,
  });
  final Whereabouts value;
  final DateTime now;
  final ValueChanged<Whereabouts> onChanged;
  final String? error;

  Future<void> _choose(BuildContext context) async {
    final country = await Navigator.of(context)
        .push(MaterialPageRoute<Country>(builder: (_) => const CountryPage()));
    if (country != null) {
      onChanged(Whereabouts(country: country, place: placeFor(country, now)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Whereabouts(:country, :place) = value;
    final there = place == null ? null : timeIn(place.zone, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(
          button: true,
          child: InkWell(
            key: const Key('country'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => _choose(context),
            child: InputDecorator(
              isEmpty: country == null,
              decoration: InputDecoration(
                labelText: 'Country you are in',
                suffixIcon: const Icon(Icons.arrow_drop_down),
                errorText: country == null ? error : null,
              ),
              child: country == null ? null : Text(country.name),
            ),
          ),
        ),
        if (country != null && country.places.length > 1)
          FieldGroup(
            title: 'Which of these is closest to you?',
            error: place == null ? error : null,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in country.places)
                  ChoiceChip(
                    label: Text(p.cities),
                    selected: p == place,
                    onSelected: (_) =>
                        onChanged(Whereabouts(country: country, place: p)),
                  ),
              ],
            ),
          ),
        if (there != null)
          Text(
            'It is ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(there))} '
            'on ${longDate(there)} there.',
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }
}

/// Every country, with a search.
class CountryPage extends StatefulWidget {
  const CountryPage({super.key});
  @override
  State<CountryPage> createState() => _CountryPageState();
}

class _CountryPageState extends State<CountryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = findCountries(_query);
    return Scaffold(
      appBar: AppBar(title: const Text('Your country')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: TextField(
                    key: const Key('find-country'),
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Search',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Expanded(
                  child: found.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No country with that name.'),
                        )
                      : ListView.builder(
                          itemCount: found.length,
                          itemBuilder: (context, i) => ListTile(
                            title: Text(found[i].name),
                            onTap: () => Navigator.of(context).pop(found[i]),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CountryForm extends StatefulWidget {
  const CountryForm({super.key, required this.onSaved});
  final VoidCallback onSaved;
  @override
  State<CountryForm> createState() => _CountryFormState();
}

class _CountryFormState extends State<CountryForm> {
  Whereabouts? _value;
  String? _error;

  Future<void> _save(AccountData data) async {
    if (!_value!.isComplete) {
      setState(() => _error = 'Choose one');
      return;
    }
    await updateProfile(data, _value!.fields);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final profile = data.profile;
    final value = _value ??= Whereabouts.of(
      profile?.country,
      profile?.timeZone,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        const Text(
          'Your days, plans and reminders follow the date and time there. '
          'Change it when you travel. What you already logged keeps its date.',
        ),
        CountryField(
          value: value,
          now: data.store.now(),
          error: _error,
          onChanged: (v) => setState(() {
            _value = v;
            _error = null;
          }),
        ),
        FilledButton(onPressed: () => _save(data), child: const Text('Save')),
      ],
    );
  }
}

void openCountry(BuildContext context) =>
    openForm(context, 'Your country', (close) => CountryForm(onSaved: close));

/// Asks once where the person is, and again when the device's clock says that
/// they may have travelled.
class CountryNotice extends StatelessWidget {
  const CountryNotice({super.key});

  static Whereabouts _here(AccountData data) =>
      Whereabouts.of(data.profile?.country, data.profile?.timeZone);

  static bool isNeeded(AccountData data) =>
      !_here(data).isComplete || deviceDiffers(data.store.now());

  @override
  Widget build(BuildContext context) {
    final here = _here(AccountScope.of(context));
    final String text, action;
    if (!here.isComplete) {
      text = 'Tell us your country, so that your days start and end at the right time.';
      action = 'Choose country';
    } else {
      text =
          'Dates follow ${here.country!.places.length == 1 ? here.country!.name : here.place!.cities.split(', ').first}, '
          'but this device shows a different time. Are you somewhere else?';
      action = 'Change country';
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(text),
          FilledButton.tonal(
            onPressed: () => openCountry(context),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
