// Sign-in with a one-time code sent by SMS.
//
// The screens talk only to [AuthService], so a real service (for example
// Supabase phone sign-in) can replace [PreviewAuthService] later without
// changing the screens. Until the real service is checked (privacy, cost,
// SMS provider, DPDP Act), only the preview exists: it sends nothing,
// saves nothing and never contacts the internet.

enum CodeCheck {
  /// The code was right.
  ok,

  /// The code did not match (or has expired).
  wrongCode,

  /// Something else went wrong, for example no internet.
  failed,
}

abstract class AuthService {
  /// True while sign-in is not switched on; screens then show a notice.
  bool get isPreview;

  /// How long the user must wait before asking for a new code.
  Duration get resendWait;

  /// Asks for a code to be sent to [phone] (+91XXXXXXXXXX).
  /// Returns false if it could not be sent.
  Future<bool> sendCode(String phone);

  /// Checks the 6-digit [code] the user typed for [phone].
  Future<CodeCheck> checkCode(String phone, String code);
}

/// Shows the screens without a backend. Any 6 digits are accepted, except
/// 000000, which acts as a wrong code so the error message can be seen.
class PreviewAuthService implements AuthService {
  const PreviewAuthService();

  static const String wrongCodeForPreview = '000000';

  @override
  bool get isPreview => true;

  @override
  Duration get resendWait => const Duration(seconds: 60);

  @override
  Future<bool> sendCode(String phone) async => true;

  @override
  Future<CodeCheck> checkCode(String phone, String code) async =>
      code == wrongCodeForPreview ? CodeCheck.wrongCode : CodeCheck.ok;
}
