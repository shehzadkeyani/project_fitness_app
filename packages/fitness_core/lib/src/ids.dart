import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A time-ordered id (UUID version 7) that a device can create offline.
String newId() => _uuid.v7();

final _uuidPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

/// Whether [value] is a lower-case UUID. Upper case is refused so that one
/// record can never have two spellings.
bool isUuid(Object? value) => value is String && _uuidPattern.hasMatch(value);
