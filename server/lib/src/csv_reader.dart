import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// One line of a CSV file. The values are read only when asked for, because
/// the USDA files have tens of millions of lines.
class CsvRow {
  CsvRow._(this._columns);
  final Map<String, int> _columns;
  Uint8List _bytes = Uint8List(1024);

  /// Where each field ends in [_bytes].
  final _ends = <int>[];
  int _length = 0;

  int column(String name) =>
      _columns[name] ?? (throw FormatException('No column named $name'));

  void _add(int byte) {
    if (_length == _bytes.length) {
      _bytes = Uint8List(_length * 2)..setAll(0, _bytes);
    }
    _bytes[_length++] = byte;
  }

  (int, int) _range(int column) => column >= _ends.length
      ? (0, 0)
      : (column == 0 ? 0 : _ends[column - 1], _ends[column]);

  String text(int column) {
    final (start, end) = _range(column);
    return utf8
        .decode(Uint8List.sublistView(_bytes, start, end), allowMalformed: true)
        .trim();
  }

  /// A whole number, or -1 when it is empty or something else.
  int integer(int column) {
    final (start, end) = _range(column);
    if (start == end) return -1;
    var value = 0;
    for (var i = start; i < end; i++) {
      final digit = _bytes[i] - 48;
      if (digit < 0 || digit > 9) return -1;
      value = value * 10 + digit;
    }
    return value;
  }

  double? number(int column) => double.tryParse(text(column));
}

/// Reads a CSV file with a header line and calls [onRow] for each line after
/// it. The same [CsvRow] is used again for every line.
Future<void> readCsv(
  Stream<List<int>> source,
  void Function(CsvRow row) onRow,
) async {
  final columns = <String, int>{};
  final row = CsvRow._(columns);
  var quoted = false, afterQuote = false, header = true, empty = true;

  void endRow() {
    row._ends.add(row._length);
    if (header) {
      for (var i = 0; i < row._ends.length; i++) {
        // Some files start with a byte order mark.
        columns[row.text(i).replaceAll('\uFEFF', '')] = i;
      }
      header = false;
    } else if (!empty) {
      onRow(row);
    }
    row._ends.clear();
    row._length = 0;
    empty = true;
  }

  await for (final chunk in source) {
    for (final byte in chunk) {
      if (quoted) {
        if (byte == 0x22) {
          quoted = false;
          afterQuote = true;
        } else {
          row._add(byte);
        }
        continue;
      }
      switch (byte) {
        case 0x22: // A quote. Two in a row inside quotes stand for one.
          if (afterQuote) row._add(byte);
          quoted = true;
          afterQuote = false;
          empty = false;
        case 0x2C: // A comma.
          row._ends.add(row._length);
          afterQuote = false;
          empty = false;
        case 0x0A:
          afterQuote = false;
          endRow();
        case 0x0D:
          break;
        default:
          afterQuote = false;
          empty = false;
          row._add(byte);
      }
    }
  }
  if (!empty) endRow();
}

/// The files inside a ZIP archive, read straight from it, so that gigabytes
/// never have to be unpacked to disk.
class ZipReader {
  ZipReader._(this._file, this._entries);
  final File _file;
  final Map<String, ({int offset, int packed, bool deflated})> _entries;

  static Future<ZipReader> open(File file) async {
    final input = await file.open();
    try {
      final size = await input.length();
      Future<ByteData> at(int offset, int length) async {
        await input.setPosition(offset);
        final bytes = await input.read(length);
        if (bytes.length < length) {
          throw const FormatException('The ZIP file is cut short');
        }
        return ByteData.sublistView(bytes);
      }

      const le = Endian.little;
      // The end record is last, after which only a comment can follow.
      final tailLength = size < 65557 ? size : 65557;
      final tail = await at(size - tailLength, tailLength);
      var end = tailLength - 22;
      while (end >= 0 && tail.getUint32(end, le) != 0x06054b50) {
        end--;
      }
      if (end < 0) throw const FormatException('This is not a ZIP file');
      var count = tail.getUint16(end + 10, le);
      var length = tail.getUint32(end + 12, le);
      var start = tail.getUint32(end + 16, le);
      if (end >= 20 && tail.getUint32(end - 20, le) == 0x07064b50) {
        final big = await at(tail.getUint64(end - 12, le), 56);
        count = big.getUint64(32, le);
        length = big.getUint64(40, le);
        start = big.getUint64(48, le);
      }
      final list = await at(start, length);
      final entries = <String, ({int offset, int packed, bool deflated})>{};
      var p = 0;
      for (var i = 0; i < count; i++) {
        final method = list.getUint16(p + 10, le);
        var packed = list.getUint32(p + 20, le);
        final unpacked = list.getUint32(p + 24, le);
        final nameLength = list.getUint16(p + 28, le);
        final extraLength = list.getUint16(p + 30, le);
        final commentLength = list.getUint16(p + 32, le);
        var offset = list.getUint32(p + 42, le);
        final name = utf8.decode(
          Uint8List.sublistView(list, p + 46, p + 46 + nameLength),
          allowMalformed: true,
        );
        // Sizes past 4 GB are in an extra field, only those that need it.
        var e = p + 46 + nameLength;
        final extraEnd = e + extraLength;
        while (e + 4 <= extraEnd) {
          final id = list.getUint16(e, le), n = list.getUint16(e + 2, le);
          if (id == 1) {
            var f = e + 4;
            if (unpacked == 0xFFFFFFFF) f += 8;
            if (packed == 0xFFFFFFFF) {
              packed = list.getUint64(f, le);
              f += 8;
            }
            if (offset == 0xFFFFFFFF) offset = list.getUint64(f, le);
          }
          e += 4 + n;
        }
        if (method == 0 || method == 8) {
          // The name without its folder, which has the release date in it.
          entries[name.split('/').last] = (
            offset: offset,
            packed: packed,
            deflated: method == 8,
          );
        }
        p = extraEnd + commentLength;
      }
      return ZipReader._(file, entries);
    } finally {
      await input.close();
    }
  }

  bool has(String name) => _entries.containsKey(name);

  Stream<List<int>> read(String name) async* {
    final entry =
        _entries[name] ??
        (throw FormatException('$name is missing from ${_file.path}'));
    final input = await _file.open();
    final ByteData header;
    try {
      await input.setPosition(entry.offset);
      header = ByteData.sublistView(await input.read(30));
    } finally {
      await input.close();
    }
    if (header.getUint32(0, Endian.little) != 0x04034b50) {
      throw const FormatException('The ZIP file is damaged');
    }
    final start =
        entry.offset +
        30 +
        header.getUint16(26, Endian.little) +
        header.getUint16(28, Endian.little);
    final packed = _file.openRead(start, start + entry.packed);
    yield* entry.deflated ? packed.transform(ZLibDecoder(raw: true)) : packed;
  }
}
