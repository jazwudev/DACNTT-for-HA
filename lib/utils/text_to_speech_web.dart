// lib/utils/text_to_speech_web.dart
import 'dart:js' as js;

void speakAnswerWeb(String text) {
  if (js.context.hasProperty('speechSynthesis')) {
    js.context.callMethod('eval', [
      '''
      function speakText(text) {
        if ('speechSynthesis' in window) {
          const utterance = new SpeechSynthesisUtterance(text);
          utterance.lang = 'en-US';
          utterance.rate = 0.8;
          window.speechSynthesis.speak(utterance);
        }
      }
      speakText(`$text`);
    '''
    ]);
  }
}
