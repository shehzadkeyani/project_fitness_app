import 'dart:async';
import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../logic/food.dart';
import '../sync/sync_api.dart';
import 'account_data.dart';
import 'food_widgets.dart';
import 'scan.dart';
import 'widgets.dart';

void openAddFood(BuildContext context, {required String day, MealSlot? slot}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddFoodPage(day: day, slot: slot),
      ),
    );

/// Finds a food and logs it. What was eaten lately and favorites take one tap.
class AddFoodPage extends StatefulWidget {
  const AddFoodPage({
    super.key,
    required this.day,
    this.slot,
    this.title = 'Add food',
    this.table,
    this.add,
  });
  final String day;
  final MealSlot? slot;
  final String title;

  /// Where foods go when it is not the log, and how. [add] returns the id of
  /// the new record in [table].
  final SyncTable? table;
  final Future<String> Function(FoodItem item, MealSlot slot)? add;
  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  final _text = TextEditingController();
  late MealSlot _slot =
      widget.slot ?? slotAt(AccountScope.of(context).store.now());
  Timer? _wait;
  int _turn = 0;
  String _query = '';
  List<Food>? _found;
  FoodListState _list = FoodListState.all;
  CommonFoodGroup? _group;
  String? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    final query = text.trim();
    setState(() {
      _query = query;
      _problem = null;
      if (query.length < 2) _found = null;
    });
    _turn++;
    if (query.length < 2) return;
    _wait = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    final turn = _turn;
    final api = AccountScope.of(context).account.api;
    try {
      final found = await api.searchFoods(query);
      if (!mounted || turn != _turn) return;
      setState(() {
        _found = found.foods;
        _list = found.list;
      });
    } catch (_) {
      if (!mounted || turn != _turn) return;
      setState(() {
        _found = const [];
        _problem = 'Searching all foods needs a connection. Common foods, recent foods, favorites and foods you added work without one.';
      });
    }
  }

  Future<String> _save(AccountData data, FoodItem item) =>
      widget.add?.call(item, _slot) ??
      logFood(data.store, item, day: widget.day, slot: _slot);

  Future<void> _log(FoodItem item) async {
    final data = AccountScope.of(context);
    final id = await _save(data, item);
    if (!mounted) return;
    _confirm('${item['name']} added', [id]);
  }

  void _confirm(String text, List<String> ids) {
    final store = AccountScope.of(context).store;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              for (final id in ids) {
                await store.delete(widget.table ?? foodLogsTable, id);
              }
            },
          ),
        ),
      );
  }

  Future<void> _logSet(List<Favorite> set) async {
    final data = AccountScope.of(context);
    final ids = [for (final f in set) await _save(data, itemOfFavorite(f))];
    if (mounted) _confirm('${set.first.setName} added', ids);
  }

  Future<void> _choose(Food food) async {
    final item = await Navigator.of(
      context,
    ).push(MaterialPageRoute<FoodItem>(builder: (_) => AmountPage(food: food)));
    if (item != null && mounted) await _log(item);
  }

  Future<void> _chooseCommon(CommonFood food, CommonFoodWay way) async {
    final item = await Navigator.of(context).push(
      MaterialPageRoute<FoodItem>(
        builder: (_) => AmountPage(food: food.as(way), common: food),
      ),
    );
    if (item != null && mounted) await _log(item);
  }

  Widget _commonTile(CommonFood common, CommonFoodWay way) {
    final food = common.as(way), portion = food.portions.first;
    return ListTile(
      title: Text(common.name),
      subtitle: Text(
        [
          if (way.label.isNotEmpty) way.label,
          portion.label,
          '${formatThousands(food.amounts[Nutrient.calories.key]! * portion.share)} kcal',
        ].join(', '),
      ),
      trailing: IconButton(
        tooltip: 'Add ${food.name}, ${portion.label}',
        icon: const Icon(Icons.add),
        onPressed: () => _log(itemOf(food, portion, 1)),
      ),
      onTap: () => _chooseCommon(common, way),
    );
  }

  Future<void> _addOwn({String? barcode}) async {
    final food = await Navigator.of(context).push(
      MaterialPageRoute<Food>(builder: (_) => OwnFoodPage(barcode: barcode)),
    );
    if (food != null && mounted) await _choose(food);
  }

  Future<void> _barcode() async {
    final typed = Platform.isAndroid || Platform.isIOS
        ? await Navigator.of(context)
              .push(MaterialPageRoute<String>(builder: (_) => const ScanPage()))
        : await askBarcode(context);
    if (typed == null || !mounted) return;
    final code = typedBarcode(typed);
    if (code == null) {
      showNotice(context, 'That is not a complete barcode. Please try again.');
      return;
    }
    final data = AccountScope.of(context);
    final own = data.customFoods.where((f) => f.barcode == code).firstOrNull;
    if (own != null) return _choose(foodOfCustom(own));
    setState(() => _busy = true);
    try {
      final food = await data.account.api.foodByBarcode(code);
      if (mounted) await _choose(food);
    } on SyncFailure catch (e) {
      if (!mounted) return;
      if (e is! FoodNotFound && e is! FoodsNotLoaded) {
        showNotice(context, 'Looking up a barcode needs a connection.');
        return;
      }
      final add = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            e is FoodNotFound
                ? 'We do not know this product'
                : 'Packaged foods are not loaded yet',
          ),
          content: Text(
            '${e is FoodNotFound ? '' : 'Barcodes work once they are. '}'
            'You can add it from its label once. Next time the barcode finds it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add it'),
            ),
          ],
        ),
      );
      if (add == true && mounted) await _addOwn(barcode: code);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: PageBody(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in MealSlot.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: s == _slot,
                  onSelected: (_) => setState(() => _slot = s),
                ),
            ],
          ),
          TextField(
            key: const Key('food-search'),
            controller: _text,
            autofocus: true,
            maxLength: 100,
            textInputAction: TextInputAction.search,
            onChanged: _typed,
            decoration: InputDecoration(
              labelText: 'Search foods',
              counterText: '',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Barcode',
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: _busy ? null : _barcode,
              ),
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_query.length < 2) ..._quick(data) else ..._results(data),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addOwn,
              icon: const Icon(Icons.edit_note),
              label: const Text('Add a food by hand'),
            ),
          ),
          Text(
            'Food data: US Department of Agriculture, FoodData Central.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  List<Widget> _quick(AccountData data) {
    final recent = recentFoods(data.foodLogs);
    final sets = favoriteSets(data.favorites);
    // Someone new sees right away what this is. Later, their own foods are
    // what they want, so the list waits for a tap.
    final group =
        _group ??
        (recent.isEmpty && sets.isEmpty ? CommonFoodGroup.values.first : null);
    return [
      _FoodList(
        title: 'Common foods',
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in CommonFoodGroup.values)
                  ChoiceChip(
                    label: Text(g.label),
                    selected: g == group,
                    onSelected: (on) => setState(() => _group = on ? g : null),
                  ),
              ],
            ),
          ),
          for (final f in commonFoods)
            if (f.group == group) _commonTile(f, f.ways.first),
        ],
      ),
      if (sets.isNotEmpty)
        _FoodList(
          title: 'Favorites',
          children: [
            for (final set in sets)
              ListTile(
                title: Text(set.first.setName),
                subtitle: Text(
                  set.length == 1
                      ? '${describeItem(itemOfFavorite(set.first))}, ${formatThousands(_kcal(set))} kcal'
                      : '${set.map((f) => f.name).join(', ')}. ${formatThousands(_kcal(set))} kcal',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.add, semanticLabel: 'Add'),
                onTap: () => _logSet(set),
                onLongPress: () => _removeSet(data, set),
              ),
          ],
        ),
      if (data.customFoods.isNotEmpty)
        _FoodList(
          title: 'Foods you added',
          children: [
            for (final c in data.customFoods.take(10))
              _FoodTile(food: foodOfCustom(c), onTap: _choose),
          ],
        ),
      if (recent.isNotEmpty)
        _FoodList(
          title: 'Recent',
          children: [
            for (final l in recent)
              ListTile(
                title: Text(l.name),
                subtitle: Text(
                  [
                    ?l.brand,
                    describeItem(itemOfLog(l)),
                    '${formatThousands(caloriesOf(itemOfLog(l)))} kcal',
                  ].join(', '),
                ),
                trailing: const Icon(Icons.add, semanticLabel: 'Add'),
                onTap: () => _log(itemOfLog(l)),
              ),
          ],
        ),
      if (sets.isEmpty && recent.isEmpty)
        const Text(
          'Pick a common food, search for any other, or use a barcode. What you eat often shows up here, ready to add with one tap.',
        ),
    ];
  }

  static double _kcal(List<Favorite> set) =>
      set.fold(0, (sum, f) => sum + caloriesOf(itemOfFavorite(f)));

  Future<void> _removeSet(AccountData data, List<Favorite> set) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${set.first.setName}?'),
        content: const Text('What you logged before stays.'),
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
    );
    if (yes != true) return;
    for (final f in set) {
      await data.store.delete(favoritesTable, f.id);
    }
  }

  List<Widget> _results(AccountData data) {
    final words = _query.toLowerCase().split(RegExp(r'\s+'));
    bool matches(String text) => words.every(text.toLowerCase().contains);
    final own = [
      for (final c in data.customFoods)
        if (matches('${c.name} ${c.brand ?? ''}')) foodOfCustom(c),
      for (final r in openRecipes)
        if (matches(r.name) && r.calories > 0) r.asFood,
    ];
    final common = searchCommonFoods(_query);
    final shown = {for (final m in common.take(6)) 'usda:${m.way.usda}'};
    final found = _found?.where((f) => !shown.contains(f.ref)).toList();
    return [
      if (common.isNotEmpty)
        _FoodList(
          title: 'Common foods',
          children: [
            for (final m in common.take(6)) _commonTile(m.food, m.way),
          ],
        ),
      if (own.isNotEmpty)
        _FoodList(
          title: 'Your foods and our recipes',
          children: [
            for (final f in own.take(8)) _FoodTile(food: f, onTap: _choose),
          ],
        ),
      if (found == null)
        const LinearProgressIndicator()
      else if (_problem != null)
        Text(_problem!)
      else if (_list == FoodListState.empty)
        const Panel(
          child: Text(
            'The full food list is not loaded yet, so only common foods, recipes and foods you added can be found for now.',
          ),
        )
      else if (found.isEmpty)
        Text(
          '${common.isEmpty && own.isEmpty ? 'Nothing' : 'Nothing else'} found. Try one plain word, such as "yogurt", or add it by hand.',
        )
      else
        _FoodList(
          title: 'All foods',
          children: [for (final f in found) _FoodTile(food: f, onTap: _choose)],
        ),
      if (_list == FoodListState.plainOnly && _problem == null)
        Text(
          'Packaged foods are not loaded yet, so brands and barcodes cannot be found for now.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
    ];
  }
}

class _FoodList extends StatelessWidget {
  const _FoodList({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ...children,
      ],
    ),
  );
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({required this.food, required this.onTap});
  final Food food;
  final ValueChanged<Food> onTap;

  @override
  Widget build(BuildContext context) {
    final portion = food.portions.first;
    final calories = (food.amounts[Nutrient.calories.key] ?? 0) * portion.share;
    return ListTile(
      title: Text(tidyFoodName(food)),
      subtitle: Text(
        [
          ?food.brand,
          if (portion.share == 0.01)
            '${formatThousands(calories * 100)} kcal in 100 ${portion.label}'
          else
            '${formatThousands(calories)} kcal in ${RegExp(r'^\d').hasMatch(portion.label) ? '' : '1 '}${portion.label}',
        ].join(', '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => onTap(food),
    );
  }
}

/// Packaged foods come in capitals, which are hard to read.
String tidyFoodName(Food food) {
  final name = food.name;
  if (name != name.toUpperCase()) return name;
  return name
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// How much of a food. Returns the food with its amount.
class AmountPage extends StatefulWidget {
  const AmountPage({super.key, required this.food, this.common});
  final Food food;

  /// Set for a common food, to offer the other ways to cook it.
  final CommonFood? common;
  @override
  State<AmountPage> createState() => _AmountPageState();
}

class _AmountPageState extends State<AmountPage> {
  late Food _food = widget.food;
  int _portion = 0;
  late final _count = TextEditingController(text: _usual);

  Portion get _chosen => _food.portions[_portion];

  /// Keeps the amount when the other way has the same measure.
  void _cook(Food food) => setState(() {
    final same = food.portions.indexWhere((p) => p.label == _chosen.label);
    _food = food;
    _portion = same < 0 ? 0 : same;
    if (same < 0) _count.text = _usual;
  });

  /// 100 for grams and milliliters, otherwise one.
  String get _usual =>
      _chosen.label == 'g' || _chosen.label == 'ml' ? '100' : '1';

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final food = _food;
    final ways = widget.common?.ways ?? const [];
    final theme = Theme.of(context);
    final count = double.tryParse(_count.text);
    final valid = count != null && count >= 0.01 && count <= 10000;
    final amounts = scaled(food.amounts, _chosen.share * (valid ? count : 0));
    String show(Nutrient n) => amounts[n.key] == null
        ? 'not known'
        : '${formatNutrient(n, amounts[n.key]!)} ${n.unit}';

    void save() {
      if (!valid) return;
      Navigator.pop(context, {
        ...itemOf(food, _chosen, count),
        'name': tidyFoodName(food),
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('How much?')),
      body: PageBody(
        children: [
          Text(tidyFoodName(food), style: theme.textTheme.headlineSmall),
          if (food.brand != null) Text(food.brand!),
          if (ways.length > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final way in ways)
                  ChoiceChip(
                    label: Text(way.label),
                    selected: food.ref == 'usda:${way.usda}',
                    onSelected: (_) => _cook(widget.common!.as(way)),
                  ),
              ],
            ),
            const Text(
              'Cooking changes the calories and the weight. Weigh the food the way you pick here.',
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              SizedBox(
                width: 110,
                child: NumberField(
                  key: const Key('food-amount'),
                  controller: _count,
                  label: 'Amount',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(
                child: DropdownButtonFormField<int>(
                  // A new field for each food, because it keeps its choice.
                  key: ValueKey('food-portion ${food.ref}'),
                  initialValue: _portion,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Measure'),
                  items: [
                    for (final (i, p) in food.portions.indexed)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          p.grams == null ||
                                  p.grams == 1 ||
                                  p.label.contains('(')
                              ? p.label
                              : '${p.label} (${formatNumber(p.grams!)} g)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _portion = v!;
                    _count.text = _usual;
                  }),
                ),
              ),
            ],
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  '${formatThousands(amounts[Nutrient.calories.key] ?? 0)} kcal',
                  style: theme.textTheme.headlineSmall,
                ),
                for (final n in const [
                  Nutrient.protein,
                  Nutrient.carbs,
                  Nutrient.fiber,
                  Nutrient.sugar,
                  Nutrient.fat,
                  Nutrient.saturatedFat,
                  Nutrient.sodium,
                ])
                  ValueLine(n.label, show(n)),
              ],
            ),
          ),
          FilledButton(
            onPressed: valid ? save : null,
            child: const Text('Add'),
          ),
          if (food.ingredients != null)
            Text(
              'Ingredients: ${food.ingredients}',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

/// Asks for the digits under a barcode.
Future<String?> askBarcode(BuildContext context) => showDialog<String>(
  context: context,
  builder: (_) => const _BarcodeDialog(),
);

class _BarcodeDialog extends StatefulWidget {
  const _BarcodeDialog();
  @override
  State<_BarcodeDialog> createState() => _BarcodeDialogState();
}

class _BarcodeDialogState extends State<_BarcodeDialog> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _find() {
    if (typedBarcode(_code.text) == null) {
      setState(() => _error = 'Check the digits. All of them are needed.');
    } else {
      Navigator.pop(context, _code.text);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Type the barcode'),
    content: TextField(
      key: const Key('barcode'),
      controller: _code,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
        LengthLimitingTextInputFormatter(20),
      ],
      decoration: InputDecoration(
        labelText: 'Digits under the bars',
        errorText: _error,
      ),
      onSubmitted: (_) => _find(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _find, child: const Text('Find')),
    ],
  );
}

/// Adds a food from its label. Returns it when it is saved.
class OwnFoodPage extends StatefulWidget {
  const OwnFoodPage({super.key, this.barcode});
  final String? barcode;
  @override
  State<OwnFoodPage> createState() => _OwnFoodPageState();
}

class _OwnFoodPageState extends State<OwnFoodPage> {
  /// In the order of a US nutrition label.
  static const _label = [
    Nutrient.calories,
    Nutrient.fat,
    Nutrient.saturatedFat,
    Nutrient.sodium,
    Nutrient.carbs,
    Nutrient.fiber,
    Nutrient.sugar,
    Nutrient.addedSugar,
    Nutrient.protein,
    Nutrient.vitaminD,
    Nutrient.calcium,
    Nutrient.iron,
    Nutrient.potassium,
  ];

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _serving = TextEditingController(text: '1 serving');
  final _grams = TextEditingController();
  final _amounts = {for (final n in _label) n: TextEditingController()};

  @override
  void dispose() {
    for (final c in [_name, _brand, _serving, _grams, ..._amounts.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final data = AccountScope.of(context);
    final navigator = Navigator.of(context);
    final grams = double.tryParse(_grams.text);
    final fields = <String, Object?>{
      'name': _name.text,
      'brand': _brand.text.trim().isEmpty ? null : _brand.text,
      'barcode': widget.barcode,
      'serving': _serving.text,
      'serving_grams': grams,
      'nutrients': {
        for (final MapEntry(key: n, value: c) in _amounts.entries)
          n.key: ?double.tryParse(c.text),
      },
    };
    final id = await data.store.save(customFoodsTable, fields);
    navigator.pop(
      Food(
        ref: 'custom:$id',
        name: _name.text.trim(),
        brand: fields['brand'] as String?,
        amounts: fields['nutrients']! as Amounts,
        portions: [
          Portion(_serving.text.trim(), 1, grams: grams),
          if (grams != null) Portion('g', 1 / grams, grams: 1),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    TextFormField text(
      TextEditingController controller,
      String label,
      int max, {
      bool needed = false,
    }) => TextFormField(
      key: Key('own-$label'),
      controller: controller,
      maxLength: max,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: (v) =>
          needed && (v == null || v.trim().isEmpty) ? 'This is needed' : null,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Add a food')),
      body: PageBody(
        children: [
          const Text(
            'Copy the numbers for one serving from the label. Leave empty what it does not say.',
          ),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                text(_name, 'Name', 200, needed: true),
                text(_brand, 'Brand', 120),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      flex: 2,
                      child: text(_serving, 'Serving size', 60, needed: true),
                    ),
                    Expanded(
                      child: NumberField(
                        controller: _grams,
                        label: 'Weight',
                        unit: 'g',
                        min: 0.1,
                        max: 10000,
                      ),
                    ),
                  ],
                ),
                for (final MapEntry(key: n, value: controller)
                    in _amounts.entries)
                  NumberField(
                    key: Key('own-${n.key}'),
                    controller: controller,
                    label: n.label,
                    unit: n.unit,
                    min: 0,
                    max: 100000,
                    required: n == Nutrient.calories,
                  ),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
