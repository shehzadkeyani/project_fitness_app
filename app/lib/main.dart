import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app_state.dart';
import 'auth/secret_store.dart';
import 'config.dart';
import 'reminders/notifier.dart';
import 'ui/app.dart';
import 'ui/your_data.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppState(
    config: AppConfig.fromBuild,
    secrets: KeychainStore(),
    folder: getApplicationSupportDirectory,
    notifier: DeviceNotifier(),
  );
  if (AppConfig.fromBuild.isComplete) app.start();
  unawaited(clearOldExports());
  runApp(FitnessApp(app: app, configured: AppConfig.fromBuild.isComplete));
}
