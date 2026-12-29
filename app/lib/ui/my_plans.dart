import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/custom_plans.dart';
import '../logic/food.dart';
import '../logic/training.dart';
import '../sync/sync_engine.dart';
import 'account_data.dart';
import 'add_food.dart';
import 'exercise_picture.dart';
import 'food_widgets.dart';
import 'forecast.dart';
import 'nutrition.dart';
import 'plan_data.dart';
import 'predictor.dart';
import 'share.dart';
import 'subscription.dart';
import 'widgets.dart';

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// The plans a person can choose from, and the forecast of the one in use.
class MyPlans extends StatelessWidget {
  const MyPlans({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final open = data.canBuildPlans;
    final full = data.customPlans.length >= maxCustomPlans;
    String contents(PlanOverview o) => [
      if (o.hasWorkouts)
        '${o.timesAWeek} ${o.timesAWeek == 1 ? 'workout' : 'workouts'} a week',
      if (o.plan.calories case final kcal?)
        '${formatThousands(kcal)} kcal a day',
      if (!o.hasWorkouts && o.plan.calories == null) 'Nothing in it yet',
    ].join(', ');

    Future<void> create() async {
      final name = await _askName(context, title: 'Name your plan');
      if (name == null || !context.mounted) return;
      final id = await createPlan(data.store, name);
      if (context.mounted) _open(context, CustomPlanPage(planId: id));
    }

    final suggested = data.suggestedOverview;
    final following = data.ownPlan?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const ForecastPanel(),
        if (!open)
          const ClosedNotice(
            title: 'Building plans has stopped',
            text: 'You can still follow the plans you made and read your predictions.',
          ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              ListTile(
                title: const Text('Suggested plan'),
                subtitle: Text(
                  suggested == null
                      ? 'Made for you each week'
                      : contents(suggested),
                ),
                trailing: following == null
                    ? const _Following()
                    : TextButton(
                        onPressed: () => unawaited(followPlan(context, null)),
                        child: const Text('Follow'),
                      ),
              ),
              for (final p in data.customPlans)
                ListTile(
                  title: Text(p.name),
                  subtitle: Text(contents(data.overviewOf(p))),
                  trailing: following == p.id
                      ? const _Following()
                      : const Icon(Icons.chevron_right),
                  onTap: () => _open(context, CustomPlanPage(planId: p.id)),
                ),
            ],
          ),
        ),
        if (open) ...[
          if (full)
            const Text(
              'You can keep $maxCustomPlans plans of your own. Remove one to make another.',
            )
          else
            FilledButton.icon(
              onPressed: create,
              icon: const Icon(Icons.add),
              label: const Text('Build your own plan'),
            ),
          if (data.overviews.any((o) => o.hasWorkouts || o.hasFood))
            FilledButton.tonalIcon(
              onPressed: () => openPredictor(context),
              icon: const Icon(Icons.insights),
              label: const Text('Predict and compare results'),
            ),
        ],
      ],
    );
  }
}

class _Following extends StatelessWidget {
  const _Following();
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(
        Icons.check_circle,
        size: 20,
        color: Theme.of(context).colorScheme.primary,
      ),
      const Text('Following'),
    ],
  );
}

/// Follows a plan from today. Null is the suggested one.
Future<void> followPlan(BuildContext context, String? planId) async {
  final data = AccountScope.of(context);
  await choosePlan(data.store, planId);
  // The suggested meals give more on training days, which may have changed.
  if (data.canBuildPlans &&
      data.sync.phase.value != SyncPhase.signedOut &&
      data.mealPlans.isNotEmpty) {
    unawaited(data.account.plans.replan(PlanKind.meals));
  }
  if (context.mounted) {
    showNotice(
      context,
      planId == null
          ? 'You follow the suggested plan again'
          : 'You follow this plan from today',
    );
  }
}

Future<String?> _askName(
  BuildContext context, {
  required String title,
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(title: title, initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial});
  final String title;
  final String initial;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final name = _text.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('name'),
      controller: _text,
      autofocus: true,
      maxLength: 60,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _done, child: const Text('Save')),
    ],
  );
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String text,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    ) ??
    false;

/// Weekdays to pick from. At least one always stays chosen.
class DaysField extends StatelessWidget {
  const DaysField({super.key, required this.days, required this.onChanged});
  final Set<String> days;
  final ValueChanged<Set<String>>? onChanged;

  @override
  Widget build(BuildContext context) => FieldGroup(
    title: 'Days',
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final MapEntry(:key, value: name) in weekdays.entries)
          FilterChip(
            label: Text(name.substring(0, 3)),
            showCheckmark: false,
            selected: days.contains(key),
            onSelected: onChanged == null
                ? null
                : (on) {
                    final next = on ? {...days, key} : ({...days}..remove(key));
                    if (next.isNotEmpty) onChanged!(next);
                  },
          ),
      ],
    ),
  );
}

/// One of the person's own plans: what is in it and what it adds up to.
/// Every change is saved right away.
class CustomPlanPage extends StatefulWidget {
  const CustomPlanPage({super.key, required this.planId});
  final String planId;
  @override
  State<CustomPlanPage> createState() => _CustomPlanPageState();
}

class _CustomPlanPageState extends State<CustomPlanPage> {
  /// The weekday whose food is shown, or null for food eaten every day.
  String? _day;

  /// Whether the person picked [_day]. Until then it is today when nothing is
  /// eaten every day.
  bool _picked = false;
  bool _busy = false;

  Future<void> _copy(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await work();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final plan = data.customPlans
        .where((p) => p.id == widget.planId)
        .firstOrNull;
    if (plan == null) return const Scaffold();
    final open = data.canBuildPlans;
    final workouts = data.workoutsOf(plan.id);
    final foods = data.foodsOf(plan.id);
    final overview = data.overviewOf(plan);
    final following = data.ownPlan?.id == plan.id;
    final weight = data.starting?.weightKg;

    Future<void> remove() async {
      final navigator = Navigator.of(context);
      if (!await _confirm(
        context,
        title: 'Remove ${plan.name}?',
        text: 'The plan goes away on all your devices. What you logged stays.',
      )) {
        return;
      }
      navigator.pop();
      await deletePlan(data.store, plan.id);
    }

    Future<void> newWorkout() async {
      final name = await _askName(context, title: 'Name the workout');
      if (name == null) return;
      final id = await addWorkout(
        data.store,
        plan.id,
        title: name,
        days: const ['mon'],
        before: workouts,
      );
      if (context.mounted) {
        _open(context, CustomWorkoutPage(workoutId: id));
      }
    }

    final everyDay = foods.where((f) => f.days.length == 7).toList();
    if (!_picked) {
      _day = everyDay.isEmpty && foods.isNotEmpty
          ? weekdayOf(data.store.now())
          : null;
    }
    void show(String? day) => setState(() {
      _picked = true;
      _day = day;
    });
    final shown = _day == null ? everyDay : foodsOn(_day!, foods);
    return Scaffold(
      appBar: AppBar(
        title: Text(plan.name),
        actions: [
          if (workouts.isNotEmpty)
            IconButton(
              tooltip: 'Share plan',
              icon: const Icon(Icons.share),
              onPressed: () => openShare(
                context,
                ownPlanToShare(data, plan, overview.plan.calories),
              ),
            ),
          if (open)
            IconButton(
              tooltip: 'Rename',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final name = await _askName(
                  context,
                  title: 'Rename the plan',
                  initial: plan.name,
                );
                if (name != null) {
                  await change(data.store, customPlansTable, plan.id, {
                    'name': name,
                  });
                }
              },
            ),
          IconButton(
            tooltip: 'Remove plan',
            icon: const Icon(Icons.delete_outline),
            onPressed: remove,
          ),
        ],
      ),
      body: PageBody(
        children: [
          PlanTotals(overview: overview),
          if (overview.hasFood || overview.hasWorkouts) ...[
            if (open)
              FilledButton.icon(
                onPressed: () => openPredictor(context, planId: plan.id),
                icon: const Icon(Icons.insights),
                label: const Text('Predict my results'),
              ),
            if (following)
              TextButton(
                onPressed: () => unawaited(followPlan(context, null)),
                child: const Text('Stop following this plan'),
              )
            else
              FilledButton.tonal(
                onPressed: () => unawaited(followPlan(context, plan.id)),
                child: const Text('Follow this plan'),
              ),
          ],
          if (_busy) const LinearProgressIndicator(),
          _Section(
            title: 'Exercise',
            children: [
              if (workouts.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'No workouts yet. Without them, this plan keeps your suggested workouts.',
                  ),
                ),
              for (final w in workouts)
                ListTile(
                  leading: Icon(kindIcon(TrainingKind.fromWire(w.kind))),
                  title: Text(w.title),
                  subtitle: Text(
                    [
                      describeDays(w.days),
                      '${w.minutes} min',
                      if (weight != null)
                        '${formatThousands(weeklyOf(w).perKg * weight)} kcal each time',
                    ].join(', '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(
                    context,
                    w.effort == null
                        ? CustomWorkoutPage(workoutId: w.id)
                        : ActivityPage(planId: plan.id, workoutId: w.id),
                  ),
                ),
              if (open)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Wrap(
                    children: [
                      if (workouts.isEmpty && data.suggestedWeek.isNotEmpty)
                        TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _copy(() {
                                  final week = data.suggestedWeek;
                                  return copyWorkouts(
                                    data.store,
                                    plan.id,
                                    week,
                                    {
                                      for (final s in week)
                                        s.id: data.suggestedItemsOf(s.id),
                                    },
                                    level: data.suits.level,
                                    limits: data.suits.limits,
                                  );
                                }),
                          icon: const Icon(Icons.copy_all),
                          label: const Text('Start from my suggested workouts'),
                        ),
                      TextButton.icon(
                        onPressed: newWorkout,
                        icon: const Icon(Icons.add),
                        label: const Text('Add a workout'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _open(context, ActivityPage(planId: plan.id)),
                        icon: const Icon(Icons.directions_run),
                        label: const Text('Add another activity'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          _Section(
            title: 'Food',
            children: [
              if (foods.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'No food yet. Without it, this plan keeps your suggested meals.',
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Every day'),
                      selected: _day == null,
                      onSelected: (_) => show(null),
                    ),
                    for (final MapEntry(:key, value: name) in weekdays.entries)
                      ChoiceChip(
                        label: Text(name.substring(0, 3)),
                        selected: _day == key,
                        onSelected: (_) => show(key),
                      ),
                  ],
                ),
              ),
              if (_day != null && shown.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${weekdays[_day]}: ${formatThousands(shown.fold(0.0, (sum, f) => sum + caloriesOf(itemOfPlanFood(f))))} kcal',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              if (_day == null && everyDay.isEmpty && foods.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Nothing is the same every day. Pick a day to see its food.',
                  ),
                ),
              for (final slot in MealSlot.values)
                for (final f in shown.where((f) => f.slot == slot.wire))
                  ListTile(
                    title: Text(f.name),
                    subtitle: Text(
                      [
                        slot.label,
                        describeItem(itemOfPlanFood(f)),
                        '${formatThousands(caloriesOf(itemOfPlanFood(f)))} kcal',
                        if (_day != null) describeDays(f.days),
                      ].join(', '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: open
                        ? () => _open(context, PlanFoodPage(foodId: f.id))
                        : null,
                  ),
              if (open)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Wrap(
                    children: [
                      if (foods.isEmpty && data.suggestedMealWeek.isNotEmpty)
                        TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _copy(
                                  () => copyMeals(
                                    data.store,
                                    plan.id,
                                    data.suggestedMealWeek,
                                  ),
                                ),
                          icon: const Icon(Icons.copy_all),
                          label: const Text('Start from my suggested meals'),
                        ),
                      TextButton.icon(
                        onPressed: () => _open(
                          context,
                          _AddPlanFood(planId: plan.id, day: _day),
                        ),
                        icon: const Icon(Icons.add),
                        label: Text(
                          _day == null
                              ? 'Add food for every day'
                              : 'Add food for ${weekdays[_day]}',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ...children,
      ],
    ),
  );
}

/// The same page that logs food, saving into a plan instead.
class _AddPlanFood extends StatelessWidget {
  const _AddPlanFood({required this.planId, required this.day});
  final String planId;
  final String? day;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    return AddFoodPage(
      title: day == null ? 'Food for every day' : 'Food for ${weekdays[day]}',
      day: formatDate(data.store.now()),
      slot: MealSlot.breakfast,
      table: customPlanFoodsTable,
      add: (item, slot) => addPlanFood(
        data.store,
        planId,
        item,
        days: day == null ? weekdays.keys : [day!],
        slot: slot,
        before: data.foodsOf(planId),
      ),
    );
  }
}

/// What an average day of a plan comes to, kept up to date while building.
class PlanTotals extends StatelessWidget {
  const PlanTotals({super.key, required this.overview});
  final PlanOverview overview;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final o = overview;
    final start = data.starting;
    if (!o.hasFood && !o.hasWorkouts) {
      return const Text(
        'Add workouts, food or both. The app adds them up here and can then predict what they would do.',
      );
    }
    final days = o.foodDays;
    double of(Nutrient n) => days == 0 ? 0 : o.food.of(n) / days;
    final burned = start == null
        ? null
        : start.body.maintenance +
              changeOf(start, o.plan).activity * start.weightKg;
    final gap = burned == null || !o.hasFood
        ? null
        : of(Nutrient.calories) - burned;
    final score = data.scoreOf(o);
    final protein = of(Nutrient.protein);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('An average day', style: theme.textTheme.titleMedium),
          if (o.hasFood)
            ValueLine(
              'Eaten',
              '${formatThousands(of(Nutrient.calories))} kcal',
            ),
          if (burned != null)
            ValueLine('Burned, about', '${formatThousands(burned)} kcal'),
          if (gap != null)
            ValueLine(
              'Difference',
              gap.abs() < 50
                  ? 'About even'
                  : '${formatThousands(gap.abs())} kcal ${gap < 0 ? 'less' : 'more'} than burned',
            ),
          if (o.hasFood) ...[
            ValueLine(
              'Protein',
              start == null
                  ? '${protein.round()} g'
                  : data.units == UnitSystem.us
                  ? '${protein.round()} g, ${(protein / kgToLb(start.weightKg)).toStringAsFixed(1)} g per lb you weigh'
                  : '${protein.round()} g, ${(protein / start.weightKg).toStringAsFixed(1)} g per kg you weigh',
            ),
            ValueLine('Carbs', '${of(Nutrient.carbs).round()} g'),
            ValueLine('Fat', '${of(Nutrient.fat).round()} g'),
            if (days < 7)
              Text(
                '${7 - days} ${days == 6 ? 'day has' : 'days have'} no food yet. The average is over the $days ${days == 1 ? 'day that has' : 'days that have'} some.',
                style: theme.textTheme.bodySmall,
              ),
          ],
          if (score != null && score.known > 0) ...[
            const Divider(),
            Text(
              '${score.met.length} of ${score.known} daily needs met'
              '${score.low.isEmpty ? '' : '. Lowest: ${score.low.take(3).map((n) => n.label).join(', ')}'}.',
            ),
            if (score.over.isNotEmpty)
              Row(
                spacing: 6,
                children: [
                  Icon(
                    Icons.warning_amber,
                    size: 18,
                    color: theme.colorScheme.error,
                  ),
                  Expanded(
                    child: Text(
                      'Over the limit: ${score.over.map((n) => n.label).join(', ')}',
                    ),
                  ),
                ],
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () =>
                    _open(context, PlanNutritionPage(planId: o.id)),
                child: const Text('Vitamins and minerals'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Every nutrient of an average day of a plan against the daily needs.
class PlanNutritionPage extends StatelessWidget {
  const PlanNutritionPage({super.key, required this.planId});
  final String? planId;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final o = data.overviews.where((o) => o.id == planId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Vitamins and minerals')),
      body: PageBody(
        children: [
          if (o == null || !o.hasFood)
            const Text('This plan has no food yet.')
          else ...[
            Text(
              'An average day of ${o.name}, against what you need in a day. '
              'Vitamins and minerals even out over a week, so no single day has to reach everything.',
            ),
            NutrientPanels(
              total: o.food,
              days: o.foodDays,
              targets: data.needsFor(o),
              showTips: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// One workout of a plan: its days and exercises.
class CustomWorkoutPage extends StatelessWidget {
  const CustomWorkoutPage({super.key, required this.workoutId});
  final String workoutId;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final w = data.customWorkouts.where((w) => w.id == workoutId).firstOrNull;
    if (w == null) return const Scaffold();
    final open = data.canBuildPlans;
    final exercises = data.customExercises[w.id] ?? const <CustomExercise>[];
    Future<void> set(Map<String, Object?> fields) =>
        change(data.store, customWorkoutsTable, w.id, fields);
    Future<void> refresh() => refreshWorkout(
      data.store,
      w.id,
      level: data.suits.level,
      limits: data.suits.limits,
    );

    Future<void> move(int index, int by) async {
      final a = exercises[index], b = exercises[index + by];
      await change(data.store, customExercisesTable, a.id, {
        'position': index + by,
      });
      await change(data.store, customExercisesTable, b.id, {'position': index});
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(w.title),
        actions: [
          if (open)
            IconButton(
              tooltip: 'Rename',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final name = await _askName(
                  context,
                  title: 'Rename the workout',
                  initial: w.title,
                );
                if (name != null) await set({'title': name});
              },
            ),
          IconButton(
            tooltip: 'Remove workout',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (await _confirm(
                context,
                title: 'Remove ${w.title}?',
                text: 'Workouts you have done stay.',
              )) {
                navigator.pop();
                await deleteCustomWorkout(data.store, w.id);
              }
            },
          ),
        ],
      ),
      body: PageBody(
        children: [
          DaysField(
            days: w.days.toSet(),
            onChanged: open ? (days) => set({'days': days.toList()}) : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Warm-up and cool-down'),
            subtitle: const Text(
              'Chosen for the muscles you train. Yoga and Tai Chi do not need them.',
            ),
            value: w.warmUp == 1,
            onChanged: open
                ? (on) async {
                    await set({'warm_up': on ? 1 : 0});
                    await refresh();
                  }
                : null,
          ),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    exercises.isEmpty
                        ? 'No exercises yet'
                        : 'Exercises, about ${w.minutes} min in all',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                for (final (i, e) in exercises.indexed)
                  ListTile(
                    leading: ExercisePicture(
                      exercise: exerciseLibrary[e.exerciseId],
                      size: 48,
                      moving: false,
                    ),
                    title: Text(exerciseName(e.exerciseId)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_dose(e)),
                        if (_caution(data, e.exerciseId) case final text?)
                          Text(
                            text,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                      ],
                    ),
                    trailing: open && i > 0
                        ? IconButton(
                            tooltip: 'Move up',
                            icon: const Icon(Icons.arrow_upward),
                            onPressed: () => move(i, -1),
                          )
                        : null,
                    onTap: open
                        ? () async {
                            await showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  _DoseDialog(exercise: e, store: data.store),
                            );
                            await refresh();
                          }
                        : null,
                  ),
              ],
            ),
          ),
          if (open)
            FilledButton.icon(
              onPressed: () =>
                  _open(context, PickExercisePage(workoutId: w.id)),
              icon: const Icon(Icons.add),
              label: const Text('Add exercises'),
            ),
        ],
      ),
    );
  }
}

String _dose(CustomExercise e) {
  final exercise = exerciseLibrary[e.exerciseId];
  final amount = e.seconds != null
      ? describeSeconds(e.seconds!)
      : '${e.reps} reps';
  return '${e.sets > 1 ? '${e.sets} sets of ' : ''}$amount'
      '${exercise?.eachSide ?? false ? ', each side' : ''}';
}

/// Why an exercise may not suit the person, or null when it does. It can be
/// chosen all the same.
String? _caution(AccountData data, String exerciseId) {
  final e = exerciseLibrary[exerciseId], limits = data.limits;
  if (e == null || limits == null || limits.allows(e)) return null;
  if (limits.pregnant && !e.pregnancySafe) {
    return 'Not advised during pregnancy';
  }
  final areas = e.strains.where(limits.areas.contains).toList();
  if (areas.isNotEmpty) {
    return 'Strains your ${areas.map((a) => a.replaceAll('_', ' ')).join(' and ')}';
  }
  return 'Ask your doctor before doing this one';
}

class _DoseDialog extends StatefulWidget {
  const _DoseDialog({required this.exercise, required this.store});
  final CustomExercise exercise;
  final LocalStore store;
  @override
  State<_DoseDialog> createState() => _DoseDialogState();
}

class _DoseDialogState extends State<_DoseDialog> {
  final _form = GlobalKey<FormState>();
  late final CustomExercise _e = widget.exercise;
  late final bool _long = (_e.seconds ?? 0) >= 300;
  late final _sets = TextEditingController(text: '${_e.sets}');
  late final _amount = TextEditingController(
    text: _e.seconds == null
        ? '${_e.reps}'
        : _long
        ? formatNumber(_e.seconds! / 60)
        : '${_e.seconds}',
  );
  late final _rest = TextEditingController(text: '${_e.restSeconds}');

  @override
  void dispose() {
    _sets.dispose();
    _amount.dispose();
    _rest.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final amount = double.parse(_amount.text);
    await change(widget.store, customExercisesTable, _e.id, {
      'sets': double.parse(_sets.text).round(),
      if (_e.seconds == null)
        'reps': amount.round()
      else
        'seconds': (_long ? amount * 60 : amount).round(),
      'rest_seconds': double.parse(_rest.text).round(),
    });
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(exerciseName(_e.exerciseId)),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          NumberField(
            key: const Key('dose-sets'),
            controller: _sets,
            label: 'Sets',
            min: 1,
            max: 20,
            required: true,
          ),
          NumberField(
            key: const Key('dose-amount'),
            controller: _amount,
            label: _e.seconds == null ? 'Reps' : 'Time',
            unit: _e.seconds == null
                ? null
                : _long
                ? 'min'
                : 'sec',
            min: 1,
            max: _long ? 240 : (_e.seconds == null ? 200 : 600),
            required: true,
          ),
          NumberField(
            controller: _rest,
            label: 'Rest between sets',
            unit: 'sec',
            min: 0,
            max: 900,
            required: true,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () async {
          final navigator = Navigator.of(context);
          await widget.store.delete(customExercisesTable, _e.id);
          navigator.pop();
        },
        child: const Text('Remove'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

/// The library to choose from. One tap adds an exercise to the workout.
class PickExercisePage extends StatefulWidget {
  const PickExercisePage({super.key, required this.workoutId});
  final String workoutId;
  @override
  State<PickExercisePage> createState() => _PickExercisePageState();
}

class _PickExercisePageState extends State<PickExercisePage> {
  static const _parts = {
    LibraryPart.strength: 'Strength',
    LibraryPart.cardio: 'Cardio',
    LibraryPart.yoga: 'Yoga',
    LibraryPart.taiChi: 'Tai Chi',
    LibraryPart.pilates: 'Pilates',
    LibraryPart.stretch: 'Stretches',
  };
  LibraryPart _part = LibraryPart.strength;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final chosen = data.customExercises[widget.workoutId] ?? const [];
    final words = _query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    final options = [
      for (final part in _query.isEmpty ? [_part] : _parts.keys)
        ...exercisesOf(part),
    ].where((e) => words.every(e.name.toLowerCase().contains)).toList();

    Future<void> add(Exercise e) async {
      await addExercise(data.store, widget.workoutId, e, chosen);
      await refreshWorkout(
        data.store,
        widget.workoutId,
        level: data.suits.level,
        limits: data.suits.limits,
      );
      if (context.mounted) showNotice(context, '${e.name} added');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add exercises'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
      body: PageBody(
        children: [
          TextField(
            key: const Key('exercise-search'),
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: const InputDecoration(
              labelText: 'Search exercises',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          if (_query.isEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, value: label) in _parts.entries)
                  ChoiceChip(
                    label: Text(label),
                    selected: key == _part,
                    onSelected: (_) => setState(() => _part = key),
                  ),
              ],
            ),
          if (options.isEmpty)
            const Text(
              'Nothing found. You can add an activity of your own to the plan instead.',
            )
          else
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (final e in options)
                    ListTile(
                      leading: ExercisePicture(
                        exercise: e,
                        size: 48,
                        moving: false,
                      ),
                      title: Text(e.name),
                      subtitle: Text(
                        [
                          const [
                            'Beginner',
                            'Intermediate',
                            'Advanced',
                          ][e.level - 1],
                          ?_caution(data, e.id),
                        ].join('. '),
                      ),
                      trailing: chosen.any((c) => c.exerciseId == e.id)
                          ? const Icon(Icons.check, semanticLabel: 'Added')
                          : const Icon(Icons.add, semanticLabel: 'Add'),
                      onTap: () => add(e),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Something that is not in the library, such as swimming or a team sport.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key, required this.planId, this.workoutId});
  final String planId;

  /// Null adds a new one.
  final String? workoutId;
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _minutes = TextEditingController(text: '30');
  String _effort = 'moderate';
  Set<String> _days = {'mon'};
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final w = AccountScope.of(context).customWorkouts
        .where((w) => w.id == widget.workoutId)
        .firstOrNull;
    if (w == null) return;
    _name.text = w.title;
    _minutes.text = '${w.minutes}';
    _effort = w.effort ?? 'moderate';
    _days = w.days.toSet();
  }

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _save(AccountData data) async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final minutes = double.parse(_minutes.text).round();
    if (widget.workoutId case final id?) {
      await change(data.store, customWorkoutsTable, id, {
        'title': _name.text,
        'minutes': minutes,
        'effort': _effort,
        'days': _days.toList(),
      });
    } else {
      await addWorkout(
        data.store,
        widget.planId,
        title: _name.text,
        days: _days,
        kind: TrainingKind.cardio,
        minutes: minutes,
        effort: _effort,
        before: data.workoutsOf(widget.planId),
      );
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final open = data.canBuildPlans;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.workoutId == null ? 'Add an activity' : 'Your activity',
        ),
        actions: [
          if (widget.workoutId case final id?)
            IconButton(
              tooltip: 'Remove activity',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                Navigator.pop(context);
                await deleteCustomWorkout(data.store, id);
              },
            ),
        ],
      ),
      body: PageBody(
        children: [
          const Text(
            'For anything that is not in our exercises, such as swimming, hiking or football.',
          ),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                TextFormField(
                  key: const Key('activity-name'),
                  controller: _name,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Activity',
                    counterText: '',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'This is needed' : null,
                ),
                NumberField(
                  key: const Key('activity-minutes'),
                  controller: _minutes,
                  label: 'How long',
                  unit: 'min',
                  min: 1,
                  max: 600,
                  required: true,
                ),
                ChoiceField(
                  title: 'How hard it feels',
                  options: effortLabels,
                  value: _effort,
                  onChanged: (v) => setState(() => _effort = v),
                ),
                DaysField(
                  days: _days,
                  onChanged: (v) => setState(() => _days = v),
                ),
                if (open)
                  FilledButton(
                    onPressed: () => _save(data),
                    child: const Text('Save'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Changes one food of a plan.
class PlanFoodPage extends StatefulWidget {
  const PlanFoodPage({super.key, required this.foodId});
  final String foodId;
  @override
  State<PlanFoodPage> createState() => _PlanFoodPageState();
}

class _PlanFoodPageState extends State<PlanFoodPage> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  CustomPlanFood? _food;
  Set<String> _days = const {};
  String _slot = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_food != null) return;
    final f = AccountScope.of(context).customPlanFoods
        .where((f) => f.id == widget.foodId)
        .firstOrNull;
    if (f == null) return;
    _food = f;
    _amount.text = formatNumber2(f.amount);
    _days = f.days.toSet();
    _slot = f.slot;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(LocalStore store, CustomPlanFood f) async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final amount = double.parse(_amount.text), by = amount / f.amount;
    await change(store, customPlanFoodsTable, f.id, {
      'amount': amount,
      'grams': f.grams == null ? null : tidy(f.grams! * by),
      'nutrients': scaled(f.nutrients, by),
      'days': _days.toList(),
      'slot': _slot,
    });
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final f = _food;
    if (f == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(
        title: Text(f.name),
        actions: [
          IconButton(
            tooltip: 'Remove food',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              Navigator.pop(context);
              await data.store.delete(customPlanFoodsTable, f.id);
            },
          ),
        ],
      ),
      body: PageBody(
        children: [
          Form(
            key: _form,
            child: NumberField(
              key: const Key('plan-food-amount'),
              controller: _amount,
              label: 'Amount',
              unit: f.unit,
              min: 0.01,
              max: 10000,
              required: true,
            ),
          ),
          ChoiceField(
            title: 'Meal',
            options: {for (final s in MealSlot.values) s.wire: s.label},
            value: _slot,
            onChanged: (v) => setState(() => _slot = v),
          ),
          DaysField(days: _days, onChanged: (v) => setState(() => _days = v)),
          FilledButton(
            onPressed: () => _save(data.store, f),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
