import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Writes a small ZIP archive laid out like the ones from USDA, with every
/// file in a dated folder.
File writeZip(File file, Map<String, String> contents) {
  final out = BytesBuilder(), list = BytesBuilder();
  void fields(BytesBuilder to, List<(int, int)> values) {
    for (final (value, bytes) in values) {
      for (var i = 0; i < bytes; i++) {
        to.addByte((value >> (8 * i)) & 0xFF);
      }
    }
  }

  for (final MapEntry(key: name, value: text) in contents.entries) {
    final path = utf8.encode('FoodData_test/$name');
    final data = utf8.encode(text);
    final packed = ZLibEncoder(raw: true).convert(data);
    final offset = out.length;
    // Flags, method, time, date, checksum, sizes, name and extra lengths.
    final shared = [
      (0, 2), (8, 2), (0, 4), (0, 4), //
      (packed.length, 4), (data.length, 4), (path.length, 2), (0, 2),
    ];
    fields(out, [(0x04034b50, 4), (20, 2), ...shared]);
    out
      ..add(path)
      ..add(packed);
    fields(list, [(0x02014b50, 4), (20, 2), (20, 2), ...shared]);
    // Comment, disk, attributes, then where the file starts.
    fields(list, [(0, 2), (0, 2), (0, 2), (0, 4), (offset, 4)]);
    list.add(path);
  }
  final start = out.length;
  final entries = list.toBytes();
  out.add(entries);
  final n = contents.length;
  fields(out, [
    (0x06054b50, 4), (0, 2), (0, 2), (n, 2), (n, 2), //
    (entries.length, 4), (start, 4), (0, 2),
  ]);
  file.writeAsBytesSync(out.toBytes());
  return file;
}
