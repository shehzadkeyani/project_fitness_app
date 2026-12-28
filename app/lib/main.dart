import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app_state.dart';
import 'auth/secret_store.dart';
import 'config.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppState(
    config: AppConfig.fromBuild,
    secrets: KeychainStore(),
    folder: getApplicationSupportDirectory,
  );
  if (AppConfig.fromBuild.isComplete) app.start();
  runApp(FitnessApp(app: app, configured: AppConfig.fromBuild.isComplete));
}
