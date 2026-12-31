import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import 'account_data.dart';
import 'labels.dart';
import 'subscription.dart';
import 'widgets.dart';

/// Asked on its own screen before any health information is collected.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});
  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _health = false;
  bool _terms = false;

  Future<void> _agree(AccountData data) async {
    final now = formatInstant(data.store.now());
    for (final purpose in ['terms', 'health_data']) {
      await data.store.save(consentsTable, {
        'purpose': purpose,
        'wording_version': consentVersion,
        'agreed_at': now,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Before you start'),
        actions: [
          TextButton(
            onPressed: () => AccountScope.appOf(context).signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Text('Your health data', style: theme.textTheme.titleLarge),
          const Text(
            'We collect what you enter: your body measurements, age, sex, height, goals, training and food '
            'preferences, the workouts you do and what you eat and drink. We use it to show your progress, to build your exercise and diet plans, and to '
            'predict the results of a plan.',
          ),
          const Text(
            'If you tell us about injuries, a doctor’s limits, pregnancy or food allergies, we use it only to choose '
            'exercises and meals that suit you. '
            'Your answers stay on this device. They are sent when a plan is made, and our servers do not keep them. '
            'When you search for a food, we do not keep what you searched for.',
          ),
          const Text(
            '${kIsWeb ? 'It is encrypted on its way to our servers. This browser keeps a copy until you sign out, which is not encrypted.' : 'It is encrypted on this device and on its way to our servers.'} '
            'We never sell it or use it for ads. '
            'You can withdraw this consent in Profile.',
          ),
          CheckboxListTile(
            key: const Key('agree-health'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _health,
            onChanged: (v) => setState(() => _health = v!),
            title: const Text(
              'I agree to my health data being collected and used this way.',
            ),
          ),
          const Divider(),
          Text('Not medical advice', style: theme.textTheme.titleLarge),
          const Text(disclaimer),
          Text('Your free month', style: theme.textTheme.titleLarge),
          const Text(
            'Everything is free for 30 days. You do not need a card, and nothing is charged when it ends. After that, '
            r'new weekly plans, building your own plans and new predictions need a subscription, $9.99 a month or '
            r'$59.99 a year. Logging, your progress and your data stay free.',
          ),
          Wrap(
            children: [
              for (final (label, page) in const [
                ('Terms of use', 'terms'),
                ('Privacy policy', 'privacy'),
                ('Health data privacy policy', 'health-privacy'),
              ])
                TextButton(
                  onPressed: () => openPage(context, page),
                  child: Text(label),
                ),
            ],
          ),
          CheckboxListTile(
            key: const Key('agree-terms'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _terms,
            onChanged: (v) => setState(() => _terms = v!),
            title: const Text(
              'I agree to the terms of use, and I am 18 or older.',
            ),
          ),
          FilledButton(
            onPressed: _health && _terms ? () => _agree(data) : null,
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
