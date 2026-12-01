// Read aloud: speaks screen text with the phone's own text-to-speech
// engine (free, works offline once the phone's voice is installed).
// Helps users who find reading hard (CLAUDE.md sections 2 and 9).

import 'package:flutter_tts/flutter_tts.dart';

/// Speaks text. Replaced by a fake in tests.
abstract class SpeechEngine {
  /// Speaks [text] and returns when it has finished (or was stopped).
  /// Returns false if the phone could not speak it.
  Future<bool> speak(String text, String languageTag);
  Future<void> stop();
}

class PhoneSpeechEngine implements SpeechEngine {
  FlutterTts? _tts;
  String? _language;

  Future<FlutterTts> _ready(String languageTag) async {
    final tts = _tts ??= FlutterTts();
    if (_language != languageTag) {
      await tts.awaitSpeakCompletion(true);
      // A slightly slower pace is easier to follow.
      await tts.setSpeechRate(0.45);
      await tts.setLanguage(languageTag);
      _language = languageTag;
    }
    return tts;
  }

  @override
  Future<bool> speak(String text, String languageTag) async {
    try {
      final tts = await _ready(languageTag);
      final result = await tts.speak(text);
      return result == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// A piece of text and the language it is written in (for example 'en').
class SpokenPart {
  final String text;
  final String language;
  const SpokenPart(this.text, this.language);
}

class ReadAloud {
  /// Groups neighbouring parts of the same language, then splits each group
  /// with [chunks], so every request is spoken by the right voice.
  static List<SpokenPart> chunksByLanguage(List<SpokenPart> parts) {
    final out = <SpokenPart>[];
    var group = <String>[];
    String? lang;
    void flush() {
      final current = lang;
      if (current == null) return;
      for (final c in chunks(group)) {
        out.add(SpokenPart(c, current));
      }
      group = <String>[];
    }

    for (final p in parts) {
      if (p.language != lang) {
        flush();
        lang = p.language;
      }
      group.add(p.text);
    }
    flush();
    return out;
  }

  /// Indian English and Indian languages: use the "-IN" voice when the
  /// phone has one (for example en-IN, hi-IN).
  static String languageTag(String languageCode) => '$languageCode-IN';

  /// Splits long text into parts the speech engine accepts (Android limits
  /// one request to about 4000 characters). Splits only between parts.
  static List<String> chunks(List<String> parts, {int maxLength = 3000}) {
    final out = <String>[];
    var current = StringBuffer();
    for (final p in parts) {
      final piece = p.trim();
      if (piece.isEmpty) continue;
      if (current.isNotEmpty && current.length + piece.length + 1 > maxLength) {
        out.add(current.toString());
        current = StringBuffer();
      }
      if (current.isNotEmpty) current.write('\n');
      current.write(piece);
    }
    if (current.isNotEmpty) out.add(current.toString());
    return out;
  }
}
