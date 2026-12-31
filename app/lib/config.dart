import 'package:flutter/foundation.dart';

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

  static final fromBuild = AppConfig(
    // The server hands out the browser version itself, so it is always the
    // address in the address bar.
    apiUrl: kIsWeb ? Uri.base.origin : const String.fromEnvironment('API_URL'),
    authUrl: _onThisSite(const String.fromEnvironment('AUTH_URL')),
    authKey: const String.fromEnvironment('AUTH_KEY'),
    appleShopKey: const String.fromEnvironment('REVENUECAT_APPLE_KEY'),
    googleShopKey: const String.fromEnvironment('REVENUECAT_GOOGLE_KEY'),
  );

  /// In the browser, `/auth/v1` means the site the page came from. One build
  /// then works at any address.
  static String _onThisSite(String url) =>
      kIsWeb && url.startsWith('/') ? '${Uri.base.origin}$url' : url;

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
const appName = 'Fit Persona';

/// Change this whenever the consent wording changes, so people are asked again.
const consentVersion = '2026-12-28.5';
