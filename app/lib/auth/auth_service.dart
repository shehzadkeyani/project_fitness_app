import 'dart:async';
import 'dart:convert';

import 'package:fitness_core/fitness_core.dart';
import 'package:http/http.dart' as http;

import '../sync/sync_api.dart';
import 'secret_store.dart';

class Session {
  const Session({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  Map<String, Object?> toJson() => {
    'user_id': userId,
    'email': email,
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': formatInstant(expiresAt),
  };

  factory Session.fromJson(Map<String, Object?> json) => Session(
    userId: json['user_id']! as String,
    email: json['email']! as String,
    accessToken: json['access_token']! as String,
    refreshToken: json['refresh_token']! as String,
    expiresAt: DateTime.parse(json['expires_at']! as String),
  );
}

/// A sign-in problem, worded for the person.
class AuthProblem implements Exception {
  const AuthProblem(this.message);
  final String message;
}

/// Signs people in with a code sent by email, using Supabase Auth. The session
/// is kept on the device, so opening the app never needs a connection.
class AuthService {
  AuthService({
    required this.baseUrl,
    required this.publicKey,
    required this._secrets,
    required http.Client client,
  }) : _http = client;

  static const _sessionKey = 'session';

  final String baseUrl;
  final String publicKey;
  final SecretStore _secrets;
  final http.Client _http;
  Session? _session;
  Future<void>? _refreshing;

  Session? get session => _session;

  Future<Session?> restore() async {
    final saved = await _secrets.read(_sessionKey);
    if (saved == null) return null;
    return _session = Session.fromJson(
      jsonDecode(saved) as Map<String, Object?>,
    );
  }

  Future<void> sendCode(String email) async {
    final response = await _post('/otp', {'email': email, 'create_user': true});
    if (response.statusCode == 429) {
      throw const AuthProblem(
        'Too many codes requested. Wait a minute, then try again.',
      );
    }
    if (response.statusCode >= 500) {
      throw const AuthProblem('We could not send the code. Try again shortly.');
    }
    if (response.statusCode != 200) {
      throw const AuthProblem('Check the email address and try again.');
    }
  }

  Future<Session> verifyCode(String email, String code) async {
    final response = await _post('/verify', {
      'type': 'email',
      'email': email,
      'token': code,
    });
    if (response.statusCode == 429) {
      throw const AuthProblem('Too many tries. Wait a minute, then try again.');
    }
    if (response.statusCode >= 500) {
      throw const AuthProblem('Sign-in is having trouble. Try again shortly.');
    }
    if (response.statusCode != 200) {
      throw const AuthProblem(
        'That code is wrong or has expired. Check it or send a new one.',
      );
    }
    return _keep(response);
  }

  /// A token for the sync API. [refused] is one the server just turned down.
  Future<String> token({String? refused}) async {
    final current = _session;
    if (current == null) throw SignedOut();
    final expiring =
        current.expiresAt.difference(DateTime.now()) <
        const Duration(minutes: 1);
    if (expiring || current.accessToken == refused) {
      // Each refresh token works once, so everyone waits for the same refresh.
      await (_refreshing ??= _refresh(current)
          .whenComplete(() => _refreshing = null));
    }
    return (_session ?? (throw SignedOut())).accessToken;
  }

  Future<void> _refresh(Session old) async {
    final http.Response response;
    try {
      response = await _post('/token?grant_type=refresh_token', {
        'refresh_token': old.refreshToken,
      });
    } on AuthProblem {
      throw Unreachable();
    }
    if (response.statusCode == 200) {
      await _keep(response);
    } else if (response.statusCode == 429 || response.statusCode >= 500) {
      throw Unreachable();
    } else {
      throw SignedOut();
    }
  }

  /// Forgets the session here and, when there is a connection, on the server.
  Future<void> signOut({bool everywhere = false}) async {
    final old = _session;
    if (old != null) {
      try {
        final token = await this.token();
        final response = await _post(
          '/logout?scope=${everywhere ? 'global' : 'local'}',
          const {},
          bearer: token,
        );
        if (everywhere && response.statusCode >= 300) {
          throw const AuthProblem(
            'Your other devices could not be signed out. Try again shortly.',
          );
        }
      } on Exception catch (e) {
        if (everywhere) {
          if (e is AuthProblem) rethrow;
          throw const AuthProblem(
            'Signing out everywhere needs an internet connection.',
          );
        }
      }
    }
    _session = null;
    await _secrets.delete(_sessionKey);
  }

  Future<Session> _keep(http.Response response) async {
    final body = jsonDecode(response.body) as Map<String, Object?>;
    final user = body['user']! as Map<String, Object?>;
    final session = Session(
      userId: user['id']! as String,
      email: user['email']! as String,
      accessToken: body['access_token']! as String,
      refreshToken: body['refresh_token']! as String,
      expiresAt: DateTime.now().add(
        Duration(seconds: body['expires_in']! as int),
      ),
    );
    // Saved before use: if the app closes now, the old refresh token is spent.
    await _secrets.write(_sessionKey, jsonEncode(session.toJson()));
    return _session = session;
  }

  Future<http.Response> _post(
    String path,
    Map<String, Object?> body, {
    String? bearer,
  }) async {
    try {
      return await _http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {
              'content-type': 'application/json',
              if (publicKey.isNotEmpty) 'apikey': publicKey,
              if (bearer != null) 'authorization': 'Bearer $bearer',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
    } on Exception {
      throw const AuthProblem(
        'No connection. Check your internet and try again.',
      );
    }
  }
}
