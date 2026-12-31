import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'app_state.dart';
import 'auth/secret_store.dart';
import 'browser/browser.dart';
import 'config.dart';
import 'data/device_storage.dart';
import 'reminders/notifier.dart';
import 'ui/app.dart';
import 'ui/send_file.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppState(
    config: AppConfig.fromBuild,
    secrets: KeychainStore(),
    storage: deviceStorage(),
    takeOver: kIsWeb ? takeOver : null,
    notifier: kIsWeb ? tabNotifier() : DeviceNotifier(),
  );
  if (kIsWeb) {
    // The barcode reader comes from our own server too.
    MobileScannerPlatform.instance.setBarcodeLibraryScriptUrl('zxing.js');
  } else {
    unawaited(clearSentFiles());
  }
  if (AppConfig.fromBuild.isComplete) app.start();
  runApp(FitnessApp(app: app, configured: AppConfig.fromBuild.isComplete));
}
