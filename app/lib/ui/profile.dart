import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_service.dart';
import '../data/database.dart';
import '../logic/insights.dart';
import '../logic/place.dart';
import '../sync/sync_engine.dart';
import 'account_data.dart';
import 'country_form.dart';
import 'exercise_picture.dart';
import 'health_form.dart';
import 'home.dart';
import 'labels.dart';
import 'profile_forms.dart';
import 'reminders_form.dart';
import 'sign_in.dart';
import 'subscription.dart';
import 'today.dart';
import 'widgets.dart';
import 'your_data.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final profile = data.profile!;
    final refused = data.outbox.where((e) => e.error != null).length;
    ListTile item(
      IconData icon,
      String title,
      String? subtitle,
      VoidCallback onTap,
    ) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: onTap,
    );

    return PageBody(
      children: [
        Text('Profile', style: theme.textTheme.headlineMedium),
        const SyncPanel(),
        if (refused > 0)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  'Saved on this device only',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '$refused ${refused == 1 ? 'change was' : 'changes were'} not accepted by your account. '
                  'Open the item, correct it and save it again.',
                ),
                for (final e
                    in data.outbox.where((e) => e.error != null).take(5))
                  Text(
                    '${_recordName(data, e.recordTable, e.recordId)}: ${e.error}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              item(
                Icons.badge_outlined,
                'About you',
                '${profile.name}, ${formatHeight(profile.heightCm, data.units)}',
                () => openForm(
                  context,
                  'About you',
                  (close) => BasicsForm(onSaved: close),
                ),
              ),
              item(
                Icons.public,
                'Country',
                countryOf(profile.country)?.name ?? 'Not chosen yet',
                () => openCountry(context),
              ),
              item(
                Icons.fitness_center,
                'Training',
                _trainingSummary(profile),
                () => openForm(
                  context,
                  'Your training',
                  (close) => TrainingForm(onSaved: close),
                ),
              ),
              item(
                Icons.healing_outlined,
                'Health check',
                _healthSummary(data.limits),
                () => openHealthCheck(context),
              ),
              item(
                Icons.restaurant,
                'Food',
                _foodSummary(data),
                () => openForm(
                  context,
                  'Food',
                  (close) => FoodForm(onSaved: close),
                ),
              ),
              item(
                Icons.flag_outlined,
                'Goal',
                _goalSummary(data),
                () => openGoal(context),
              ),
            ],
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: Text(data.account.email),
              ),
              item(
                Icons.workspace_premium_outlined,
                'Subscription',
                subscriptionSummary(data),
                () => openSubscription(context),
              ),
              item(
                Icons.notifications_outlined,
                'Reminders',
                remindersSummary(data.reminders),
                () => _open(context, const RemindersPage()),
              ),
              item(
                Icons.privacy_tip_outlined,
                'Health data consent',
                'Agreed ${showDate(data.store.dayOf(data.healthConsent!.agreedAt))}',
                () => _consent(context, data),
              ),
              item(
                Icons.image_outlined,
                'Picture credits',
                null,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PictureCredits(),
                  ),
                ),
              ),
              item(
                Icons.help_outline,
                'Help',
                null,
                () => openPage(context, 'support'),
              ),
              item(
                Icons.policy_outlined,
                'Privacy policy',
                null,
                () => openPage(context, 'privacy'),
              ),
              item(
                Icons.health_and_safety_outlined,
                'Health data privacy policy',
                null,
                () => openPage(context, 'health-privacy'),
              ),
              item(
                Icons.article_outlined,
                'Terms of use',
                null,
                () => openPage(context, 'terms'),
              ),
            ],
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              item(
                Icons.download_outlined,
                'Export my data',
                'PDF and spreadsheet files',
                () => _open(context, const ExportPage()),
              ),
              item(
                Icons.logout,
                'Sign out',
                null,
                () => _signOut(context, data),
              ),
              item(
                Icons.phonelink_erase,
                'Sign out everywhere',
                'Use this if you lost a device',
                () => _signOut(context, data, everywhere: true),
              ),
              item(
                Icons.delete_forever_outlined,
                'Delete my account',
                'And everything in it',
                () => _open(context, const DeleteAccountPage()),
              ),
            ],
          ),
        ),
        Text(disclaimer, style: theme.textTheme.bodySmall),
      ],
    );
  }

  static void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  static String _healthSummary(HealthLimits? limits) {
    if (limits == null) return 'Not answered on this device';
    final parts = [
      for (final a in limits.areas) areaLabels[a] ?? a,
      if (limits.takeItEasy) 'gentle exercise only',
      if (limits.pregnant) 'pregnancy',
    ];
    return parts.isEmpty ? 'Nothing to work around' : parts.join(', ');
  }

  static String _trainingSummary(Profile profile) {
    final styles = profile.styles;
    if (styles == null) return 'Not set yet';
    return [
      for (final s in styles) styleLabels[s] ?? s,
      if (styles.contains('gym')) ?gymProgramLabels[profile.gymProgram],
    ].join(', ');
  }

  static String _foodSummary(AccountData data) {
    final limits = data.foodLimits;
    return [
      dietLabels[data.profile!.dietType] ?? 'Not set yet',
      if (limits == null)
        'allergies not answered on this device'
      else ...[
        for (final a in limits.allergies) 'no ${allergens[a]!.toLowerCase()}',
        for (final a in limits.avoid) 'no $a',
      ],
    ].join(', ');
  }

  static String _goalSummary(AccountData data) {
    final goal = goalLabels[data.goal?.type] ?? 'No goal yet';
    final count = data.targets.length;
    return count == 0
        ? goal
        : '$goal, $count ${count == 1 ? 'target' : 'targets'}';
  }

  static String _recordName(AccountData data, String table, String id) {
    if (table == targetsTable.name) return 'Target';
    if (table == planItemsTable.name) return 'Swapped exercise';
    if (table == workoutLogsTable.name || table == workoutSetsTable.name) {
      return 'Workout';
    }
    if (table == foodLogsTable.name) return 'Food you logged';
    if (table == favoritesTable.name) return 'Favorite food';
    if (table == customFoodsTable.name) return 'Food you added';
    if (table == waterLogsTable.name) return 'Water';
    if (table == planMealsTable.name) return 'Swapped meal';
    if (table != measurementsTable.name) {
      return table == 'goals' ? 'Goal' : 'Profile';
    }
    final m = data.measurements.where((m) => m.id == id).firstOrNull;
    final series = m == null ? null : seriesOf(m);
    return series == null
        ? 'Measurement'
        : '${seriesName(series)}, ${showDate(m!.measuredOn)}';
  }

  static Future<bool> _confirm(
    BuildContext context,
    String title,
    String text,
    String action,
  ) async =>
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
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _consent(BuildContext context, AccountData data) async {
    final yes = await _confirm(
      context,
      'Withdraw consent?',
      'The app stops asking for new health data and closes your screens until you agree again. '
          'What you already recorded stays in your account.',
      'Withdraw',
    );
    if (!yes) return;
    final now = formatInstant(data.store.now());
    for (final c in data.consents.where(
      (c) => c.purpose == 'health_data' && c.withdrawnAt == null,
    )) {
      await data.store.save(consentsTable, {
        ...await data.store.fieldsOf(consentsTable, c.id),
        'withdrawn_at': now,
      }, id: c.id);
    }
  }

  Future<void> _signOut(
    BuildContext context,
    AccountData data, {
    bool everywhere = false,
  }) async {
    final app = AccountScope.appOf(context);
    final waiting = data.outbox.length;
    final yes = await _confirm(
      context,
      everywhere ? 'Sign out everywhere?' : 'Sign out?',
      waiting > 0
          ? '$waiting ${waiting == 1 ? 'change has' : 'changes have'} not reached your account yet and will be lost. '
                'To keep them, cancel and connect to the internet first.'
          : 'Your data is safe in your account. It will be removed from this device.'
                '${everywhere ? ' Other devices stop syncing within an hour.' : ''}',
      waiting > 0 ? 'Sign out and lose them' : 'Sign out',
    );
    if (!yes) return;
    try {
      await app.signOut(everywhere: everywhere);
    } on AuthProblem catch (e) {
      if (context.mounted) showNotice(context, e.message);
    }
  }
}

class SyncPanel extends StatelessWidget {
  const SyncPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final waiting = data.outbox.where((e) => e.error == null).length;
    final changes =
        '$waiting ${waiting == 1 ? 'change' : 'changes'} waiting to sync';
    final (icon, title, text) = switch (data.sync.phase.value) {
      SyncPhase.signedOut => (
        Icons.lock_outline,
        'Sign in again to sync',
        'You can keep logging. $changes.',
      ),
      SyncPhase.updateRequired => (
        Icons.system_update,
        kIsWeb ? 'Load this page again to sync' : 'Update the app to sync',
        'You can keep logging. $changes.',
      ),
      SyncPhase.offline => (
        Icons.cloud_off,
        'Offline',
        waiting == 0
            ? 'Everything you log is saved on this device.'
            : '$changes.',
      ),
      _ when waiting > 0 => (
        Icons.cloud_upload_outlined,
        changes,
        'This happens by itself.',
      ),
      _ => (
        Icons.cloud_done_outlined,
        'Up to date',
        'Your devices share the same data.',
      ),
    };
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(text),
        trailing: switch (data.sync.phase.value) {
          SyncPhase.signedOut => FilledButton.tonal(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => SignInScreen(
                  app: AccountScope.appOf(context),
                  fixedEmail: data.account.email,
                ),
              ),
            ),
            child: const Text('Sign in'),
          ),
          SyncPhase.updateRequired => null,
          _ => IconButton(
            tooltip: 'Sync now',
            icon: const Icon(Icons.sync),
            onPressed: data.sync.syncNow,
          ),
        },
      ),
    );
  }
}
