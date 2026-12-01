// Facts about the app itself, used in problem reports.

class AppInfo {
  /// Must match `version:` in pubspec.yaml (a test checks this).
  static const String version = '1.0.0';

  /// Where problem reports and questions go: the project's own address
  /// (owner, 11 Nov 2026), not a personal one. Reports still open the
  /// phone's share screen, so she chooses how to send them; the message
  /// starts with this address.
  static const String feedbackEmail = 'garbhmitra.feedback@gmail.com';
}
