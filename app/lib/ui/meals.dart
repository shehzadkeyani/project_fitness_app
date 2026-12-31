import 'dart:async';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/local_store.dart';
import '../logic/food.dart';
import '../sync/plan_sync.dart';
import '../sync/sync_engine.dart';
import 'account_data.dart';
import 'food_widgets.dart';
import 'health_form.dart';
import 'home.dart';
import 'labels.dart';
import 'nutrition.dart';
import 'plan.dart';
import 'profile_forms.dart';
import 'today.dart';
import 'subscription.dart';
import 'widgets.dart';

/// The planned meals of one week, a day at a time.
class MealWeek extends StatefulWidget {
  const MealWeek({super.key, required this.week});
  final DateTime week;
  @override
  State<MealWeek> createState() => _MealWeekState();
}

class _MealWeekState extends State<MealWeek> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final today = formatDate(data.store.now());
    final days = [
      for (var i = 0; i < 7; i++)
        formatDate(widget.week.add(Duration(days: i))),
    ];
    final day = days.contains(_picked)
        ? _picked!
        : days.contains(today)
        ? today
        : days.first;
    final plan = data.mealPlanFor(day);
    final meals = data.planMeals.where((m) => m.day == day).toList();
    final own = data.ownFoodsOn(day);
    final total = data.plannedOn(day);
    final targets = data.targetsOn(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (!data.ownFoodOn(day)) const MealNotice(),
        if (plan != null || data.ownFoodOn(days.last)) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final d in days)
                  ChoiceChip(
                    label: Text(
                      d == today ? 'Today' : dayName(d).substring(0, 3),
                    ),
                    selected: d == day,
                    onSelected: (_) => setState(() => _picked = d),
                  ),
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dayName(day), style: theme.textTheme.titleMedium),
                      Text(
                        meals.isEmpty && own.isEmpty
                            ? 'Nothing was planned for this day.'
                            : '${formatThousands(total.of(Nutrient.calories))} kcal and '
                                  '${total.of(Nutrient.protein).round()} g protein planned',
                      ),
                      // One's own food is its own calorie target.
                      if (targets != null && own.isEmpty)
                        Text(
                          'Target ${formatThousands(targets.calories)} kcal and ${targets.protein} g'
                          '${targets.training ? ' on a training day' : ''}',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                for (final m in meals)
                  MealTile(meal: m, onTap: () => openMeal(context, m.id)),
                for (final f in own) PlannedFoodTile(food: f, day: day),
                if (meals.isNotEmpty || own.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      children: [
                        TextButton(
                          onPressed: () =>
                              openNutrition(context, day, planned: true),
                          child: const Text('Vitamins and minerals'),
                        ),
                        if (meals.isNotEmpty)
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => GroceryPage(week: widget.week),
                              ),
                            ),
                            child: const Text('Grocery list'),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (plan?.raised == 1 && own.isEmpty)
            const Text(
              'Your goal would need fewer calories than is safe to plan, so this week stays at the lowest safe amount.',
            ),
        ],
      ],
    );
  }
}

/// Says what is needed before meals can be planned. Shows nothing when all is
/// well.
class MealNotice extends StatelessWidget {
  const MealNotice({super.key, this.inside = false});

  /// Whether it already sits in a panel.
  final bool inside;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final plans = data.account.plans;
    final phase = plans.phaseOf(PlanKind.meals).value;
    final offline = data.sync.phase.value == SyncPhase.offline;
    final plan = data.mealPlanFor(formatDate(data.store.now()));
    Widget say(
      String title,
      String text, {
      String? action,
      VoidCallback? onAction,
    }) {
      if (!inside) {
        return NoticePanel(
          title: title,
          text: text,
          action: action,
          onAction: onAction,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (action != null)
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onAction,
              child: Text(action),
            ),
        ],
      );
    }

    if (data.foodLimits == null) {
      return say(
        'Get meals that fit you',
        plan == null
            ? 'Tell us how you eat and what to leave out, and we plan your meals for the week.'
            : 'Your allergies are kept on each device. Add them here too, so new meals can be planned on this one.',
        action: 'Set up meals',
        onAction: () =>
            openForm(context, 'Food', (close) => FoodForm(onSaved: close)),
      );
    }
    if (data.limits == null && data.profile?.sex == 'female') {
      return say(
        'A quick health check',
        'Meals depend on one of the answers.',
        action: 'Answer now',
        onAction: () => openHealthCheck(context),
      );
    }
    if (data.targetsOn(formatDate(data.store.now())) == null) {
      return say(
        'Add your weight',
        'Your calories are worked out from it.',
        action: 'Add weight',
        onAction: () => openMeasure(context),
      );
    }
    if (phase == PlanPhase.needsSubscription &&
        (plan == null || data.mealReplanDue)) {
      return say(
        'New meals have stopped',
        '${data.closedBecause} You can still log what you eat.',
        action: 'See subscription',
        onAction: () => openSubscription(context),
      );
    }
    if (plan == null) {
      if (offline) {
        return say(
          'Connect once to get this week’s meals',
          'Your meals arrive when you are online. After that they work without a connection.',
        );
      }
      if (phase == PlanPhase.failed) {
        return say(
          'Your meals are not ready',
          'Something went wrong while planning your meals.',
          action: 'Try again',
          onAction: () => unawaited(plans.retry()),
        );
      }
      return say('Planning your meals', 'Your meals will be here in a moment.');
    }
    if (data.mealReplanDue) {
      return say(
        'Your meals are being updated',
        offline
            ? 'New meals come by themselves when you are online again.'
            : 'The days to come will change in a moment.',
      );
    }
    if (!data.planMeals.any((m) => m.mealPlanId == plan.id)) {
      return say(
        'No recipes fit yet',
        'Nothing we have fits everything you asked for. Check the foods to leave out.',
        action: 'Change food answers',
        onAction: () =>
            openForm(context, 'Food', (close) => FoodForm(onSaved: close)),
      );
    }
    final now = mealSettingsOf({
      'sex': data.profile?.sex,
      'height_cm': data.profile?.heightCm,
      'daily_activity': data.profile?.dailyActivity,
      'diet_type': data.profile?.dietType,
      'meals_per_day': data.profile?.mealsPerDay,
    }, data.goal?.type);
    // The rules version comes first and is not something a person changed.
    String answers(String s) => s.substring(s.indexOf('/') + 1);
    if (!inside && answers(plan.settings) != answers(now)) {
      return say(
        'Your answers have changed',
        'Plan the meals still to come again? Meals you ticked stay as they are.',
        action: 'Update meals',
        onAction: () => unawaited(plans.replan(PlanKind.meals)),
      );
    }
    return const SizedBox.shrink();
  }
}

void openMeal(BuildContext context, String mealId) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => MealPage(mealId: mealId)));

/// One planned meal: the recipe, for the amount that is planned.
class MealPage extends StatefulWidget {
  const MealPage({super.key, required this.mealId});
  final String mealId;
  @override
  State<MealPage> createState() => _MealPageState();
}

class _MealPageState extends State<MealPage> {
  bool _whole = false;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final meal = data.planMeals.where((m) => m.id == widget.mealId).firstOrNull;
    final recipe = meal == null ? null : recipeOf(meal);
    if (meal == null || recipe == null) {
      return const FormPage(
        title: 'Meal',
        child: Text('Your plan has changed. Go back to see the new week.'),
      );
    }
    final log = logOfMeal(meal, data.foodLogs);
    final ahead = meal.day.compareTo(formatDate(data.store.now())) > 0;
    final shared = recipe.servings.toDouble() != meal.servings;
    final cook = _whole && shared ? recipe.servings.toDouble() : meal.servings;
    final total = scaled(recipe.perServing, meal.servings);
    double of(Nutrient n) => total[n.key] ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(recipe.name)),
      body: PageBody(
        children: [
          Text(
            '${dayName(meal.day)}, ${MealSlot.fromWire(meal.slot)!.label.toLowerCase()}, ${recipe.minutes} min',
            style: theme.textTheme.bodyLarge,
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatThousands(mealCalories(meal))} kcal',
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  'in your ${formatNumber2(meal.servings)} ${meal.servings == 1 ? 'serving' : 'servings'}: '
                  '${of(Nutrient.protein).round()} g protein, ${of(Nutrient.carbs).round()} g carbs, '
                  '${of(Nutrient.fat).round()} g fat, ${of(Nutrient.fiber).round()} g fiber',
                ),
              ],
            ),
          ),
          if (log != null)
            Row(
              spacing: 8,
              children: [
                Icon(Icons.check_circle, color: theme.colorScheme.primary),
                const Expanded(child: Text('Logged as eaten')),
                TextButton(
                  onPressed: () =>
                      unawaited(data.store.delete(foodLogsTable, log.id)),
                  child: const Text('Undo'),
                ),
              ],
            )
          else if (!ahead)
            FilledButton.icon(
              onPressed: () => unawaited(eatMeal(data.store, meal)),
              icon: const Icon(Icons.check),
              label: const Text('I ate this'),
            ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Ingredients', style: theme.textTheme.titleMedium),
                if (shared)
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      const ButtonSegment(
                        value: false,
                        label: Text('Your part'),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(
                          recipe.servings == 1
                              ? 'One serving'
                              : 'All ${recipe.servings} servings',
                        ),
                      ),
                    ],
                    selected: {_whole},
                    onSelectionChanged: (v) => setState(() => _whole = v.first),
                  ),
                for (final i in recipe.ingredients)
                  SizedBox(
                    width: double.infinity,
                    child: ValueLine(
                      i.name,
                      describeAmount(
                        i.amount * cook / recipe.servings,
                        i.unit,
                        i.grams * cook / recipe.servings,
                        data.units,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Steps', style: theme.textTheme.titleMedium),
                for (final (i, step) in recipe.steps.indexed)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Text('${i + 1}.'),
                      Expanded(child: Text(step)),
                    ],
                  ),
              ],
            ),
          ),
          Text(
            recipe.allergens.isEmpty
                ? 'Has none of the nine major allergens. Always check the labels of what you buy.'
                : 'Contains ${recipe.allergens.map((a) => allergens[a]!.toLowerCase()).join(', ')}. '
                      'Always check the labels of what you buy.',
            style: theme.textTheme.bodySmall,
          ),
          if (recipe.source != null)
            Text('From ${recipe.source}', style: theme.textTheme.bodySmall),
          if (log == null) _SwapMeal(meal: meal, recipe: recipe),
        ],
      ),
    );
  }
}

/// Offers other recipes for the same meal. Hidden when there are none.
class _SwapMeal extends StatelessWidget {
  const _SwapMeal({required this.meal, required this.recipe});
  final PlanMeal meal;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final limits = data.foodLimits;
    // Without the answers on this device we cannot tell what is safe to offer.
    if (limits == null) return const SizedBox.shrink();
    final options = mealAlternatives(
      recipe,
      meal.servings,
      slot: MealSlot.fromWire(meal.slot)!,
      suitable: suitableRecipes(
        openRecipes,
        dietType: data.profile?.dietType,
        limits: limits,
      ),
    );
    if (options.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Swap for another meal'),
        onPressed: () async {
          final next = await showModalBottomSheet<({Recipe recipe, double servings})>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            constraints: BoxConstraints(
              maxWidth: 640,
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            builder: (context) => ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final o in options)
                  ListTile(
                    title: Text(o.recipe.name),
                    subtitle: Text(
                      [
                        '${formatThousands(o.recipe.calories * o.servings)} kcal',
                        '${(o.recipe.protein * o.servings).round()} g protein',
                        '${o.recipe.minutes} min',
                        if (o.recipe.id == meal.swappedFrom) 'planned first',
                      ].join(', '),
                    ),
                    onTap: () => Navigator.pop(context, o),
                  ),
              ],
            ),
          );
          if (next != null) {
            await swapMeal(data.store, meal, next.recipe, next.servings);
          }
        },
      ),
    );
  }
}

/// Everything to buy for the days still to come.
class GroceryPage extends StatefulWidget {
  const GroceryPage({super.key, required this.week});
  final DateTime week;
  @override
  State<GroceryPage> createState() => _GroceryPageState();
}

class _GroceryPageState extends State<GroceryPage> {
  /// Only for this visit to the page.
  final _have = <String>{};

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final today = formatDate(data.store.now());
    final first = formatDate(widget.week);
    final last = nextDay(first, 6);
    final list = groceriesFor([
      for (final m in data.planMeals)
        if (m.day.compareTo(first) >= 0 &&
            m.day.compareTo(last) <= 0 &&
            m.day.compareTo(today) >= 0 &&
            logOfMeal(m, data.foodLogs) == null)
          if (recipeOf(m) case final r?) (recipe: r, servings: m.servings),
    ]);
    String amount(GroceryItem i) =>
        describeAmount(i.amount, i.unit, i.grams, data.units);
    String key(GroceryItem i) => '${i.name}|${i.unit}';

    Future<void> copy() async {
      final text = [
        for (final MapEntry(key: aisle, value: items) in list.entries)
          if (items.any((i) => !_have.contains(key(i)))) ...[
            aisle.label,
            for (final i in items)
              if (!_have.contains(key(i))) '- ${i.name}, ${amount(i)}',
            '',
          ],
      ].join('\n').trim();
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) showNotice(context, 'The list is copied');
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Grocery list')),
      body: PageBody(
        children: [
          if (list.isEmpty)
            const Text('There is nothing left to buy for this week.')
          else ...[
            const Text(
              'For one person, for the meals still to come. Tick what you have at home.',
            ),
            for (final MapEntry(key: aisle, value: items) in list.entries)
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        aisle.label,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    for (final i in items)
                      CheckboxListTile(
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _have.contains(key(i)),
                        onChanged: (on) => setState(
                          () => on! ? _have.add(key(i)) : _have.remove(key(i)),
                        ),
                        title: Text(i.name),
                        subtitle: Text(amount(i)),
                      ),
                  ],
                ),
              ),
            FilledButton.tonalIcon(
              onPressed: copy,
              icon: const Icon(Icons.copy),
              label: const Text('Copy the list'),
            ),
          ],
        ],
      ),
    );
  }
}
