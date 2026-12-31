import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import '../logic/place.dart';
import 'account_data.dart';
import 'labels.dart';
import 'widgets.dart';

/// The exact time for a chosen day: now for today, midday for an earlier one.
DateTime timeOn(DateTime day, DateTime now) =>
    formatDate(day) == formatDate(now)
    ? now
    : onClockOf(now, day.year, day.month, day.day, 12);

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
  });
  final DateTime value;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.event),
    label: Text(
      formatDate(value) == formatDate(today)
          ? 'Today'
          : showDate(formatDate(value)),
    ),
    onPressed: () async {
      final picked = await showDatePicker(
        context: context,
        firstDate: DateTime(1950),
        // After a flight west, a reading can be from what is now tomorrow.
        lastDate: formatDate(value).compareTo(formatDate(today)) > 0
            ? value
            : today,
        currentDate: today,
        initialDate: value,
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// Records any number of measurements for one day. Empty fields are skipped.
class MeasureForm extends StatefulWidget {
  const MeasureForm({
    super.key,
    required this.onSaved,
    this.saveLabel = 'Save',
    this.hideWeight = false,
  });

  /// Called with how many readings were saved.
  final ValueChanged<int> onSaved;
  final String saveLabel;
  final bool hideWeight;
  @override
  State<MeasureForm> createState() => _MeasureFormState();
}

class _MeasureFormState extends State<MeasureForm> {
  final _form = GlobalKey<FormState>();
  final _fields = <SeriesKey, TextEditingController>{};
  DateTime? _day;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final data = AccountScope.of(context);
    _day ??= data.store.now();
    for (final kind in MeasurementKind.values) {
      if (kind == MeasurementKind.custom ||
          (widget.hideWeight && kind == MeasurementKind.weight)) {
        continue;
      }
      _fields.putIfAbsent((kind: kind, label: null), TextEditingController.new);
    }
    for (final m in data.measurements.where((m) => m.label != null)) {
      _fields.putIfAbsent((
        kind: MeasurementKind.custom,
        label: m.label,
      ), TextEditingController.new);
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addCustom() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(),
    );
    if (name != null && name.isNotEmpty) {
      setState(
        () => _fields.putIfAbsent((
          kind: MeasurementKind.custom,
          label: name,
        ), TextEditingController.new),
      );
    }
  }

  Future<void> _save(AccountData data) async {
    if (!_form.currentState!.validate()) return;
    final at = timeOn(_day!, data.store.now());
    var saved = 0;
    for (final MapEntry(:key, value: controller) in _fields.entries) {
      final shown = double.tryParse(controller.text);
      if (shown == null) continue;
      await data.store.save(measurementsTable, {
        'kind': key.kind.wire,
        'label': key.label,
        'value': fromDisplay(shown, key.kind.quantity, data.units),
        'measured_on': formatDate(at),
        'measured_at': formatInstant(at),
      });
      saved++;
    }
    widget.onSaved(saved);
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: DateField(
              value: _day!,
              today: data.store.now(),
              onChanged: (d) => setState(() => _day = d),
            ),
          ),
          for (final MapEntry(:key, value: controller) in _fields.entries)
            NumberField.forKind(
              key.kind,
              data.units,
              key: Key('measure-${key.label ?? key.kind.wire}'),
              controller: controller,
              label: seriesName(key),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addCustom,
              icon: const Icon(Icons.add),
              label: const Text('Add your own, such as wrist'),
            ),
          ),
          FilledButton(
            onPressed: () => _save(data),
            child: Text(widget.saveLabel),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Name this measurement'),
    content: TextField(
      controller: _name,
      autofocus: true,
      maxLength: 40,
      textCapitalization: TextCapitalization.sentences,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _name.text.trim()),
        child: const Text('Add'),
      ),
    ],
  );
}

/// Corrects or deletes one reading.
class EditMeasurementDialog extends StatefulWidget {
  const EditMeasurementDialog({
    super.key,
    required this.measurement,
    required this.data,
  });
  final Measurement measurement;
  final AccountData data;
  @override
  State<EditMeasurementDialog> createState() => _EditMeasurementDialogState();
}

class _EditMeasurementDialogState extends State<EditMeasurementDialog> {
  final _form = GlobalKey<FormState>();
  late final _series = seriesOf(widget.measurement)!;
  late final _original = formatNumber(
    toDisplay(
      widget.measurement.value,
      _series.kind.quantity,
      widget.data.units,
    ),
  );
  late final _value = TextEditingController(text: _original);
  late DateTime _day = DateTime.parse(widget.measurement.measuredOn);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final m = widget.measurement;
    final store = widget.data.store;
    final moved = formatDate(_day) != m.measuredOn;
    await store.save(measurementsTable, {
      ...await store.fieldsOf(measurementsTable, m.id),
      if (_value.text != _original)
        'value': fromDisplay(
          double.parse(_value.text),
          _series.kind.quantity,
          widget.data.units,
        ),
      if (moved) 'measured_on': formatDate(_day),
      if (moved) 'measured_at': formatInstant(timeOn(_day, store.now())),
    }, id: m.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(seriesName(_series)),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          NumberField.forKind(
            _series.kind,
            widget.data.units,
            key: const Key('edit-value'),
            controller: _value,
            label: 'Reading',
            required: true,
            showHelp: false,
            autofocus: true,
          ),
          DateField(
            value: _day,
            today: widget.data.store.now(),
            onChanged: (d) => setState(() => _day = d),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () async {
          await widget.data.store.delete(
            measurementsTable,
            widget.measurement.id,
          );
          if (context.mounted) Navigator.pop(context);
        },
        child: Text(
          'Delete',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
