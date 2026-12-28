import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../logic/export.dart';
import '../sync/sync_api.dart';
import 'account_data.dart';
import 'subscription.dart';
import 'widgets.dart';

/// Puts the export where the person wants it. False when they changed their
/// mind. [from] is where a tablet points its share window.
typedef FileSaver = Future<bool> Function(
  String name,
  Uint8List bytes,
  Rect? from,
);

Future<bool> saveOrShare(String name, Uint8List bytes, Rect? from) async {
  final phone = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.android => true,
    _ => false,
  };
  if (!phone) {
    final place = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'ZIP', extensions: ['zip']),
      ],
    );
    if (place == null) return false;
    await File(place.path).writeAsBytes(bytes);
    return true;
  }
  final folder = await (await getTemporaryDirectory()).createTemp('export');
  try {
    final file = File(p.join(folder.path, name));
    await file.writeAsBytes(bytes);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip')],
        sharePositionOrigin: from,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  } finally {
    // Android's other app may still be reading it, and iPhones have copied it
    // by now. The app clears what is left when it starts.
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await folder.delete(recursive: true);
    }
  }
}

/// Removes exports that were shared from a phone earlier.
Future<void> clearOldExports() async {
  try {
    await for (final f in (await getTemporaryDirectory()).list()) {
      if (f is Directory && p.basename(f.path).startsWith('export')) {
        await f.delete(recursive: true);
      }
    }
  } catch (_) {
    // Nothing depends on it, and the system clears this folder too.
  }
}

class ExportPage extends StatefulWidget {
  const ExportPage({super.key, this.save = saveOrShare});
  final FileSaver save;
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  bool _busy = false;

  Future<void> _export(BuildContext button) async {
    final data = AccountScope.of(context);
    final box = button.findRenderObject() as RenderBox?;
    final from = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busy = true);
    String? notice;
    try {
      final bytes = await exportEverything(
        data.store,
        email: data.account.email,
      );
      final name = 'personal-care-${formatDate(data.store.now())}.zip';
      if (await widget.save(name, bytes, from)) notice = 'Your data was saved.';
    } on Exception {
      notice = 'The file could not be saved. Try another place.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (notice != null) showNotice(context, notice);
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    return FormPage(
      title: 'Export my data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const Text(
            'You get one ZIP file with a summary to read or print (PDF) and every record as spreadsheet files '
            '(CSV). It works without a connection.',
          ),
          if (!data.hasSynced)
            const Text(
              'This device has not received everything from your account yet. Connect to the internet first.',
            ),
          const Text(
            'The file is not encrypted and holds your health data. Keep it somewhere safe.',
          ),
          Builder(
            builder: (button) => FilledButton(
              onPressed: _busy ? null : () => _export(button),
              child: Text(_busy ? 'Getting it ready…' : 'Export'),
            ),
          ),
        ],
      ),
    );
  }
}

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});
  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _word = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    String problem;
    try {
      // The screen closes with the account.
      return await AccountScope.appOf(context).deleteAccount();
    } on SignedOut {
      problem = 'Sign in again first, in Profile.';
    } on SyncFailure {
      problem = 'We could not reach the server, so nothing was deleted. Connect to the internet and try again.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AccountScope.of(context);
    final theme = Theme.of(context);
    final store = switch (data.entitlement?.source) {
      'apple' => 'Apple',
      'google' => 'Google',
      _ => null,
    };
    final renews = data.isSubscribed && data.entitlement?.willRenew != 0;
    return FormPage(
      title: 'Delete my account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (renews && store != null)
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    'Cancel your subscription first',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    '$store keeps charging you after the account is deleted. Only you can cancel there.',
                  ),
                  FilledButton.tonal(
                    onPressed: () => openSubscription(context),
                    child: const Text('See subscription'),
                  ),
                ],
              ),
            )
          else if (renews)
            const Text(
              'Your subscription is cancelled too. What you paid for the time left is not paid back by itself.',
            ),
          const Text(
            'This removes your profile, measurements, goals, workouts, food, plans and predictions from our servers '
            'right away, and from our backups within 7 days. It cannot be undone.',
          ),
          const Text(
            'Copies on your other devices stay until you sign out there.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ExportPage()),
              ),
              child: const Text('Export my data first'),
            ),
          ),
          TextField(
            key: const Key('delete-word'),
            controller: _word,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(10)],
            decoration: const InputDecoration(labelText: 'Type DELETE'),
            onChanged: (_) => setState(() {}),
          ),
          if (_problem != null)
            Text(_problem!, style: TextStyle(color: theme.colorScheme.error)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: !_busy && _word.text.trim().toUpperCase() == 'DELETE'
                ? _delete
                : null,
            child: Text(_busy ? 'Deleting…' : 'Delete everything'),
          ),
        ],
      ),
    );
  }
}
