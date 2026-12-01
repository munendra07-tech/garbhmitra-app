import 'dart:async';
import 'dart:io';

import 'package:garbhmitra/data/mcp_photos.dart';
import 'package:garbhmitra/logic/phone_actions.dart';

/// Runs before every test file: keeps tests away from the real phone.
/// MCP photos go to a temporary folder; dialling and sharing are recorded
/// instead of opening other apps.
final List<String> dialled = [];
final List<String> shared = [];
final List<String> opened = [];

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final temp = Directory.systemTemp.createTempSync('garbhmitra_test_');
  McpPhotoStore.folder = () async =>
      Directory('${temp.path}${Platform.pathSeparator}mcp_card');
  PhoneActions.dial = (n) async {
    dialled.add(n);
    return true;
  };
  PhoneActions.openUrl = (u) async {
    opened.add(u);
    return true;
  };
  PhoneActions.share = (t) async {
    shared.add(t);
    return true;
  };
  await testMain();
}
