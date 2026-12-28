import 'dart:io';

import 'package:postgres/postgres.dart';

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
