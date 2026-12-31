import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../reminders/reminders.dart';
import 'account_data.dart';
import 'widgets.dart';

String remindersSummary(ReminderSettings settings) => settings.times.isEmpty
    ? 'Off'
    : settings.times.keys.map((k) => k.label).join(', ');

/// Which reminders this device shows, and when.
class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final settings = data.reminders;
    Future<void> save(ReminderKind kind, int? at) =>
        data.store.saveReminders(settings.change(kind, at).saved);

    Future<void> turn(ReminderKind kind, bool on) async {
      final notifier = AccountScope.appOf(context).notifier;
      if (on && notifier != null) {
        var allowed = false;
        try {
          allowed = await notifier.allow();
        } on Exception {
          // Said below.
        }
        if (!allowed) {
          if (context.mounted) {
            showNotice(
              context,
              kIsWeb
                  ? 'Allow notifications for this page in your browser first.'
                  : 'Allow notifications for this app in your device settings first.',
            );
          }
          return;
        }
      }
      final (hour, minute) = kind.usual;
      await save(kind, on ? hour * 60 + minute : null);
    }

    Future<void> pick(ReminderKind kind, int now) async {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      );
      if (time != null) await save(kind, time.hour * 60 + time.minute);
    }

    return FormPage(
      title: 'Reminders',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const Text(
            'Set on each device. They never show anything about your health.',
          ),
          if (kIsWeb)
            const Text(
              'In a browser they only show while Fit Persona is open in a tab. The installed app also reminds you '
              'when it is closed.',
            ),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                for (final kind in ReminderKind.values)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: Text(kind.label),
                        subtitle: Text(kind.when),
                        value: settings.times.containsKey(kind),
                        onChanged: (on) => unawaited(turn(kind, on)),
                      ),
                      if (settings.times[kind] case final at?)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 8),
                          child: TextButton.icon(
                            icon: const Icon(Icons.schedule),
                            label: Text(
                              TimeOfDay(
                                hour: at ~/ 60,
                                minute: at % 60,
                              ).format(context),
                            ),
                            onPressed: () => unawaited(pick(kind, at)),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
