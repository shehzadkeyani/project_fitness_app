import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/insights.dart';
import 'account_data.dart';
import 'labels.dart';
import 'target_form.dart';
import 'widgets.dart';

/// One main goal, which shapes the plan, and any number of targets.
class GoalForm extends StatefulWidget {
  const GoalForm({super.key, required this.onSaved, this.saveLabel = 'Save'});
  final VoidCallback onSaved;
  final String saveLabel;
  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  String? _type;
  String? _error;
  bool _loaded = false;
  bool _showAll = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final goal = AccountScope.of(context).goal;
    if (_loaded || goal == null) return;
    _loaded = true;
    _type ??= goal.type;
  }

  Future<void> _save(AccountData data) async {
    if (_type == null) {
      setState(() => _error = 'Choose a goal.');
      return;
    }
    final old = data.goal;
    if (old?.type != _type) {
      await data.store.save(goalsTable, {
        'type': _type,
        'activated_at': formatInstant(
          nextEditTime(
            data.store.now(),
            old == null ? null : DateTime.parse(old.activatedAt),
          ),
        ),
      });
    }
    widget.onSaved();
  }

  void _open(SeriesKey series) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FormPage(
        title: '${seriesName(series)} target',
        child: TargetForm(series: series, goalType: _type),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final all = <SeriesKey>{
      for (final k in MeasurementKind.values)
        if (k != MeasurementKind.custom) (kind: k, label: null),
      for (final m in data.measurements)
        if (m.label != null) (kind: MeasurementKind.custom, label: m.label),
    }.where((s) => !data.targets.containsKey(s)).toList();
    final suggested = [
      for (final k in suggestedTargets[_type] ?? const <MeasurementKind>[])
        if (all.contains((kind: k, label: null)))
          (kind: k, label: null) as SeriesKey,
    ];
    final shown = _showAll || suggested.isEmpty
        ? [...suggested, ...all.where((s) => !suggested.contains(s))]
        : suggested;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        ChoiceField(
          title: 'What do you want most right now?',
          options: goalLabels,
          value: _type,
          error: _error,
          onChanged: (v) => setState(() {
            _type = v;
            _error = null;
          }),
        ),
        FieldGroup(
          title: 'Your targets (optional)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              if (data.targets.isNotEmpty)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final MapEntry(key: series, value: target)
                          in data.targets.entries)
                        ListTile(
                          title: Text(seriesName(series)),
                          subtitle: Text(
                            describeTarget(series, target, data.units),
                          ),
                          trailing: const Icon(
                            Icons.edit_outlined,
                            semanticLabel: 'Edit',
                          ),
                          onTap: () => _open(series),
                        ),
                    ],
                  ),
                ),
              Text(
                _type != null && !_showAll && suggested.isNotEmpty
                    ? 'Often useful for this goal. Tap to add as many as you like.'
                    : 'Tap to add as many as you like.',
                style: theme.textTheme.bodyMedium,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in shown)
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(seriesName(s)),
                      onPressed: () => _open(s),
                    ),
                  if (shown.length < all.length)
                    TextButton(
                      onPressed: () => setState(() => _showAll = true),
                      child: const Text('More measurements'),
                    ),
                ],
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: () => _save(data),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
