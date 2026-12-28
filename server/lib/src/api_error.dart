/// An answer other than success: a fixed [code] for the app and a plain
/// [message] for people.
class ApiError implements Exception {
  const ApiError(
    this.status,
    this.code,
    this.message, {
    this.headers = const {},
  });
  final int status;
  final String code;
  final String message;
  final Map<String, String> headers;
}
