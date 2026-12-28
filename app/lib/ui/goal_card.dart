import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/insights.dart';
import 'account_data.dart';
import 'labels.dart';
import 'today.dart';
import 'widgets.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final goal = data.goal;
    if (goal == null) {
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('Choose a goal', style: theme.textTheme.titleMedium),
            const Text('Your plan and progress are built around it.'),
            FilledButton.tonal(
              onPressed: () => openGoal(context),
              child: const Text('Choose'),
            ),
          ],
        ),
      );
    }
    final kind = MeasurementKind.fromWire(goal.targetKind);
    final current = kind == null
        ? null
        : latestOf(data.measurements, kind)?.value;
    final progress = goalProgress(
      start: goal.startValue,
      target: goal.targetValue,
      current: current,
    );
    String show(double v) => formatValue(v, kind!.quantity, data.units);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Text(
                goalLabels[goal.type] ?? goal.type,
                style: theme.textTheme.titleLarge,
              ),
              if (kind != null && progress != null) ...[
                Text(
                  '${kind.label}: ${show(current!)} now, from ${show(goal.startValue!)}. '
                  'Target ${show(goal.targetValue!)}${goal.targetDate == null ? '' : ' by ${showDate(goal.targetDate!)}'}.',
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        semanticsLabel: 'Goal progress',
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ] else
                const Text('Add a target to see how far along you are.'),
            ],
          ),
        ),
      ),
    );
  }
}
