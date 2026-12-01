import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/l10n/app_localizations.dart';
import 'package:garbhmitra/logic/reminder_text.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  test('uses fixed wording with the medicine name', () {
    expect(
      ReminderText.body(en, 'Sample medicine'),
      'Time to check your medicine list: Sample medicine. '
      'Follow your prescription.',
    );
    expect(ReminderText.title(en), 'Medicine reminder');
  });

  test('empty name still gives safe wording', () {
    expect(
      ReminderText.body(en, '   '),
      'Time to check your medicine list. Follow your prescription.',
    );
  });

  test('long names are shortened', () {
    final text = ReminderText.body(en, 'A' * 100);
    expect(text.contains('A' * 41), isFalse);
    expect(text.contains('...'), isTrue);
  });

  test('extra spaces and line breaks are cleaned', () {
    final text = ReminderText.body(en, 'Sample\n  medicine');
    expect(text.contains('Sample medicine'), isTrue);
  });

  // Checks every language the app ships, so a translation cannot slip in
  // dose or advice wording. (The word list is English; a reviewer must
  // also check each translation by hand.)
  test('wording never gives advice words, in any language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = lookupAppLocalizations(locale);
      final text = [
        ReminderText.title(t),
        ReminderText.body(t, 'Sample medicine'),
        ReminderText.body(t, ''),
      ].join(' ').toLowerCase();
      for (final word in ['take', 'dose', 'increase', 'skip', 'double']) {
        expect(text.contains(word), isFalse, reason: '$locale: "$word"');
      }
    }
  });
}
