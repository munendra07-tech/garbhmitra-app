// Opens the phone's dialler and share sheet. The app never places a call
// by itself (no call permission): the dialler opens with the number filled
// in and the user presses call. Replaced by fakes in tests.

import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneActions {
  /// Opens the dialler with [number]. Returns false if it could not.
  static Future<bool> Function(String number) dial = _dial;

  /// Opens the share sheet (WhatsApp, SMS, ...) with [text].
  static Future<bool> Function(String text) share = _share;

  /// Opens [url] in the phone's browser (the app itself never goes online).
  static Future<bool> Function(String url) openUrl = _openUrl;

  static Future<bool> _openUrl(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _dial(String number) async {
    try {
      return await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _share(String text) async {
    try {
      final r = await SharePlus.instance.share(ShareParams(text: text));
      return r.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
