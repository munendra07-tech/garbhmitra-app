// Indian mobile numbers for sign-in: 10 digits starting with 6, 7, 8 or 9.
// The country code +91 is shown on screen and added here, so the user
// types only their own 10 digits.

class IndianMobile {
  static const String countryCode = '+91';

  /// The 10 digits from what the user typed, or null if it is not a valid
  /// Indian mobile number. Spaces and dashes are ignored, and a leading
  /// +91, 91 or 0 is removed (people often paste numbers that way).
  static String? digits(String input) {
    var d = input.replaceAll(RegExp(r'[\s\-()]'), '');
    if (d.startsWith('+91')) {
      d = d.substring(3);
    } else if (d.length == 12 && d.startsWith('91')) {
      d = d.substring(2);
    } else if (d.length == 11 && d.startsWith('0')) {
      d = d.substring(1);
    }
    return RegExp(r'^[6-9]\d{9}$').hasMatch(d) ? d : null;
  }

  /// The full number for a sign-in service, for example +919876543210.
  static String? international(String input) {
    final d = digits(input);
    return d == null ? null : '$countryCode$d';
  }

  /// Easy-to-read form for the screen, for example +91 98765 43210.
  static String display(String tenDigits) =>
      '$countryCode ${tenDigits.substring(0, 5)} ${tenDigits.substring(5)}';
}
