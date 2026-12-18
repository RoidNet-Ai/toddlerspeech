import 'package:flutter_tts/flutter_tts.dart';

/// Device text-to-speech for first words: parents hear the word said
/// clearly in Arabic or English before they say it to their child.
/// Uses the phone's built-in voice, so it works offline and adds no
/// account, tracking, or download.
class WordSpeaker {
  WordSpeaker._();
  static final FlutterTts _tts = FlutterTts();
  static String _language = '';

  static Future<void> speak(String text, String languageCode) async {
    final language = languageCode == 'ar' ? 'ar' : 'en-US';
    try {
      if (_language != language) {
        await _tts.setLanguage(language);
        await _tts.setSpeechRate(0.42);
        await _tts.setPitch(1.05);
        _language = language;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // No voice installed for this language: stay silent, never crash.
    }
  }
}
