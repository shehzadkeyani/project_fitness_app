import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'device_storage.dart';
import 'open_database.dart';

DeviceStorage deviceStorage() => FolderStorage(getApplicationSupportDirectory);

class FolderStorage implements DeviceStorage {
  FolderStorage(
    this._folder, {
    QueryExecutor Function(File file, String key) openDatabase = openEncrypted,
  }) : _open = openDatabase;
  final Future<Directory> Function() _folder;
  final QueryExecutor Function(File file, String key) _open;

  Future<File> _file(String userId) async =>
      File(p.join((await _folder()).path, 'private', '$userId.db'));

  @override
  Future<QueryExecutor> openDatabase(String userId, String key) async {
    final file = await _file(userId);
    await file.parent.create(recursive: true);
    return _open(file, key);
  }

  @override
  Future<void> deleteDatabase(String userId) async =>
      deleteDatabaseFiles(await _file(userId));

  @override
  Future<ContentFiles> contentFiles() async =>
      ContentFolder(Directory(p.join((await _folder()).path, 'content')));
}

class ContentFolder implements ContentFiles {
  ContentFolder(this._folder);
  final Directory _folder;

  File get _index => File(p.join(_folder.path, 'content.json'));
  File _file(String video) => File(p.join(_folder.path, '$video.mp4'));

  @override
  Future<String?> readIndex() async =>
      await _index.exists() ? _index.readAsString() : null;

  @override
  Future<void> saveIndex(String index) async {
    await _folder.create(recursive: true);
    final temporary = File('${_index.path}.new');
    await temporary.writeAsString(index, flush: true);
    await temporary.rename(_index.path);
  }

  @override
  Future<Set<String>> videos() async {
    if (!await _folder.exists()) return {};
    return {
      await for (final f in _folder.list())
        if (p.extension(f.path) == '.mp4') p.basenameWithoutExtension(f.path),
    };
  }

  @override
  Future<bool> addVideo(
    String id,
    Uri server,
    int bytes,
    Future<Stream<List<int>>?> Function() download,
  ) async {
    final chunks = await download();
    if (chunks == null) return false;
    final part = File('${_file(id).path}.part');
    final sink = part.openWrite();
    try {
      await chunks.forEach(sink.add);
    } finally {
      await sink.close();
    }
    if (await part.length() != bytes) return false;
    await part.rename(_file(id).path);
    return true;
  }

  @override
  Future<void> deleteVideo(String id) => _file(id).delete();

  @override
  Uri videoAddress(String id) => _file(id).uri;
}
