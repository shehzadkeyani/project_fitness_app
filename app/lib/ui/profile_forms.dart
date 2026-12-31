import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_store.dart';
import 'account_data.dart';
import 'country_form.dart';
import 'labels.dart';
import 'widgets.dart';

/// Changes some of the profile's fields and leaves the rest as they were.
Future<void> updateProfile(
  AccountData data,
  Map<String, Object?> changes,
) async {
  final id = data.store.userId;
  final fields = await data.store.fieldsOf(profilesTable, id);
  await data.store.save(profilesTable, {...fields, ...changes}, id: id);
  // What is saved next may already need the new date.
  if (changes case {'time_zone': final String zone}) {
    data.store.useTimeZone(zone);
  }
}

class BasicsForm extends StatefulWidget {
  const BasicsForm({
    super.key,
    required this.onSaved,
    this.saveLabel = 'Save',
    this.askWeight = false,
    this.askCountry = false,
  });
  final VoidCallback onSaved;
  final String saveLabel;
  final bool askWeight;
  final bool askCountry;
  @override
  State<BasicsForm> createState() => _BasicsFormState();
}

class _BasicsFormState extends State<BasicsForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _year = TextEditingController();
  final _feet = TextEditingController();
  final _inches = TextEditingController();
  final _cm = TextEditingController();
  final _weight = TextEditingController();
  int? _month;
  String? _sex;
  String _units = 'us';
  String? _sexError;
  String? _ageError;
  Whereabouts _where = const Whereabouts();
  String? _whereError;
  bool _loaded = false;

  UnitSystem get _system => _units == 'us' ? UnitSystem.us : UnitSystem.metric;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final profile = AccountScope.of(context).profile;
    if (profile == null) return;
    _name.text = profile.name;
    _year.text = '${profile.birthYear}';
    _month = profile.birthMonth;
    _sex = profile.sex;
    _units = profile.units;
    _where = Whereabouts.of(profile.country, profile.timeZone);
    _showHeight(profile.heightCm);
  }

  void _showHeight(double cm) {
    final h = cmToFeetInches(cm);
    _feet.text = '${h.feet}';
    _inches.text = formatNumber(h.inches);
    _cm.text = formatNumber(cm);
  }

  double? _height() {
    if (_system == UnitSystem.metric) return double.tryParse(_cm.text);
    final feet = double.tryParse(_feet.text);
    return feet == null
        ? null
        : feetInchesToCm(feet.toInt(), double.tryParse(_inches.text) ?? 0);
  }

  void _changeUnits(String units) {
    final height = _height();
    final weight = double.tryParse(_weight.text);
    final kg = weight == null
        ? null
        : fromDisplay(weight, Quantity.mass, _system);
    setState(() {
      _units = units;
      if (height != null) _showHeight(height);
      if (kg != null) {
        _weight.text = formatNumber(toDisplay(kg, Quantity.mass, _system));
      }
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _year, _feet, _inches, _cm, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final data = AccountScope.of(context);
    final fieldsOk = _form.currentState!.validate();
    final year = int.tryParse(_year.text);
    setState(() {
      _whereError = widget.askCountry && !_where.isComplete
          ? 'Choose one'
          : null;
      _sexError = _sex == null
          ? 'Choose one. It is used for calorie and body fat estimates.'
          : null;
      _ageError =
          _month != null &&
              year != null &&
              !isAdult(
                birthYear: year,
                birthMonth: _month!,
                now: data.store.now(),
              )
          ? 'You need to be 18 or older to use this app.'
          : null;
    });
    if (!fieldsOk ||
        _whereError != null ||
        _sexError != null ||
        _ageError != null) {
      return;
    }

    // Keep the exact stored height unless it was really changed.
    final old = data.profile?.heightCm;
    var height = _height()!;
    if (old != null &&
        formatHeight(old, _system) == formatHeight(height, _system)) {
      height = old;
    }
    try {
      await updateProfile(data, {
        'name': _name.text,
        'birth_year': year,
        'birth_month': _month,
        'sex': _sex,
        'height_cm': height,
        'units': _units,
        if (widget.askCountry) ..._where.fields,
      });
      if (widget.askWeight && _weight.text.isNotEmpty) {
        final now = data.store.now();
        await data.store.save(measurementsTable, {
          'kind': 'weight',
          'value': fromDisplay(
            double.parse(_weight.text),
            Quantity.mass,
            _system,
          ),
          'measured_on': formatDate(now),
          'measured_at': formatInstant(now),
        });
      }
      widget.onSaved();
    } on InvalidRecord {
      if (mounted) showNotice(context, 'Please check your height and age.');
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        TextFormField(
          key: const Key('name'),
          controller: _name,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name', counterText: ''),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Enter your name' : null,
        ),
        if (widget.askCountry)
          CountryField(
            value: _where,
            now: AccountScope.of(context).store.now(),
            error: _whereError,
            onChanged: (v) => setState(() {
              _where = v;
              _whereError = null;
            }),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('birth-month'),
                initialValue: _month,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Birth month'),
                items: [
                  for (var i = 1; i <= 12; i++)
                    DropdownMenuItem(value: i, child: Text(monthLabels[i - 1])),
                ],
                onChanged: (v) => _month = v,
                validator: (v) => v == null ? 'Choose a month' : null,
              ),
            ),
            Expanded(
              child: TextFormField(
                key: const Key('birth-year'),
                controller: _year,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Birth year',
                  counterText: '',
                ),
                validator: (v) {
                  final year = int.tryParse(v ?? '');
                  return year == null ||
                          year < 1900 ||
                          year > AccountScope.of(context).store.now().year
                      ? 'Enter a year'
                      : null;
                },
              ),
            ),
          ],
        ),
        if (_ageError != null)
          Text(
            _ageError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ChoiceField(
          title: 'Sex',
          options: sexLabels,
          value: _sex,
          error: _sexError,
          onChanged: (v) => setState(() => _sex = v),
        ),
        ChoiceField(
          title: 'Units',
          options: unitLabels,
          value: _units,
          onChanged: _changeUnits,
        ),
        if (_system == UnitSystem.us)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: NumberField(
                  key: const Key('feet'),
                  controller: _feet,
                  label: 'Height',
                  unit: 'ft',
                  min: 3,
                  max: 8,
                  required: true,
                ),
              ),
              Expanded(
                child: NumberField(
                  key: const Key('inches'),
                  controller: _inches,
                  label: 'Inches',
                  unit: 'in',
                  min: 0,
                  max: 11.9,
                ),
              ),
            ],
          )
        else
          NumberField(
            key: const Key('cm'),
            controller: _cm,
            label: 'Height',
            unit: 'cm',
            min: 92,
            max: 259,
            required: true,
          ),
        if (widget.askWeight)
          NumberField.forKind(
            MeasurementKind.weight,
            _system,
            key: const Key('weight'),
            controller: _weight,
            required: true,
          ),
        FilledButton(onPressed: _save, child: Text(widget.saveLabel)),
      ],
    ),
  );
}

class TrainingForm extends StatefulWidget {
  const TrainingForm({
    super.key,
    required this.onSaved,
    this.saveLabel = 'Save',
  });
  final VoidCallback onSaved;
  final String saveLabel;
  @override
  State<TrainingForm> createState() => _TrainingFormState();
}

class _TrainingFormState extends State<TrainingForm> {
  String? _activity;
  String? _workoutDays;
  Set<String> _styles = {};
  String? _planDays;
  String? _minutes;
  String? _level;
  Set<String> _equipment = {};
  String _program = 'auto';
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = AccountScope.of(context).profile;
    if (_loaded || profile == null) return;
    _loaded = true;
    _activity = profile.dailyActivity;
    _workoutDays = profile.currentWorkoutDays?.toString();
    _styles = {...?profile.styles};
    _planDays = profile.planDays?.toString();
    _minutes = profile.sessionMinutes?.toString();
    _level = profile.level;
    _equipment = {...?profile.equipment};
    _program = profile.gymProgram ?? 'auto';
  }

  Future<void> _save() async {
    await updateProfile(AccountScope.of(context), {
      'daily_activity': _activity,
      'current_workout_days': _workoutDays == null
          ? null
          : int.parse(_workoutDays!),
      'styles': _styles.isEmpty ? null : _styles.toList(),
      'plan_days': _planDays == null ? null : int.parse(_planDays!),
      'session_minutes': _minutes == null ? null : int.parse(_minutes!),
      'level': _level,
      'equipment': _equipment.isEmpty ? null : _equipment.toList(),
      'gym_program': _program == 'auto' ? null : _program,
    });
    widget.onSaved();
  }

  static Map<String, String> _numbers(Iterable<int> values) => {
    for (final v in values) '$v': '$v',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: [
      ChoiceField(
        title: 'Outside workouts, how active is your day?',
        options: activityLabels,
        value: _activity,
        onChanged: (v) => setState(() => _activity = v),
      ),
      ChoiceField(
        title: 'How many days a week do you work out now?',
        options: _numbers([0, 1, 2, 3, 4, 5, 6, 7]),
        value: _workoutDays,
        onChanged: (v) => setState(() => _workoutDays = v),
      ),
      MultiChoiceField(
        title: 'What do you like to do?',
        options: styleLabels,
        values: _styles,
        onChanged: (v) => setState(() => _styles = v),
      ),
      if (_styles.contains('gym'))
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            ChoiceField(
              title: 'Gym program',
              options: gymProgramLabels,
              value: _program,
              onChanged: (v) => setState(() => _program = v),
            ),
            Text(
              _program == 'auto'
                  ? gymProgramDetails[_program]!
                  : '${gymProgramDetails[_program]} It takes 3 gym days. '
                        'With fewer, it carries on the next week.',
            ),
          ],
        ),
      ChoiceField(
        title: 'Days a week you want to train',
        options: _numbers([1, 2, 3, 4, 5, 6, 7]),
        value: _planDays,
        onChanged: (v) => setState(() => _planDays = v),
      ),
      ChoiceField(
        title: 'Minutes for each session',
        options: _numbers([15, 20, 30, 45, 60, 90]),
        value: _minutes,
        onChanged: (v) => setState(() => _minutes = v),
      ),
      ChoiceField(
        title: 'Your level',
        options: levelLabels,
        value: _level,
        onChanged: (v) => setState(() => _level = v),
      ),
      MultiChoiceField(
        title: 'Equipment you can use',
        options: equipmentLabels,
        values: _equipment,
        onChanged: (v) => setState(() {
          // "No equipment" and real equipment cannot both be true.
          final addedNone = v.contains('none') && !_equipment.contains('none');
          _equipment = addedNone
              ? {'none'}
              : (v.length > 1 ? ({...v}..remove('none')) : v);
        }),
      ),
      FilledButton(onPressed: _save, child: Text(widget.saveLabel)),
    ],
  );
}

class FoodForm extends StatefulWidget {
  const FoodForm({super.key, required this.onSaved});
  final VoidCallback onSaved;
  @override
  State<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends State<FoodForm> {
  String? _diet;
  String? _meals;
  Set<String> _allergies = {};
  final _avoid = TextEditingController();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final data = AccountScope.of(context);
    _diet = data.profile?.dietType;
    _meals = data.profile?.mealsPerDay?.toString();
    _allergies = {...?data.foodLimits?.allergies};
    _avoid.text = data.foodLimits?.avoid.join(', ') ?? '';
  }

  @override
  void dispose() {
    _avoid.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final data = AccountScope.of(context);
    final before = data.foodLimits;
    final limits = FoodLimits(
      allergies: _allergies,
      avoid: FoodLimits.parseAvoid(_avoid.text),
    );
    final meals = _meals == null ? null : int.parse(_meals!);
    final changed =
        '${before?.toJson()}' != '${limits.toJson()}' ||
        _diet != data.profile?.dietType ||
        meals != data.profile?.mealsPerDay;
    await updateProfile(data, {'diet_type': _diet, 'meals_per_day': meals});
    await data.store.saveFoodLimits(limits);
    // An allergy has to leave the plan at once, so this does not ask first.
    if (changed) {
      final plans = data.account.plans;
      unawaited(
        data.mealPlans.isNotEmpty
            ? plans.replan(PlanKind.meals)
            : plans.retry(),
      );
    }
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: [
      ChoiceField(
        title: 'What do you eat?',
        options: dietLabels,
        value: _diet,
        onChanged: (v) => setState(() => _diet = v),
      ),
      MultiChoiceField(
        title: 'Any allergies? Leave empty if not.',
        options: allergens,
        values: _allergies,
        onChanged: (v) => setState(() => _allergies = v),
      ),
      TextField(
        key: const Key('avoid'),
        controller: _avoid,
        maxLength: 300,
        maxLines: null,
        decoration: const InputDecoration(
          labelText: 'Other foods to leave out',
          hintText: 'Mushrooms, olives',
          counterText: '',
        ),
      ),
      ChoiceField(
        title: 'Meals and snacks a day',
        options: {for (var i = 2; i <= 6; i++) '$i': '$i'},
        value: _meals ?? '$defaultMealsPerDay',
        onChanged: (v) => setState(() => _meals = v),
      ),
      const Text(
        'Allergies and foods to leave out stay on this device. They are sent when meals are planned, and our '
        'servers do not keep them. With a serious allergy, always check the labels yourself.',
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
