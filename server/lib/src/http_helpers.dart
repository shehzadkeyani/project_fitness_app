import 'dart:convert';

import 'package:shelf/shelf.dart';

import 'api_error.dart';

const _maxBodyBytes = 1024 * 1024;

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
  await for (final chunk in request.read()) {
    bytes.addAll(chunk);
    if (bytes.length > _maxBodyBytes) {
      throw const ApiError(413, 'invalid_request', 'The request is too large');
    }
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
