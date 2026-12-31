import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'labels.dart';
import 'widgets.dart';

/// Such as "44 in to 46 in, by Mar 31, 2027".
String describeTarget(SeriesKey series, Target target, UnitSystem units) {
  String show(double v) => formatValue(v, series.kind.quantity, units);
  final by = target.targetDate == null
      ? ''
      : ', by ${showDate(target.targetDate!)}';
  return '${show(target.startValue)} to ${show(target.targetValue)}$by';
}

/// Sets, changes or removes the target for one measurement. People can type
/// either how much to change or the reading to reach; each fills in the other.
class TargetForm extends StatefulWidget {
  const TargetForm({super.key, required this.series, required this.goalType});
  final SeriesKey series;
  final String? goalType;
  @override
  State<TargetForm> createState() => _TargetFormState();
}

class _TargetFormState extends State<TargetForm> {
  final _form = GlobalKey<FormState>();
  final _now = TextEditingController();
  final _change = TextEditingController();
  final _target = TextEditingController();
  late bool _increase;
  DateTime? _date;
  String? _error;
  bool _loaded = false;
  bool _saving = false;

  MeasurementKind get _kind => widget.series.kind;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final data = AccountScope.of(context);
    final old = data.targets[widget.series];
    _increase = old == null
        ? usuallyIncreases(_kind, widget.goalType)
        : old.targetValue > old.startValue;
    if (old != null) {
      _target.text = formatNumber(
        toDisplay(old.targetValue, _kind.quantity, data.units),
      );
      _date = old.targetDate == null ? null : DateTime.parse(old.targetDate!);
      _changeFromTarget(data);
    }
  }

  @override
  void dispose() {
    _now.dispose();
    _change.dispose();
    _target.dispose();
    super.dispose();
  }

  /// Today's reading as shown on screen, so the sums on screen add up.
  double? _current(AccountData data) {
    final latest = latestIn(data.measurements, widget.series);
    return latest == null
        ? double.tryParse(_now.text)
        : double.parse(
            formatNumber(toDisplay(latest.value, _kind.quantity, data.units)),
          );
  }

  void _targetFromChange(AccountData data) {
    final current = _current(data), change = double.tryParse(_change.text);
    if (current == null || change == null) {
      _target.clear();
    } else {
      final target = _increase ? current + change : current - change;
      _target.text = target > 0 ? formatNumber(target) : '';
    }
    setState(() => _error = null);
  }

  void _changeFromTarget(AccountData data) {
    final current = _current(data), target = double.tryParse(_target.text);
    if (current == null || target == null) {
      _change.clear();
    } else {
      if (target != current) _increase = target > current;
      _change.text = formatNumber((target - current).abs());
    }
    setState(() => _error = null);
  }

  Future<void> _save(AccountData data) async {
    if (_saving || !_form.currentState!.validate()) return;
    final shownNow = _current(data)!, shownTarget = double.parse(_target.text);
    if (shownTarget == shownNow) {
      setState(
        () => _error = 'You are already there. Choose a different target.',
      );
      return;
    }
    _saving = true;
    final store = data.store;
    final now = store.now();
    double stored(double v) => fromDisplay(v, _kind.quantity, data.units);
    final latest = latestIn(data.measurements, widget.series);
    if (latest == null) {
      await store.save(measurementsTable, {
        'kind': _kind.wire,
        'label': widget.series.label,
        'value': stored(shownNow),
        'measured_on': formatDate(now),
        'measured_at': formatInstant(now),
      });
    }
    final old = data.targets[widget.series];
    final target = stored(shownTarget);
    final dated =
        _date != null && canHaveDate(_kind, increase: shownTarget > shownNow);
    await store.save(targetsTable, {
      'kind': _kind.wire,
      'label': widget.series.label,
      'start_value': startFor(
        current: latest?.value ?? stored(shownNow),
        target: target,
        previousStart: old?.startValue,
      ),
      'target_value': target,
      'target_date': dated ? formatDate(_date!) : null,
      'set_at': formatInstant(
        nextEditTime(now, old == null ? null : DateTime.parse(old.setAt)),
      ),
    }, id: old?.id);
    if (mounted) Navigator.of(context).pop();
  }

  /// Removes every record for this measurement, in case two devices each
  /// made one, so an older target cannot come back.
  Future<void> _remove(AccountData data) async {
    for (final t in await data.store.watchTargets().first) {
      if (t.kind == _kind.wire && t.label == widget.series.label) {
        await data.store.delete(targetsTable, t.id);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final units = data.units;
    final latest = latestIn(data.measurements, widget.series);
    final today = data.store.now();
    final current = _current(data), target = double.tryParse(_target.text);
    final dated = canHaveDate(_kind, increase: _increase);
    final warning = !dated || _date == null || current == null || target == null
        ? null
        : paceWarning(
            kind: _kind,
            current: fromDisplay(current, _kind.quantity, units),
            target: fromDisplay(target, _kind.quantity, units),
            today: today,
            by: _date!,
            units: units,
          );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          if (latest == null)
            NumberField.forKind(
              _kind,
              units,
              key: const Key('start'),
              controller: _now,
              label: '${seriesName(widget.series)} now',
              required: true,
              onChanged: (_) => _change.text.isEmpty
                  ? _changeFromTarget(data)
                  : _targetFromChange(data),
            )
          else
            Text(
              'Now: ${formatValue(latest.value, _kind.quantity, units)}',
              style: theme.textTheme.titleMedium,
            ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Increase'),
                icon: Icon(Icons.trending_up),
              ),
              ButtonSegment(
                value: false,
                label: Text('Reduce'),
                icon: Icon(Icons.trending_down),
              ),
            ],
            selected: {_increase},
            onSelectionChanged: (v) {
              _increase = v.first;
              _targetFromChange(data);
            },
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: NumberField(
                  key: const Key('change'),
                  controller: _change,
                  label: _increase ? 'Increase by' : 'Reduce by',
                  unit: unitLabel(_kind.quantity, units),
                  onChanged: (_) => _targetFromChange(data),
                ),
              ),
              Expanded(
                child: NumberField.forKind(
                  _kind,
                  units,
                  key: const Key('target'),
                  controller: _target,
                  label: 'Target',
                  required: true,
                  showHelp: false,
                  onChanged: (_) => _changeFromTarget(data),
                ),
              ),
            ],
          ),
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          if (dated)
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
                  currentDate: today,
                  lastDate: DateTime(today.year + 5, today.month, today.day),
                  initialDate: _date != null && !_date!.isBefore(first)
                      ? _date!
                      : DateTime(today.year, today.month + 3, today.day),
                );
                if (picked != null) setState(() => _date = picked);
              },
            )
          else
            const Text(
              'We show your progress here but do not promise a date, because growth in one part '
              'of the body is hard to predict.',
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
          FilledButton(
            onPressed: () => _save(data),
            child: const Text('Save target'),
          ),
          if (data.targets.containsKey(widget.series))
            TextButton(
              onPressed: () => _remove(data),
              child: Text(
                'Remove target',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
