import 'dart:io';

import 'package:postgres/postgres.dart';

import 'account_removal.dart';
import 'billing.dart';
import 'practice_billing.dart';

String requireEnv(String name) {
  final value = Platform.environment[name];
  if (value == null || value.isEmpty) {
    stderr.writeln('Missing setting: $name');
    exit(64);
  }
  return value;
}

/// Reads `postgres://user:password@host:port/database`.
Endpoint endpointFrom(String url) {
  final uri = Uri.parse(url);
  final info = uri.userInfo.split(':');
  return Endpoint(
    host: uri.host,
    port: uri.hasPort ? uri.port : 5432,
    database: uri.pathSegments.isEmpty ? 'postgres' : uri.pathSegments.first,
    username: Uri.decodeComponent(info.first),
    password: info.length > 1
        ? Uri.decodeComponent(info.sublist(1).join(':'))
        : null,
  );
}

/// Encrypted unless the database is on this machine or `DATABASE_SSL=disable`.
SslMode sslModeFor(Endpoint endpoint) {
  final local = {'localhost', '127.0.0.1'}.contains(endpoint.host);
  return local || Platform.environment['DATABASE_SSL'] == 'disable'
      ? SslMode.disable
      : SslMode.require;
}

/// How subscriptions are sold: `BILLING=revenuecat` with its keys,
/// `BILLING=practice` on one's own computer only, or not yet.
Billing? billingFrom(Map<String, String> env, {required bool onlyHere}) {
  switch (env['BILLING'] ?? '') {
    case '':
      return null;
    case 'practice':
      if (!onlyHere) {
        stderr.writeln('BILLING=practice needs HOST=127.0.0.1');
        exit(64);
      }
      return PracticeBilling(
        address: Uri.parse(env['PUBLIC_URL'] ?? 'http://localhost:8080'),
      );
    case 'revenuecat':
      return RevenueCat(
        project: requireEnv('REVENUECAT_PROJECT'),
        secretKey: requireEnv('REVENUECAT_SECRET_KEY'),
        purchaseLink: env['REVENUECAT_PURCHASE_LINK'],
        allowTestCards: env['REVENUECAT_TEST_CARDS'] == 'yes',
      );
    case final other:
      stderr.writeln('BILLING cannot be $other');
      exit(64);
  }
}

/// Without `AUTH_ADMIN_KEY` a deleted account keeps its sign-in address.
SignInAdmin? signInAdminFrom(Map<String, String> env) {
  final key = env['AUTH_ADMIN_KEY'] ?? '';
  if (key.isEmpty) return null;
  return SignInAdmin(
    authUrl: env['AUTH_ADMIN_URL'] ?? requireEnv('AUTH_URL'),
    key: key,
  );
}
