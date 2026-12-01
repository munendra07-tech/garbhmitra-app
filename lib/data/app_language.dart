// The language the user chose inside the app. Saved on the phone only.
//
// English is the default (owner decision, 11 Nov 2026): until she chooses,
// the app is in English, and on the very first start it asks once which
// language she wants (LanguageWelcomeScreen). "Same as the phone" is still
// offered; it is saved as 'phone' and follows the phone's language (a
// language the app does not have falls back to English).

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'translation_review.g.dart';

class AppLanguage {
  final String code;

  /// The language's own name, so people can find it without reading
  /// English. Never translated.
  final String nativeName;
  const AppLanguage(this.code, this.nativeName);
}

class AppLanguages {
  static const List<AppLanguage> all = [
    AppLanguage('en', 'English'),
    AppLanguage('te', 'తెలుగు'),
    AppLanguage('hi', 'हिन्दी'),
  ];

  /// The default until the user chooses.
  static const Locale defaultLocale = Locale('en');

  // Health wording (medical screen lines and medical content) counts as
  // reviewed only when a qualified health professional has signed off
  // every medical row of that language in the translation sheets
  // ("MEDICAL_REVIEWED: <name>, <date>"). The counts come from
  // translation_review.g.dart, made by
  //   python tool/translation_sheet.py tracker
  // so the app can never treat unreviewed health wording as approved.
  // Everyday screen text (buttons, forms, settings) is not affected.

  static const String _key = 'app_language_v1';
  static const String _phone = 'phone';

  /// The language in use; null means "follow the phone". MaterialApp
  /// listens to this.
  static final ValueNotifier<Locale?> current = ValueNotifier<Locale?>(
    defaultLocale,
  );

  /// True when no language has ever been chosen on this phone, so the app
  /// shows the language welcome screen at start-up. Set by [load].
  static bool needsChoice = false;

  static bool _known(String? code) => all.any((l) => l.code == code);

  /// Reads the saved choice into [current]. Nothing saved, or an unknown
  /// value, means English.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);
      needsChoice = code == null;
      if (code == _phone) {
        current.value = null;
      } else {
        current.value = _known(code) ? Locale(code!) : defaultLocale;
      }
    } catch (_) {
      current.value = defaultLocale;
    }
  }

  /// Saves [code] (null = the phone's language) and applies it at once.
  static Future<void> choose(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.setString(_key, _phone);
      current.value = null;
    } else if (_known(code)) {
      await prefs.setString(_key, code);
      current.value = Locale(code);
    } else {
      await prefs.setString(_key, defaultLocale.languageCode);
      current.value = defaultLocale;
    }
  }

  /// After "Delete all my data": back to English, and ask again next start.
  static void reset() {
    current.value = defaultLocale;
  }

  /// True if health wording in [languageCode] still waits for review.
  /// English is the source text: its drafts carry their own DRAFT notices.
  static bool medicalPending(String languageCode) =>
      (medicalReviewPendingCount[languageCode] ?? 0) > 0;
}
