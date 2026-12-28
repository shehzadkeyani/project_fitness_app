/// Set when building, for example
/// `flutter run --dart-define-from-file=config/dev.json`.
class AppConfig {
  const AppConfig({
    required this.apiUrl,
    required this.authUrl,
    required this.authKey,
    this.appleShopKey = '',
    this.googleShopKey = '',
  });

  static const fromBuild = AppConfig(
    apiUrl: String.fromEnvironment('API_URL'),
    authUrl: String.fromEnvironment('AUTH_URL'),
    authKey: String.fromEnvironment('AUTH_KEY'),
    appleShopKey: String.fromEnvironment('REVENUECAT_APPLE_KEY'),
    googleShopKey: String.fromEnvironment('REVENUECAT_GOOGLE_KEY'),
  );

  /// Our sync API, such as `https://api.example.com`.
  final String apiUrl;

  /// Supabase Auth, such as `https://<project>.supabase.co/auth/v1`.
  final String authUrl;

  /// The Supabase publishable key. It is meant to be public.
  final String authKey;

  /// RevenueCat's public keys for the iPhone and Android apps.
  final String appleShopKey;
  final String googleShopKey;

  /// A policy or help page on our server, such as `terms`.
  Uri page(String name) => Uri.parse(apiUrl).resolve('/$name');

  bool get isComplete => apiUrl.isNotEmpty && authUrl.isNotEmpty;
}

/// Raise together with the number after `+` in pubspec.yaml.
const appBuild = 5;
const appName = 'Personal Care';

/// Change this whenever the consent wording changes, so people are asked again.
const consentVersion = '2026-12-28.5';
