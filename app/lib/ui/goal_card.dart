import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/insights.dart';
import 'account_data.dart';
import 'labels.dart';
import 'today.dart';
import 'widgets.dart';

/// The main goal with a progress bar for each target.
class GoalCard extends StatelessWidget {
  const GoalCard({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final goal = data.goal;
    if (goal == null && data.targets.isEmpty) {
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text(
                goal == null
                    ? 'Your targets'
                    : goalLabels[goal.type] ?? goal.type,
                style: theme.textTheme.titleLarge,
              ),
              for (final MapEntry(:key, :value) in data.targets.entries)
                _TargetProgress(series: key, target: value, data: data),
              if (data.targets.isEmpty) ...[
                const Text('Add a target to see how far along you are.'),
                FilledButton.tonal(
                  onPressed: () => openGoal(context),
                  child: const Text('Add a target'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TargetProgress extends StatelessWidget {
  const _TargetProgress({
    required this.series,
    required this.target,
    required this.data,
  });
  final SeriesKey series;
  final Target target;
  final AccountData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String show(double v) => formatValue(v, series.kind.quantity, data.units);
    // All readings may have been deleted since the target was set.
    final current =
        latestIn(data.measurements, series)?.value ?? target.startValue;
    final progress = goalProgress(
      start: target.startValue,
      target: target.targetValue,
      current: current,
    )!;
    final by = target.targetDate == null
        ? ''
        : ' by ${showDate(target.targetDate!)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                seriesName(series),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              progress == 1 ? 'Reached' : '${(progress * 100 + 1e-6).floor()}%',
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          semanticsLabel: '${seriesName(series)} progress',
        ),
        Text(
          '${show(current)} now, from ${show(target.startValue)}. Target ${show(target.targetValue)}$by.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
