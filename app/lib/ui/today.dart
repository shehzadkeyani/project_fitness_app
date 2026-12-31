import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/insights.dart';
import 'account_data.dart';
import 'country_form.dart';
import 'goal_card.dart';
import 'goal_form.dart';
import 'home.dart';
import 'labels.dart';
import 'measure_form.dart';
import 'today_food.dart';
import 'training_panels.dart';
import 'subscription.dart';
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
    final days = data.freeDaysLeft;
    return PageBody(
      children: [
        Text(
          longDate(now),
          key: const Key('today-date'),
          style: theme.textTheme.titleMedium,
        ),
        Text(
          'Hello, ${profile.name.split(' ').first}',
          style: theme.textTheme.headlineMedium,
        ),
        if (CountryNotice.isNeeded(data)) const CountryNotice(),
        const TodayWorkout(),
        const TodayFood(),
        const WaterCard(),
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
        if (!data.canBuildPlans)
          const ClosedNotice(
            title: 'Subscribe for new plans',
            text: 'You can keep logging, and all your data stays.',
          )
        else if (days != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '$days ${days == 1 ? 'day' : 'days'} left in your free month',
            ),
            subtitle: const Text('Nothing is charged when it ends.'),
            trailing: TextButton(
              onPressed: () => openSubscription(context),
              child: const Text('See prices'),
            ),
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
