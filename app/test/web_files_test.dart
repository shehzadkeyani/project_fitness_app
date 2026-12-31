import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files in `web` that only work with one version of a package.
const _files = {
  'drift': ('2.36.0', 'drift_worker.js: copy it from the package'),
  'sqlite3': (
    '3.9.4',
    'sqlite3.wasm: from the release at github.com/simolus3/sqlite3.dart',
  ),
  'mobile_scanner': (
    '7.5.1',
    'zxing.js and zxing_reader.wasm: from the npm package zxing-wasm, in the version named in '
        'lib/src/web/web_library_versions.dart. Keep the lines at the end of zxing.js',
  ),
};

void main() {
  test('the files of the browser version fit the packages', () {
    // Git on Windows may write it with other line endings.
    final lock = File('../pubspec.lock')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    for (final MapEntry(key: package, value: (version, file))
        in _files.entries) {
      final used = RegExp(
        '^  $package:\n(?:    .*\n)*?    version: "(.*)"',
        multiLine: true,
      ).firstMatch(lock)?[1];
      expect(
        used,
        version,
        reason: 'Replace in app/web $file. Then change the version here.',
      );
    }
  });
}
