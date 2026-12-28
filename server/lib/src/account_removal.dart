import 'package:http/http.dart' as http;

import 'billing.dart';
import 'sync_store.dart';

/// Removes people from the sign-in service, Supabase Auth.
class SignInAdmin {
  SignInAdmin({required this.authUrl, required this.key, http.Client? client})
    : _http = client ?? http.Client();
  final String authUrl;

  /// The secret key. It can do anything, so it never leaves the server.
  final String key;
  final http.Client _http;

  Future<void> remove(String userId) async {
    final response = await _http
        .delete(
          Uri.parse('$authUrl/admin/users/$userId'),
          headers: {'apikey': key, 'authorization': 'Bearer $key'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200 && response.statusCode != 404) {
      throw http.ClientException('sign-in service: ${response.statusCode}');
    }
  }
}

/// Deletes an account here first, then with the outside services. Whatever
/// they do not answer now is asked again by [finish], once a day.
class AccountRemoval {
  AccountRemoval(this._store, {this.billing, this.signIn});
  final SyncStore _store;
  final Billing? billing;
  final SignInAdmin? signIn;

  Future<void> remove(String userId) async {
    await _store.deleteAccount(userId);
    await _finishOne(userId);
  }

  /// Returns how many are still not finished.
  Future<int> finish() async {
    var left = 0;
    for (final user in await _store.unfinishedDeletions()) {
      if (!await _finishOne(user)) left++;
    }
    return left;
  }

  Future<bool> _finishOne(String userId) async {
    Future<bool> done(Future<void>? work) async {
      try {
        await work;
        return true;
      } catch (_) {
        return false;
      }
    }

    // One failing must not keep the other from being asked.
    final paid = await done(billing?.forget(userId));
    final signedUp = signIn != null && await done(signIn!.remove(userId));
    if (!paid || !signedUp) return false;
    await _store.deletionFinished(userId);
    return true;
  }
}
