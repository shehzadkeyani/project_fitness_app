import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/insights.dart';
import 'account_data.dart';
import 'goal_card.dart';
import 'goal_form.dart';
import 'home.dart';
import 'labels.dart';
import 'measure_form.dart';
import 'profile_forms.dart';
import 'widgets.dart';

void openMeasure(BuildContext context) => openForm(
  context,
  'Add measurements',
  (close) => MeasureForm(
    onSaved: (count) {
      close();
      showNotice(
        context,
        count == 0
            ? 'Nothing entered'
            : 'Saved $count ${count == 1 ? 'measurement' : 'measurements'}',
      );
    },
  ),
);

class TodayTab extends StatelessWidget {
  const TodayTab({super.key, required this.onShowProgress});
  final VoidCallback onShowProgress;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final now = data.store.now();
    final profile = data.profile!;
    final weight = latestOf(data.measurements, MeasurementKind.weight);
    final tape = latestTape(data.measurements);
    final trial = data.entitlement;
    final days = trial == null || trial.status != 'trial'
        ? null
        : trialDaysLeft(trial.trialEndsAt, now);
    return PageBody(
      children: [
        Text(
          'Hello, ${profile.name.split(' ').first}',
          style: theme.textTheme.headlineMedium,
        ),
        GoalCard(onTap: onShowProgress),
        WeighInCard(key: ValueKey(weight?.id)),
        if (isDue(tape, tapeEveryDays, now))
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Time to measure', style: theme.textTheme.titleMedium),
                Text(
                  tape == null
                      ? 'A tape shows changes the scale misses. Start with your belly and chest.'
                      : 'Your last tape measurement was on ${showDate(tape.measuredOn)}. Every 2 weeks is enough.',
                ),
                FilledButton.tonal(
                  onPressed: () => openMeasure(context),
                  child: const Text('Add measurements'),
                ),
              ],
            ),
          ),
        if (profile.styles == null)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Finish your setup', style: theme.textTheme.titleMedium),
                const Text(
                  'Tell us how you like to train, so your plan fits you.',
                ),
                FilledButton.tonal(
                  onPressed: () => openForm(
                    context,
                    'Your training',
                    (close) => TrainingForm(onSaved: close),
                  ),
                  child: const Text('Add training details'),
                ),
              ],
            ),
          ),
        if (days != null)
          Text(
            days == 0
                ? 'Your free trial has ended.'
                : '$days ${days == 1 ? 'day' : 'days'} left in your free trial.',
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}

/// Logs today's weight without leaving the page.
class WeighInCard extends StatefulWidget {
  const WeighInCard({super.key});
  @override
  State<WeighInCard> createState() => _WeighInCardState();
}

class _WeighInCardState extends State<WeighInCard> {
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _save(AccountData data) async {
    if (!_form.currentState!.validate()) return;
    final now = data.store.now();
    await data.store.save(measurementsTable, {
      'kind': 'weight',
      'value': fromDisplay(
        double.parse(_value.text),
        Quantity.mass,
        data.units,
      ),
      'measured_on': formatDate(now),
      'measured_at': formatInstant(now),
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final now = data.store.now();
    final last = latestOf(data.measurements, MeasurementKind.weight);
    final doneToday = last?.measuredOn == formatDate(now);
    final due = isDue(last, weighEveryDays, now);
    return Panel(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text('Weight', style: theme.textTheme.titleMedium),
            if (last != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 8,
                children: [
                  Text(
                    formatValue(last.value, Quantity.mass, data.units),
                    style: theme.textTheme.headlineSmall,
                  ),
                  Expanded(
                    child: Text(
                      doneToday ? 'today' : showDate(last.measuredOn),
                    ),
                  ),
                ],
              ),
            if (due)
              const Text('Weigh in once a week, at the same time of day.'),
            if (!doneToday)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: NumberField.forKind(
                      MeasurementKind.weight,
                      data.units,
                      key: const Key('weigh-in'),
                      controller: _value,
                      label: 'Today',
                      required: true,
                      showHelp: false,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => _save(data),
                    child: const Text('Save'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Used where no goal has been chosen yet.
void openGoal(BuildContext context) =>
    openForm(context, 'Your goal', (close) => GoalForm(onSaved: close));
