import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A time-ordered id (UUID version 7) that a device can create offline.
String newId() => _uuid.v7();

/// The same id every time for the same [parent] and [purpose], so that two
/// devices doing the same one-off conversion make one record, not two.
String derivedId(String parent, String purpose) => _uuid.v5(parent, purpose);

final _uuidPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

/// Whether [value] is a lower-case UUID. Upper case is refused so that one
/// record can never have two spellings.
bool isUuid(Object? value) => value is String && _uuidPattern.hasMatch(value);
