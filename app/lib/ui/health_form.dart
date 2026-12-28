import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_store.dart';
import 'account_data.dart';
import 'home.dart';
import 'widgets.dart';

const areaLabels = {
  'neck': 'Neck',
  'shoulders': 'Shoulders',
  'elbows': 'Elbows',
  'wrists': 'Wrists',
  'lower_back': 'Lower back',
  'hips': 'Hips',
  'knees': 'Knees',
  'ankles': 'Ankles',
};

Future<void> openHealthCheck(BuildContext context) => openForm(
  context,
  'Health check',
  (close) => HealthCheckForm(onSaved: close),
);

/// What plans must work around. The answers never leave this device except to
/// make a plan.
class HealthCheckForm extends StatefulWidget {
  const HealthCheckForm({super.key, required this.onSaved});
  final VoidCallback onSaved;
  @override
  State<HealthCheckForm> createState() => _HealthCheckFormState();
}

class _HealthCheckFormState extends State<HealthCheckForm> {
  Set<String> _areas = {};
  String? _easy;
  String? _pregnant;
  bool _loaded = false;
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final limits = AccountScope.of(context).limits;
    if (limits == null) return;
    _areas = {...limits.areas};
    _easy = limits.takeItEasy ? 'yes' : 'no';
    _pregnant = limits.pregnant ? 'yes' : 'no';
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final askPregnant = data.profile?.sex == 'female';
    const yesNo = {'no': 'No', 'yes': 'Yes'};
    String? missing(String? value) =>
        _checked && value == null ? 'Choose one' : null;

    Future<void> save() async {
      if (_easy == null || (askPregnant && _pregnant == null)) {
        setState(() => _checked = true);
        return;
      }
      final before = data.limits;
      final limits = HealthLimits(
        areas: _areas,
        takeItEasy: _easy == 'yes',
        pregnant: askPregnant && _pregnant == 'yes',
      );
      await data.store.saveLimits(limits);
      // The first answers start the first plan. Later ones change it.
      final plans = data.account.plans;
      unawaited(
        before != null || data.plans.isNotEmpty
            ? plans.replan(PlanKind.workouts)
            : plans.retry(),
      );
      // Pregnancy changes how much to eat.
      if (before != null && before.pregnant != limits.pregnant) {
        unawaited(plans.replan(PlanKind.meals));
      }
      widget.onSaved();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        const Text(
          'We leave out exercises that do not suit you. Your answers stay on this device. '
          'They are sent when a plan is made, and our servers do not keep them.',
        ),
        MultiChoiceField(
          title: 'Anything injured or painful? Leave empty if not.',
          options: areaLabels,
          values: _areas,
          onChanged: (v) => setState(() => _areas = v),
        ),
        ChoiceField(
          key: const Key('take-it-easy'),
          title: 'Do you have a heart condition, or has a doctor told you to limit exercise?',
          options: yesNo,
          value: _easy,
          error: missing(_easy),
          onChanged: (v) => setState(() => _easy = v),
        ),
        if (askPregnant)
          ChoiceField(
            key: const Key('pregnant'),
            title: 'Are you pregnant?',
            options: yesNo,
            value: _pregnant,
            error: missing(_pregnant),
            onChanged: (v) => setState(() => _pregnant = v),
          ),
        if (_easy == 'yes' || (askPregnant && _pregnant == 'yes'))
          Card(
            color: theme.colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Please ask your doctor before you start. We will keep to gentle sessions'
                '${_pregnant == 'yes' && askPregnant ? ' that are usually fine in pregnancy' : ''}.',
                style: TextStyle(color: theme.colorScheme.onTertiaryContainer),
              ),
            ),
          ),
        if (_areas.isNotEmpty)
          const Text(
            'If an exercise still hurts, stop and swap it for another one.',
          ),
        FilledButton(onPressed: save, child: const Text('Save')),
      ],
    );
  }
}
