import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';

import 'api_error.dart';
import 'content_store.dart';
import 'http_helpers.dart';

const maxVideoBytes = 500 * 1024 * 1024;
const maxChunkBytes = 8 * 1024 * 1024;

/// Receives video files in parts and makes the version that apps download.
class VideoFiles {
  VideoFiles(this._store, this._folder, {this.ffmpeg = 'ffmpeg'});

  final ContentStore _store;
  final Directory _folder;
  final String ffmpeg;
  final _busy = <String>{};

  /// One at a time, because converting uses the whole processor.
  Future<void> _work = Future.value();

  /// Completes when everything received so far has been converted.
  Future<void> get idle => _work;

  File _file(String id, String kind) => File('${_folder.path}/$id.$kind');

  /// Picks up what a restart interrupted.
  Future<void> resume() async {
    for (final id in await _store.unfinishedVideos()) {
      _convert(id);
    }
  }

  Future<int> received(String id) async {
    final part = _file(id, 'part');
    return await part.exists() ? part.length() : 0;
  }

  /// Adds the next part. Returns how much has arrived, so a sender whose
  /// connection broke knows where to go on.
  Future<int> append(String id, int offset, Stream<List<int>> body) async {
    final video = await _store.video(id);
    if (video['status'] != 'uploading') {
      throw const ApiError(409, 'complete', 'This video has already arrived');
    }
    if (!_busy.add(id)) {
      throw const ApiError(409, 'busy', 'Another part is still arriving');
    }
    try {
      await _folder.create(recursive: true);
      final part = _file(id, 'part');
      final before = await received(id);
      if (offset != before) {
        // Not an error for the sender: it goes on from the right place.
        return before;
      }
      final total = video['bytes']! as int;
      final sink = part.openWrite(mode: FileMode.append);
      var size = 0;
      try {
        await for (final chunk in body) {
          size += chunk.length;
          if (size > maxDiscardBytes) break;
          if (size <= maxChunkBytes && before + size <= total) sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      if (size > maxChunkBytes || before + size > total) {
        // Drops what was kept of it, so the sender can send it again.
        final file = await part.open(mode: FileMode.append);
        await file.truncate(before);
        await file.close();
        throw const ApiError(413, 'invalid_request', 'Too much data');
      }
      if (before + size == total) {
        await _store.videoStatus(id, 'processing');
        _convert(id);
      }
      return before + size;
    } finally {
      _busy.remove(id);
    }
  }

  void _convert(String id) {
    _work = _work.then((_) => _convertNow(id)).catchError((Object _) async {
      await _store
          .videoStatus(id, 'failed', problem: 'It could not be read')
          .catchError((Object _) {});
    });
  }

  Future<void> _convertNow(String id) async {
    final part = _file(id, 'part'), done = _file(id, 'mp4');
    final working = _file(id, 'new.mp4'), cover = _file(id, 'jpg');
    if (await _hasFfmpeg()) {
      // At most 1280 pixels on the longer side, playable on every device.
      final made = await _ffmpeg([
        '-i', part.path, //
        '-map', '0:v:0', '-map', '0:a:0?', '-map_metadata', '-1',
        '-vf',
        "scale=w='min(1280,iw)':h='min(1280,ih)'"
            ':force_original_aspect_ratio=decrease:force_divisible_by=2',
        '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '24',
        '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '96k', '-ac', '2',
        '-movflags', '+faststart', working.path,
      ]);
      if (!made) {
        await part.delete();
        return _store.videoStatus(
          id,
          'failed',
          problem: 'This file is not a video we can read',
        );
      }
      await _ffmpeg(['-i', working.path, '-frames:v', '1', cover.path]);
      await working.rename(done.path);
      await part.delete();
    } else if (await _isMp4(part)) {
      await part.rename(done.path);
    } else {
      await part.delete();
      return _store.videoStatus(
        id,
        'failed',
        problem:
            'Without ffmpeg on the server, only MP4 videos (H.264) can be used',
      );
    }
    await _store.videoStatus(
      id,
      'ready',
      finalBytes: await done.length(),
      cover: await cover.exists(),
    );
  }

  Future<bool> _hasFfmpeg() async {
    try {
      return (await Process.run(ffmpeg, ['-version'])).exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  Future<bool> _ffmpeg(List<String> arguments) async {
    final process = await Process.start(ffmpeg, [
      // Only this file: a video list inside an upload must not make the
      // server open other files or addresses.
      '-nostdin', '-v', 'error', '-y', '-protocol_whitelist', 'file',
      '-format_whitelist',
      'mov,mp4,m4a,3gp,3g2,mj2,matroska,webm,avi,mpegts,mpeg',
      ...arguments,
    ]);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    final code = await process.exitCode.timeout(
      const Duration(minutes: 20),
      onTimeout: () {
        process.kill(ProcessSignal.sigkill);
        return -1;
      },
    );
    return code == 0;
  }

  static Future<bool> _isMp4(File file) async {
    final head = await file.openRead(0, 12).expand((b) => b).toList();
    return head.length == 12 &&
        String.fromCharCodes(head.sublist(4, 8)) == 'ftyp';
  }

  /// Serves a finished video or its cover, in parts when asked. The id cannot
  /// be guessed, and nothing personal is in it.
  Future<Response> serve(Request request, String name) async {
    final match = RegExp(r'^([0-9a-f-]{36})\.(mp4|jpg)$').firstMatch(name);
    final file = match == null ? null : _file(match[1]!, match[2]!);
    if (file == null || !await file.exists()) {
      throw const ApiError(404, 'not_found', 'Not found');
    }
    final size = await file.length();
    final headers = {
      'content-type': match![2] == 'mp4' ? 'video/mp4' : 'image/jpeg',
      'accept-ranges': 'bytes',
      // Never changes: a new upload gets a new id.
      'cache-control': 'public, max-age=31536000, immutable',
      'x-content-type-options': 'nosniff',
      // Compressing a video wastes time and hides its length.
      'content-encoding': 'identity',
    };
    final range = RegExp(r'^bytes=(\d{1,15})-(\d{0,15})$')
        .firstMatch(request.headers['range'] ?? '');
    if (range == null) {
      return Response.ok(
        file.openRead(),
        headers: {...headers, 'content-length': '$size'},
      );
    }
    final start = int.parse(range[1]!);
    final asked = range[2]!.isEmpty ? size - 1 : int.parse(range[2]!);
    final end = asked < size ? asked : size - 1;
    if (start > end) {
      return Response(416, headers: {'content-range': 'bytes */$size'});
    }
    return Response(
      206,
      body: file.openRead(start, end + 1),
      headers: {
        ...headers,
        'content-length': '${end - start + 1}',
        'content-range': 'bytes $start-$end/$size',
      },
    );
  }
}
