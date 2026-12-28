import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/food.dart';
import 'account_data.dart';
import 'add_food.dart';
import 'food_day.dart';
import 'food_widgets.dart';
import 'meals.dart';
import 'widgets.dart';

/// Today's calories, what is planned to eat, and the way to log more.
class TodayFood extends StatelessWidget {
  const TodayFood({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final today = formatDate(data.store.now());
    final logs = data.foodLogs.where((l) => l.eatenOn == today);
    final meals = data.planMeals.where((m) => m.day == today).toList();
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text('Food', style: theme.textTheme.titleMedium),
                DaySummary(
                  total: logsTotal(logs).total,
                  targets: data.targetsOn(today),
                ),
              ],
            ),
          ),
          if (meals.isNotEmpty || data.ownFoodOn(today))
            Column(
              children: [
                for (final m in meals)
                  MealTile(meal: m, onTap: () => openMeal(context, m.id)),
                for (final f in data.ownFoodsOn(today))
                  PlannedFoodTile(food: f, day: today),
              ],
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: MealNotice(inside: true),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => openAddFood(context, day: today),
                    icon: const Icon(Icons.add),
                    label: const Text('Add food'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => openFoodDay(context, today),
                    child: const Text('See the day'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WaterCard extends StatelessWidget {
  const WaterCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final today = formatDate(data.store.now());
    final logs = data.water.where((w) => w.drunkOn == today).toList();
    final drunk = logs.fold(0.0, (sum, w) => sum + w.ml);
    final target = data.waterTargetOn(today);
    final us = data.units == UnitSystem.us;
    String amount(double ml) =>
        us ? '${(ml / mlPerOz).round()}' : formatThousands(ml);
    final unit = us ? 'oz' : 'ml';
    final glasses = us
        ? [
            for (final oz in const [8, 12, 16]) oz * mlPerOz,
          ]
        : const [250.0, 330.0, 500.0];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (target == null)
            Text(
              'Water, ${amount(drunk)} $unit',
              style: theme.textTheme.titleMedium,
            )
          else ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Water', style: theme.textTheme.titleMedium),
                Text('${amount(drunk)} of ${amount(target)} $unit'),
              ],
            ),
            Meter(share: drunk / target),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final ml in glasses)
                ActionChip(
                  avatar: const Icon(Icons.add),
                  label: Text('${amount(ml)} $unit'),
                  onPressed: () => unawaited(
                    data.store.save(waterLogsTable, {
                      'drunk_on': today,
                      'ml': ml,
                      'logged_at': formatInstant(data.store.now()),
                    }),
                  ),
                ),
              if (logs.isNotEmpty)
                TextButton(
                  onPressed: () => unawaited(
                    data.store.delete(waterLogsTable, logs.last.id),
                  ),
                  child: const Text('Undo'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
