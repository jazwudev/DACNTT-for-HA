import 'package:flutter/material.dart';
import 'package:my_project/Api/ChatbotService.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SimulatedConversationPage extends StatefulWidget {
  const SimulatedConversationPage({super.key});

  @override
  _SimulatedConversationPageState createState() =>
      _SimulatedConversationPageState();
}

class _SimulatedConversationPageState extends State<SimulatedConversationPage> {
  bool _isLoading = false;

  final FlutterTts _flutterTts = FlutterTts();

  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _recognizedText = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.2);
    await _flutterTts.setVolume(1.0);
    await _flutterTts
        .setVoice({"name": "en-us-x-sfg#male_1-local", "locale": "en-US"});
  }

  bool _hasProcessed = false;

  Future<void> _startListening() async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
          if (!_hasProcessed) {
            _hasProcessed = true;
            _processVoiceInput(_recognizedText);
          }
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
      },
    );
    if (available) {
      setState(() {
        _isListening = true;
        _recognizedText = '';
        _hasProcessed = false;
      });
      _speech.listen(
        onResult: (result) {
          setState(() {
            _recognizedText = result.recognizedWords;
          });
        },
      );
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
    if (!_hasProcessed) {
      _hasProcessed = true;
      _processVoiceInput(_recognizedText);
    }
  }

  Future<void> _processVoiceInput(String message) async {
    if (message.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final detectedLanguage = _detectLanguage(message);

    try {
      final response = await ChatbotService.sendMessage(
        message: message,
        preferredLanguage: detectedLanguage,
        context: {},
      );

      String botResponse = response['response'] ?? '';
      setState(() {
        _isLoading = false;
      });
      // Phát âm phản hồi của bot
      await _flutterTts.speak(botResponse);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      await _flutterTts.speak('An error occurred. Please try again.');
    }
  }

  /// Hàm phát hiện ngôn ngữ dựa trên regex
  String _detectLanguage(String message) {
    final vietnamese = RegExp(
        r'[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹđ]',
        caseSensitive: false);
    if (vietnamese.hasMatch(message)) return 'vi';

    final spanish = RegExp(r'[ñáéíóúü]', caseSensitive: false);
    if (spanish.hasMatch(message)) return 'es';

    final french = RegExp(r'[àâçéèêëîïôùûüÿ]', caseSensitive: false);
    if (french.hasMatch(message)) return 'fr';

    final german = RegExp(r'[äöüß]', caseSensitive: false);
    if (german.hasMatch(message)) return 'de';

    final russian = RegExp(r'[а-яё]', caseSensitive: false);
    if (russian.hasMatch(message)) return 'ru';

    final arabic = RegExp(r'[\u0600-\u06FF]', caseSensitive: false);
    if (arabic.hasMatch(message)) return 'ar';

    final korean = RegExp(r'[\uAC00-\uD7AF]', caseSensitive: false);
    if (korean.hasMatch(message)) return 'ko';

    final japanese =
        RegExp(r'[\u3040-\u30ff\u31f0-\u31ff]', caseSensitive: false);
    if (japanese.hasMatch(message)) return 'ja';

    final chinese = RegExp(r'[\u4e00-\u9fff]', caseSensitive: false);
    if (chinese.hasMatch(message)) return 'zh';

    final turkish = RegExp(r'[ğüşıöç]', caseSensitive: false);
    if (turkish.hasMatch(message)) return 'tr';

    return 'en';
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Sử dụng gradient background cho toàn màn hình
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueGrey.shade50, Colors.blueGrey.shade100],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Simulated Voice Conversation",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                _isLoading
                    ? const CircularProgressIndicator()
                    : Text(
                        _isListening ? "Listening..." : "Tap the mic to speak",
                        style: const TextStyle(
                            fontSize: 18, color: Colors.black54),
                      ),
                const SizedBox(height: 48),
                GestureDetector(
                  onLongPressStart: (_) => _startListening(),
                  onLongPressEnd: (_) => _stopListening(),
                  child: FloatingActionButton(
                    onPressed: null,
                    backgroundColor: Colors.blueAccent,
                    elevation: 6,
                    child: Icon(
                      _isListening ? Icons.mic_off : Icons.mic,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
