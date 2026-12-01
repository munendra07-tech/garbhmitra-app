import 'package:flutter/material.dart';

import '../data/content_translations.dart';
import '../l10n/app_localizations.dart';
import '../logic/read_aloud.dart';

/// A speaker button for the app bar. It reads the screen's key words aloud
/// with the phone's own voice (offline, no microphone, nothing recorded).
/// Press again to stop.
class ListenButton extends StatefulWidget {
  /// Builds the words to speak when the button is pressed, so they match
  /// what is on screen at that moment.
  final List<SpokenPart> Function(AppLocalizations t, String appLanguage)
  parts;

  const ListenButton({super.key, required this.parts});

  /// Makes the voice. Tests replace this with a fake.
  static SpeechEngine Function() engineFactory = PhoneSpeechEngine.new;

  /// Content written in English that has a translation is spoken in the
  /// app's language; anything else is spoken in English.
  static SpokenPart content(String english, String appLanguage) =>
      ContentTranslations.has(appLanguage, english)
      ? SpokenPart(ContentTranslations.text(appLanguage, english), appLanguage)
      : SpokenPart(english, 'en');

  @override
  State<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends State<ListenButton> {
  SpeechEngine? _speech;
  bool _speaking = false;

  @override
  void dispose() {
    if (_speaking) _speech?.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    final t = AppLocalizations.of(context);
    final speech = _speech ??= ListenButton.engineFactory();
    if (_speaking) {
      setState(() => _speaking = false);
      await speech.stop();
      return;
    }
    final appLanguage = Localizations.localeOf(context).languageCode;
    final messenger = ScaffoldMessenger.of(context);
    final chunks = ReadAloud.chunksByLanguage(widget.parts(t, appLanguage));
    setState(() => _speaking = true);
    for (final chunk in chunks) {
      if (!mounted || !_speaking) return;
      final ok = await speech.speak(
        chunk.text,
        ReadAloud.languageTag(chunk.language),
      );
      if (!ok) {
        if (mounted && _speaking) {
          messenger.showSnackBar(
            SnackBar(content: Text(t.readAloudUnavailable)),
          );
        }
        break;
      }
    }
    if (mounted) setState(() => _speaking = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: _speaking ? t.readAloudStop : t.readAloudStart,
      icon: Icon(_speaking ? Icons.stop_circle_outlined : Icons.volume_up),
      onPressed: _toggle,
    );
  }
}
