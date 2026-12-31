import 'package:material_ui/material_ui.dart';

import 'account_data.dart';
import 'goal_form.dart';
import 'measure_form.dart';
import 'profile_forms.dart';
import 'widgets.dart';

/// Basics, training, goal and first measurements. Each step is saved as it is
/// finished, and everything after the basics can be skipped.
class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key, required this.onDone});
  final VoidCallback onDone;
  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  int _step = 0;

  static const _titles = [
    'About you',
    'Your training',
    'Your goal',
    'First measurements',
  ];
  static const _intros = [
    'Your age, sex, height and weight set your targets.',
    'This shapes your weekly plan. You can change it any time.',
    'Pick one. You can switch whenever you like.',
    'Measure what you can now and skip the rest. These show changes the scale misses.',
  ];

  void _next() => _step == 3 ? widget.onDone() : setState(() => _step++);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_titles[_step]),
      leading: _step == 0
          ? null
          : BackButton(onPressed: () => setState(() => _step--)),
      actions: [
        if (_step == 0)
          TextButton(
            onPressed: () => AccountScope.appOf(context).signOut(),
            child: const Text('Sign out'),
          )
        else
          TextButton(onPressed: _next, child: const Text('Skip')),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4),
        child: LinearProgressIndicator(
          value: (_step + 1) / 4,
          semanticsLabel: 'Step ${_step + 1} of 4',
        ),
      ),
    ),
    body: PageBody(
      key: ValueKey(_step),
      children: [
        Text(_intros[_step], style: Theme.of(context).textTheme.bodyLarge),
        switch (_step) {
          0 => BasicsForm(
            onSaved: _next,
            saveLabel: 'Continue',
            askCountry: true,
            askWeight: AccountScope.of(context).measurements.isEmpty,
          ),
          1 => TrainingForm(onSaved: _next, saveLabel: 'Continue'),
          2 => GoalForm(onSaved: _next, saveLabel: 'Continue'),
          _ => MeasureForm(
            onSaved: (_) => _next(),
            saveLabel: 'Finish',
            hideWeight: true,
          ),
        },
      ],
    ),
  );
}
