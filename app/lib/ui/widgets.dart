import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A scrolling page whose content stays readable on a wide window.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.maxWidth = 640});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: padding, child: child),
  );
}

/// One choice out of a few, as chips under a heading.
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.error,
  });
  final String title;
  final Map<String, String> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) => FieldGroup(
    title: title,
    error: error,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(:key, value: label) in options.entries)
          ChoiceChip(
            label: Text(label),
            selected: key == value,
            onSelected: (_) => onChanged(key),
          ),
      ],
    ),
  );
}

class MultiChoiceField extends StatelessWidget {
  const MultiChoiceField({
    super.key,
    required this.title,
    required this.options,
    required this.values,
    required this.onChanged,
  });
  final String title;
  final Map<String, String> options;
  final Set<String> values;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => FieldGroup(
    title: title,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(:key, value: label) in options.entries)
          FilterChip(
            label: Text(label),
            selected: values.contains(key),
            onSelected: (on) =>
                onChanged(on ? {...values, key} : ({...values}..remove(key))),
          ),
      ],
    ),
  );
}

class FieldGroup extends StatelessWidget {
  const FieldGroup({
    super.key,
    required this.title,
    required this.child,
    this.error,
  });
  final String title;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        child,
        if (error != null)
          Text(error!, style: TextStyle(color: theme.colorScheme.error)),
      ],
    );
  }
}

/// A number typed in the person's own units.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.unit,
    this.help,
    this.min,
    this.max,
    this.required = false,
    this.autofocus = false,
    this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final String? unit;
  final String? help;
  final double? min;
  final double? max;
  final bool required;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// A field for one kind of measurement, with its range in shown units.
  factory NumberField.forKind(
    MeasurementKind kind,
    UnitSystem units, {
    Key? key,
    required TextEditingController controller,
    String? label,
    bool required = false,
    bool showHelp = true,
    bool autofocus = false,
    ValueChanged<String>? onChanged,
  }) => NumberField(
    key: key,
    controller: controller,
    label: label ?? kind.label,
    unit: unitLabel(kind.quantity, units),
    help: showHelp ? kind.howTo : null,
    // Rounded inward, so whatever passes here also passes when saved.
    min: (toDisplay(kind.min, kind.quantity, units) * 10).ceil() / 10,
    max: (toDisplay(kind.max, kind.quantity, units) * 10).floor() / 10,
    required: required,
    autofocus: autofocus,
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    onChanged: onChanged,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      LengthLimitingTextInputFormatter(7),
    ],
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      helperText: help,
      helperMaxLines: 2,
    ),
    validator: (text) {
      if (text == null || text.isEmpty) {
        return required ? 'Enter a number' : null;
      }
      final value = double.tryParse(text);
      if (value == null) return 'Enter a number';
      if ((min != null && value < min!) || (max != null && value > max!)) {
        return 'Enter ${formatNumber(min!)} to ${formatNumber(max!)}';
      }
      return null;
    },
  );
}

void showNotice(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class FormPage extends StatelessWidget {
  const FormPage({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: PageBody(children: [child]),
  );
}
