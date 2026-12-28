import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/insights.dart';
import 'account_data.dart';
import 'labels.dart';
import 'widgets.dart';

const _targetKinds = {
  '': 'No target',
  'weight': 'Weight',
  'belly': 'Belly',
  'waist': 'Waist',
  'body_fat': 'Body fat',
};

class GoalForm extends StatefulWidget {
  const GoalForm({super.key, required this.onSaved, this.saveLabel = 'Save'});
  final VoidCallback onSaved;
  final String saveLabel;
  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  final _form = GlobalKey<FormState>();
  final _start = TextEditingController();
  final _target = TextEditingController();
  String? _type;
  String _kind = '';
  DateTime? _date;
  String? _error;
  bool _loaded = false;

  MeasurementKind? get _measure => MeasurementKind.fromWire(_kind);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final data = AccountScope.of(context);
    final goal = data.goal;
    if (goal == null) return;
    _type = goal.type;
    _kind = goal.targetKind ?? '';
    _date = goal.targetDate == null ? null : DateTime.parse(goal.targetDate!);
    if (goal.targetValue != null) {
      _target.text = formatNumber(
        toDisplay(goal.targetValue!, _measure!.quantity, data.units),
      );
    }
  }

  @override
  void dispose() {
    _start.dispose();
    _target.dispose();
    super.dispose();
  }

  double? _stored(String text, UnitSystem units) {
    final value = double.tryParse(text);
    return value == null || _measure == null
        ? null
        : fromDisplay(value, _measure!.quantity, units);
  }

  Future<void> _save(AccountData data) async {
    setState(() => _error = _type == null ? 'Choose a goal.' : null);
    if (_type == null || !_form.currentState!.validate()) return;
    final store = data.store;
    final old = data.goal;
    final now = store.now();
    // A new kind of goal starts fresh. Changing the target keeps the start.
    final same =
        old != null && old.type == _type && (old.targetKind ?? '') == _kind;
    var start = same ? old.startValue : null;
    if (_measure != null) {
      final latest = latestOf(data.measurements, _measure!);
      if (latest == null) {
        final value = _stored(_start.text, data.units)!;
        await store.save(measurementsTable, {
          'kind': _kind,
          'value': value,
          'measured_on': formatDate(now),
          'measured_at': formatInstant(now),
        });
        start ??= value;
      } else {
        start ??= latest.value;
      }
    }
    await store.save(goalsTable, {
      'type': _type,
      'target_kind': _measure?.wire,
      'target_value': _stored(_target.text, data.units),
      'start_value': _measure == null ? null : start,
      'target_date': _measure == null || _date == null
          ? null
          : formatDate(_date!),
      'activated_at': formatInstant(
        nextEditTime(now, old == null ? null : DateTime.parse(old.activatedAt)),
      ),
    }, id: same ? old.id : null);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final measure = _measure;
    final latest = measure == null
        ? null
        : latestOf(data.measurements, measure);
    final current = latest?.value ?? _stored(_start.text, data.units);
    final target = _stored(_target.text, data.units);
    final today = data.store.now();
    final warning =
        measure == null || current == null || target == null || _date == null
        ? null
        : paceWarning(
            kind: measure,
            current: current,
            target: target,
            today: today,
            by: _date!,
            units: data.units,
          );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          ChoiceField(
            title: 'What do you want most right now?',
            options: goalLabels,
            value: _type,
            error: _error,
            onChanged: (v) => setState(() => _type = v),
          ),
          ChoiceField(
            title: 'Set a target (optional)',
            options: _targetKinds,
            value: _kind,
            onChanged: (v) => setState(() {
              _kind = v;
              _target.clear();
              _start.clear();
            }),
          ),
          if (measure != null) ...[
            if (latest == null)
              NumberField.forKind(
                measure,
                data.units,
                key: const Key('start'),
                controller: _start,
                label: '${measure.label} now',
                required: true,
                onChanged: (_) => setState(() {}),
              )
            else
              Text(
                'Now: ${formatValue(latest.value, measure.quantity, data.units)}',
              ),
            NumberField.forKind(
              measure,
              data.units,
              key: const Key('target'),
              controller: _target,
              label: 'Target',
              required: true,
              showHelp: false,
              onChanged: (_) => setState(() {}),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text(
                _date == null
                    ? 'Choose a target date (optional)'
                    : 'By ${showDate(formatDate(_date!))}',
              ),
              onPressed: () async {
                final first = DateTime(today.year, today.month, today.day + 1);
                final picked = await showDatePicker(
                  context: context,
                  firstDate: first,
                  lastDate: DateTime(today.year + 5, today.month, today.day),
                  initialDate: _date != null && !_date!.isBefore(first)
                      ? _date!
                      : DateTime(today.year, today.month + 3, today.day),
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
            if (warning != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Icon(Icons.warning_amber, color: theme.colorScheme.error),
                  Expanded(child: Text(warning)),
                ],
              ),
          ],
          FilledButton(
            onPressed: () => _save(data),
            child: Text(widget.saveLabel),
          ),
        ],
      ),
    );
  }
}
