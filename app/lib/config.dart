/// Set when building, for example
/// `flutter run --dart-define-from-file=config/dev.json`.
class AppConfig {
  const AppConfig({
    required this.apiUrl,
    required this.authUrl,
    required this.authKey,
  });

  static const fromBuild = AppConfig(
    apiUrl: String.fromEnvironment('API_URL'),
    authUrl: String.fromEnvironment('AUTH_URL'),
    authKey: String.fromEnvironment('AUTH_KEY'),
  );

  /// Our sync API, such as `https://api.example.com`.
  final String apiUrl;

  /// Supabase Auth, such as `https://<project>.supabase.co/auth/v1`.
  final String authUrl;

  /// The Supabase publishable key. It is meant to be public.
  final String authKey;

  bool get isComplete => apiUrl.isNotEmpty && authUrl.isNotEmpty;
}

/// Raise together with the number after `+` in pubspec.yaml.
const appBuild = 4;
const appName = 'Personal Care';

/// Change this whenever the consent wording changes, so people are asked again.
const consentVersion = '2026-12-28.4';
