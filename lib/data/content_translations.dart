// Translations of content text (see content_catalog.dart), looked up by the
// English text itself. Anything not found shows in English, so a missing
// or out-of-date translation is never shown wrongly.
//
// Two kinds of map per language, made by
//   python tool/translation_sheet.py content-import te   (or hi)
// - content_<code>.g.dart: everyday content (food names, meal ideas,
//   hospital bag items, titles), from content_<language>.csv;
// - medical_content_<code>.g.dart: health content (Learn points, food
//   safety notes, warning messages, week text), from
//   medical_content_<language>.csv, PENDING qualified review until a
//   qualified health professional signs it off (see AppLanguages).
// Do not edit the .g.dart files by hand.

import 'package:flutter/widgets.dart';

import 'content_hi.g.dart';
import 'content_te.g.dart';
import 'medical_content_hi.g.dart';
import 'medical_content_te.g.dart';

class ContentTranslations {
  static const Map<String, Map<String, String>> _byLanguage = {
    'te': {...contentTe, ...medicalContentTe},
    'hi': {...contentHi, ...medicalContentHi},
  };

  /// [english] in [languageCode], or [english] itself if there is none.
  static String text(String languageCode, String english) =>
      _byLanguage[languageCode]?[english.trim()] ?? english;

  /// True if [english] has a translation in [languageCode].
  static bool has(String languageCode, String english) =>
      _byLanguage[languageCode]?.containsKey(english.trim()) ?? false;

  static Map<String, String> table(String languageCode) =>
      _byLanguage[languageCode] ?? const {};
}

/// Shortcut for screens: the content text in the app's current language.
String contentText(BuildContext context, String english) =>
    ContentTranslations.text(
      Localizations.localeOf(context).languageCode,
      english,
    );
