// Photos of the user's Mother and Child Protection (MCP) card. They are
// copied into the app's private folder on the phone (other apps cannot see
// them), never uploaded, and removed by "Delete all my data".
// They are NOT part of "Save a copy" (the backup file holds text only).

import 'dart:io';

import 'package:path_provider/path_provider.dart';

class McpPhotoStore {
  /// Where the photos live. Replaced in tests.
  static Future<Directory> Function() folder = _defaultFolder;

  static Future<Directory> _defaultFolder() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}${Platform.pathSeparator}mcp_card');
  }

  // The folder holds a few small files, so plain (synchronous) file calls
  // are used: quick, and simple to test.

  /// Saved photos, oldest first.
  static Future<List<File>> list() async {
    final dir = await folder();
    if (!dir.existsSync()) return [];
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.jpg'))
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  /// Copies the picture at [sourcePath] into the private folder.
  static Future<File> add(String sourcePath, {DateTime? now}) async {
    final dir = await folder();
    dir.createSync(recursive: true);
    final stamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
    final target = '${dir.path}${Platform.pathSeparator}mcp_$stamp.jpg';
    return File(sourcePath).copySync(target);
  }

  static Future<void> delete(File photo) async {
    if (photo.existsSync()) photo.deleteSync();
  }

  static Future<void> deleteAll() async {
    final dir = await folder();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}