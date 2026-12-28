import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'api_error.dart';

const _maxBodyBytes = 1024 * 1024;

/// How much of a refused request is read before giving up on the sender.
const maxDiscardBytes = 16 * 1024 * 1024;

/// Reads a body that nothing has looked at, so that a refusal arrives.
Future<void> discardBody(Request request) async {
  try {
    var size = 0;
    await for (final chunk in request.read()) {
      size += chunk.length;
      if (size > maxDiscardBytes) break;
    }
  } catch (_) {
    // Already read, or the sender has gone.
  }
}

Response jsonResponse(
  int status,
  Object? body, [
  Map<String, String> headers = const {},
]) => Response(
  status,
  body: jsonEncode(body),
  headers: {
    'content-type': 'application/json',
    'cache-control': 'no-store',
    ...headers,
  },
);

String? bearer(Request request) {
  final header = request.headers['authorization'] ?? '';
  return header.startsWith('Bearer ') ? header.substring(7) : null;
}

Future<Map<String, Object?>> readJson(Request request) async {
  final bytes = <int>[];
  var size = 0;
  await for (final chunk in request.read()) {
    size += chunk.length;
    // The rest is still read, up to a point. Answering and closing while the
    // sender is busy makes Windows drop the answer.
    if (size > maxDiscardBytes) break;
    if (size <= _maxBodyBytes) bytes.addAll(chunk);
  }
  if (size > _maxBodyBytes) {
    throw const ApiError(413, 'invalid_request', 'The request is too large');
  }
  try {
    final body = jsonDecode(utf8.decode(bytes));
    if (body is Map<String, Object?>) return body;
  } on FormatException {
    // Falls through to the error below.
  }
  throw const ApiError(
    400,
    'invalid_request',
    'The body must be a JSON object',
  );
}

String text(Map<String, Object?> body, String field) => body[field] is String
    ? body[field]! as String
    : throw ApiError(400, 'invalid_request', '$field is needed');

int number(Map<String, Object?> body, String field) => body[field] is int
    ? body[field]! as int
    : throw ApiError(400, 'invalid_request', '$field is needed');

/// Compares a secret without showing, by how long it takes, where it differs.
bool sameText(String? given, String expected) {
  final a = utf8.encode(given ?? ''), b = utf8.encode(expected);
  var difference = a.length ^ b.length;
  for (var i = 0; i < b.length; i++) {
    difference |= b[i] ^ (i < a.length ? a[i] : 0);
  }
  return difference == 0;
}
