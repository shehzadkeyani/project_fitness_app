import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Phone apps have no folders to save in, so everything goes through their
/// share menu. A browser can download, also on a phone.
bool get isPhone =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };

const _prefix = 'fit-persona-share-';

/// Asks where to save. False when the person changed their mind.
Future<bool> saveFile(String name, Uint8List bytes, XTypeGroup type) async {
  if (kIsWeb) {
    // The browser decides whether to ask for a place.
    await XFile.fromData(bytes, name: name).saveTo(name);
    return true;
  }
  final place = await getSaveLocation(
    suggestedName: name,
    acceptedTypeGroups: [type],
  );
  if (place == null) return false;
  await File(place.path).writeAsBytes(bytes);
  return true;
}

/// Opens the device's own share menu. False when the person closed it.
/// [from] is where a tablet or a Mac points the menu.
Future<bool> sendFile(
  String name,
  Uint8List bytes, {
  required String mimeType,
  String? text,
  Rect? from,
}) async {
  if (kIsWeb) {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
        text: text,
        // Said on the page instead, next to the button for saving.
        downloadFallbackEnabled: false,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
  final folder = await (await getTemporaryDirectory()).createTemp(_prefix);
  try {
    final file = File(p.join(folder.path, name));
    await file.writeAsBytes(bytes);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        text: text,
        sharePositionOrigin: from,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  } finally {
    // Elsewhere the other app may still be reading it, and iPhones have copied
    // it by now. The app clears what is left when it starts.
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await folder.delete(recursive: true);
    }
  }
}

/// Where [context] is on the screen, for [sendFile].
Rect? placeOf(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
}

/// Removes files that were shared earlier.
Future<void> clearSentFiles() async {
  try {
    await for (final f in (await getTemporaryDirectory()).list()) {
      if (f is Directory && p.basename(f.path).startsWith(_prefix)) {
        await f.delete(recursive: true);
      }
    }
  } catch (_) {
    // Nothing depends on it, and the system clears this folder too.
  }
}
