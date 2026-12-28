import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/food.dart';
import 'account_data.dart';
import 'add_food.dart';
import 'food_widgets.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'plan.dart';
import 'widgets.dart';

void openFoodDay(BuildContext context, String day) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => FoodDayPage(day: day)));

/// Everything eaten on one day, by meal.
class FoodDayPage extends StatefulWidget {
  const FoodDayPage({super.key, required this.day});
  final String day;
  @override
  State<FoodDayPage> createState() => _FoodDayPageState();
}

class _FoodDayPageState extends State<FoodDayPage> {
  late String _day = widget.day;
  Stream<List<FoodLog>>? _logs;

  void _go(int by) => setState(() {
    _day = nextDay(_day, by);
    _logs = null;
  });

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final today = formatDate(data.store.now());
    final before = nextDay(_day, -1);
    // The day before is there too, to repeat its meals.
    _logs ??= data.store.watchFoodLogs(before, _day);
    return Scaffold(
      appBar: AppBar(title: const Text('What you ate')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openAddFood(context, day: _day),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: StreamBuilder(
        key: ValueKey(_day),
        stream: _logs,
        builder: (context, loaded) {
          final all = loaded.data;
          if (all == null) return const SizedBox.shrink();
          final logs = all.where((l) => l.eatenOn == _day).toList();
          final earlier = all.where((l) => l.eatenOn == before).toList();
          final yesterday = _day == today ? 'yesterday' : dayName(before);
          return PageBody(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Day before',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _go(-1),
                  ),
                  Expanded(
                    child: Text(
                      _day == today
                          ? 'Today'
                          : '${dayName(_day)}, ${showDate(_day)}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Day after',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _day == today ? null : () => _go(1),
                  ),
                ],
              ),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    DaySummary(
                      total: logsTotal(logs).total,
                      targets: data.targetsOn(_day),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => openNutrition(context, _day),
                        child: const Text('Vitamins and minerals'),
                      ),
                    ),
                  ],
                ),
              ),
              if (logs.isEmpty && earlier.isNotEmpty)
                FilledButton.tonal(
                  onPressed: () =>
                      unawaited(repeatLogs(data.store, earlier, day: _day)),
                  child: Text('Copy everything from $yesterday'),
                ),
              for (final slot in MealSlot.values)
                _Meal(
                  day: _day,
                  slot: slot,
                  logs: logs.where((l) => l.slot == slot.wire).toList(),
                  earlier: logs.isEmpty
                      ? const []
                      : earlier.where((l) => l.slot == slot.wire).toList(),
                  yesterday: yesterday,
                ),
              // Room for the button that floats over the page.
              const SizedBox(height: 56),
            ],
          );
        },
      ),
    );
  }
}

class _Meal extends StatelessWidget {
  const _Meal({
    required this.day,
    required this.slot,
    required this.logs,
    required this.earlier,
    required this.yesterday,
  });
  final String day;
  final MealSlot slot;
  final List<FoodLog> logs;
  final List<FoodLog> earlier;
  final String yesterday;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final calories = logs.fold(0.0, (sum, l) => sum + caloriesOf(itemOfLog(l)));
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(slot.label, style: theme.textTheme.titleMedium),
                ),
                if (logs.isNotEmpty) Text('${formatThousands(calories)} kcal'),
                IconButton(
                  tooltip: 'Add to ${slot.label.toLowerCase()}',
                  icon: const Icon(Icons.add),
                  onPressed: () => openAddFood(context, day: day, slot: slot),
                ),
              ],
            ),
          ),
          for (final l in logs)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(l.name),
              subtitle: Text([?l.brand, describeItem(itemOfLog(l))].join(', ')),
              trailing: Text(
                '${formatThousands(caloriesOf(itemOfLog(l)))} kcal',
              ),
              onTap: () => unawaited(
                showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  constraints: const BoxConstraints(maxWidth: 640),
                  builder: (_) => _EditLog(log: l, data: data),
                ),
              ),
            ),
          if (logs.isEmpty && earlier.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextButton(
                  onPressed: () =>
                      unawaited(repeatLogs(data.store, earlier, day: day)),
                  child: Text(
                    'Same as $yesterday: ${earlier.map((l) => l.name).join(', ')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          if (logs.length > 1)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextButton(
                  onPressed: () async {
                    final name = await _askName(
                      context,
                      'My ${slot.label.toLowerCase()}',
                    );
                    if (name == null) return;
                    await saveFavorite(data.store, name, [
                      for (final l in logs) itemOfLog(l),
                    ]);
                    if (context.mounted) {
                      showNotice(context, 'Saved to your favorites');
                    }
                  },
                  child: const Text('Save this meal as a favorite'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> _askName(BuildContext context, String first) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(first: first),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.first});
  final String first;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.first);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Name this meal'),
    content: TextField(
      controller: _name,
      autofocus: true,
      maxLength: 100,
      decoration: const InputDecoration(labelText: 'Name', counterText: ''),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

/// Changes the amount or the meal of something logged, or removes it.
class _EditLog extends StatefulWidget {
  const _EditLog({required this.log, required this.data});
  final FoodLog log;
  final AccountData data;
  @override
  State<_EditLog> createState() => _EditLogState();
}

class _EditLogState extends State<_EditLog> {
  late final _amount = TextEditingController(
    text: formatNumber2(widget.log.amount),
  );
  late String _slot = widget.log.slot;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = widget.data.store;
    final amount = double.tryParse(_amount.text);
    if (amount == null || amount < 0.01 || amount > 10000) return;
    final navigator = Navigator.of(context);
    if (formatNumber2(widget.log.amount) != formatNumber2(amount)) {
      await changeAmount(store, widget.log, amount);
    }
    if (_slot != widget.log.slot) {
      await moveToSlot(store, widget.log, MealSlot.fromWire(_slot)!);
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.log, store = widget.data.store;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(log.name, style: Theme.of(context).textTheme.titleLarge),
            NumberField(
              key: const Key('edit-amount'),
              controller: _amount,
              label: 'How much',
              unit: RegExp(r'^\d').hasMatch(log.unit)
                  ? '× ${log.unit}'
                  : log.unit,
            ),
            ChoiceField(
              title: 'Meal',
              options: {for (final s in MealSlot.values) s.wire: s.label},
              value: _slot,
              onChanged: (v) => setState(() => _slot = v),
            ),
            FilledButton(onPressed: _save, child: const Text('Save')),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await saveFavorite(store, log.name, [itemOfLog(log)]);
                    navigator.pop();
                  },
                  child: const Text('Save as favorite'),
                ),
                TextButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await store.delete(foodLogsTable, log.id);
                    navigator.pop();
                  },
                  child: const Text('Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
