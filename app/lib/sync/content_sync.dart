import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitness_core/fitness_core.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../data/local_store.dart';
import 'sync_engine.dart';

/// Brings published exercises, recipes and videos to the device after each sync,
/// so they are there when there is no connection. Nothing personal is in it.
class ContentSync extends ChangeNotifier {
  ContentSync({
    required this._folder,
    required this._baseUrl,
    required this._store,
    required this._sync,
    http.Client? client,
  }) : _http = client ?? http.Client() {
    _sync.phase.addListener(_synced);
  }

  final Directory _folder;
  final Uri _baseUrl;
  final http.Client _http;
  final LocalStore _store;
  final SyncEngine _sync;

  Map<String, Object?>? _content;

  /// Videos that are completely on this device.
  final _videos = <String>{};
  Future<void>? _running;
  bool _again = false;
  bool _stopped = false;

  File get _index => File(p.join(_folder.path, 'content.json'));
  File _file(String video) => File(p.join(_folder.path, '$video.mp4'));

  /// Uses what an earlier run brought in.
  Future<void> load() async {
    try {
      await _folder.create(recursive: true);
      if (await _index.exists()) {
        _use(jsonDecode(await _index.readAsString()) as Map<String, Object?>);
      } else {
        _useBuiltIn();
      }
      await for (final f in _folder.list()) {
        if (p.extension(f.path) == '.mp4') {
          _videos.add(p.basenameWithoutExtension(f.path));
        }
      }
    } catch (_) {
      // Damaged files are fetched again, and what is built in works meanwhile.
      _content = null;
      _useBuiltIn();
    }
  }

  static void _useBuiltIn() {
    publishExercises(const []);
    publishRecipes(const []);
  }

  void _use(Map<String, Object?> content) {
    // Null when an earlier version of the app or server wrote it.
    List<T> read<T>(String key, T Function(Object? json) parse) {
      final items = <T>[];
      for (final json in (content[key] as List?) ?? const []) {
        try {
          items.add(parse(json));
        } on InvalidRecord {
          // Made for a newer version of the app.
        }
      }
      return items;
    }

    Set<String> ids(String key) =>
        ((content[key] as List?) ?? const []).cast<String>().toSet();
    publishExercises(
      read('exercises', exerciseFromJson),
      hidden: ids('hidden'),
    );
    publishRecipes(
      read('recipes', recipeFromJson),
      hidden: ids('hidden_recipes'),
    );
    _content = content;
  }

  List<Map<String, Object?>> get _listed =>
      ((_content?['videos'] as List?) ?? const []).cast();

  /// The video of [exercise], when it is on this device.
  File? videoFile(Exercise? exercise) {
    final video = exercise?.video;
    return video != null && _videos.contains(video) ? _file(video) : null;
  }

  /// Where the videos come from, one line for each.
  List<String> get credits =>
      {for (final v in _listed) '${v['source']} (${v['license']})'}.toList();

  void _synced() {
    if (_sync.phase.value == SyncPhase.idle) unawaited(refresh());
  }

  /// Fetches what changed, then the videos for the sessions to come. A call
  /// made meanwhile starts one more round, because the plan may have changed.
  Future<void> refresh() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _rounds().whenComplete(() => _running = null);
  }

  Future<void> _rounds() async {
    do {
      _again = false;
      try {
        await _refresh();
      } catch (_) {
        // No connection or no space. The next sync tries again.
      }
    } while (_again && !_stopped);
  }

  Future<void> _refresh() async {
    if (_stopped) return;
    // An index from before there were recipes is fetched again.
    final known = _content?['recipes'] == null ? null : _content?['version'];
    final response = await _http
        .get(_baseUrl.resolve('/v1/content?known=${known ?? ''}'))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200 || _stopped) return;
    final next = jsonDecode(response.body) as Map<String, Object?>;
    if (next.containsKey('exercises')) {
      _use(next);
      final temporary = File('${_index.path}.new');
      await temporary.writeAsString(response.body, flush: true);
      await temporary.rename(_index.path);
      notifyListeners();
    }

    final listed = {for (final v in _listed) v['id']! as String: v};
    final monday = formatDate(weekStart(_store.now()));
    final wanted = {
      for (final i in await _store.watchPlanItems(monday).first)
        ?exerciseLibrary[i.exerciseId]?.video,
    };
    for (final id in wanted) {
      final video = listed[id];
      if (_stopped) return;
      if (video == null || _videos.contains(id)) continue;
      if (await _download(id, video['bytes']! as int)) {
        _videos.add(id);
        notifyListeners();
      }
    }
    for (final id in _videos.difference(listed.keys.toSet())) {
      _videos.remove(id);
      notifyListeners();
      await _file(id).delete();
    }
  }

  Future<bool> _download(String id, int bytes) async {
    final part = File('${_file(id).path}.part');
    final response = await _http
        .send(http.Request('GET', _baseUrl.resolve('/v1/media/$id.mp4')))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) return false;
    final sink = part.openWrite();
    try {
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 30),
      )) {
        if (_stopped) return false;
        sink.add(chunk);
      }
    } finally {
      await sink.close();
    }
    if (await part.length() != bytes) return false;
    await part.rename(_file(id).path);
    return true;
  }

  Future<void> stop() async {
    _stopped = true;
    _sync.phase.removeListener(_synced);
    await _running;
  }
}
