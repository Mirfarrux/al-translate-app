import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  // til mapping (kerakli tillarni qo‘shib borsangiz bo‘ladi)
  final Map<String, String> _langCodes = {
    "English": "en-US",
    "Uzbek": "uz-UZ",
    "Russian": "ru-RU",
    "Turkish": "tr-TR",
    "German": "de-DE",
  };

  Future<void> speak(String text, String toLang) async {
    if (text.trim().isEmpty) return;

    // mappingdan kod olish
    final langCode = _langCodes[toLang] ?? "en-US";

    await _tts.setLanguage(langCode);
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.9);
    await _tts.setVolume(1.0);

    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
