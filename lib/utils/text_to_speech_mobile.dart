// lib/utils/text_to_speech_mobile.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

final FlutterTts flutterTts = FlutterTts();

void speakAnswerMobile(String text) async {
  bool isAvailable = await flutterTts.isLanguageAvailable("en-US");
  if (isAvailable) {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.8);

    await flutterTts.stop();

    await flutterTts.speak(text);
  } else {
    if (kDebugMode) {
      print("Text-to-Speech không được hỗ trợ trên thiết bị này.");
    }
  }
}
