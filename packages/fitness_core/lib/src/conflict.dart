import 'dart:convert';

/// One version of a record, as far as choosing a winner is concerned.
class Version {
  const Version({
    required this.editedAt,
    required this.deleted,
    required this.data,
  });
  final DateTime editedAt;
  final bool deleted;

  /// Normalized fields. Ignored when [deleted].
  final Map<String, Object?> data;
}

/// Whether [incoming] replaces [current]. The device and the server both use
/// this, and the answer does not depend on which version arrived first:
/// a delete beats any edit, then the later edit wins, then equal times are
/// settled by comparing the contents.
bool incomingWins(Version current, Version incoming) {
  if (current.deleted) return false;
  if (incoming.deleted) return true;
  final byTime = incoming.editedAt.compareTo(current.editedAt);
  if (byTime != 0) return byTime > 0;
  return _canonical(incoming.data).compareTo(_canonical(current.data)) > 0;
}

String _canonical(Map<String, Object?> data) {
  final keys = data.keys.toList()..sort();
  return jsonEncode([
    for (final k in keys) [k, data[k]],
  ]);
}
