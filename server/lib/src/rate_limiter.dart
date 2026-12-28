/// Allows [limit] calls per minute for each key. Counts live in this server
/// process, so with several running copies the real limit is higher.
class RateLimiter {
  RateLimiter({this.limit = 120, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final int limit;
  final DateTime Function() _now;
  int _minute = 0;
  final _counts = <String, int>{};

  /// Seconds to wait, or null when the call may go ahead.
  int? check(String key) {
    final seconds = _now().millisecondsSinceEpoch ~/ 1000;
    if (seconds ~/ 60 != _minute) {
      _minute = seconds ~/ 60;
      _counts.clear();
    }
    final count = _counts.update(key, (n) => n + 1, ifAbsent: () => 1);
    return count > limit ? 60 - seconds % 60 : null;
  }
}
