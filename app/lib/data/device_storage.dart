import 'package:drift/drift.dart' show QueryExecutor;

export 'device_storage_io.dart'
    if (dart.library.js_interop) 'device_storage_web.dart'
    show deviceStorage;

/// Where this device keeps things: files in the app's own folder, or the
/// storage of the browser.
abstract interface class DeviceStorage {
  /// The database of one person. [key] is hex text.
  Future<QueryExecutor> openDatabase(String userId, String key);

  /// Does nothing when there is none.
  Future<void> deleteDatabase(String userId);

  Future<ContentFiles> contentFiles();
}

/// Published exercises, recipes and videos on this device. Nothing personal is
/// in them.
abstract interface class ContentFiles {
  /// What [saveIndex] kept, or null.
  Future<String?> readIndex();
  Future<void> saveIndex(String index);

  /// The videos that are completely here.
  Future<Set<String>> videos();

  /// Keeps a video of [bytes] bytes. False when it did not arrive whole.
  /// [server] is where it can also be played from.
  Future<bool> addVideo(
    String id,
    Uri server,
    int bytes,
    Future<Stream<List<int>>?> Function() download,
  );
  Future<void> deleteVideo(String id);

  /// Where the player finds a video that is in [videos] or was added.
  Uri videoAddress(String id);
}
