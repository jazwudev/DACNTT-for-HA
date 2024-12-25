import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt; // Thêm package speech_to_text

class StartSpeakingPage extends StatefulWidget {
  final List<String> sampleSentences; // Danh sách câu mẫu

  const StartSpeakingPage({super.key, required this.sampleSentences});

  @override
  _StartSpeakingPageState createState() => _StartSpeakingPageState();
}

class _StartSpeakingPageState extends State<StartSpeakingPage> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = '';
  int _currentSentenceIndex = 0;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // Hàm bắt đầu lắng nghe
  Future<void> _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() {
        _isListening = true;
        _spokenText = '';
        _feedback = '';
      });
      _speech.listen(onResult: (result) {
        setState(() {
          _spokenText = result.recognizedWords;
        });
      });
    } else {
      setState(() {
        _feedback = 'Speech recognition is not available.';
      });
    }
  }

  // Hàm dừng lắng nghe
  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
    _checkSentence(); // Kiểm tra câu sau khi dừng ghi âm
  }

  // Kiểm tra câu nói của người dùng so với câu mẫu
  void _checkSentence() {
    if (_spokenText.toLowerCase() == widget.sampleSentences[_currentSentenceIndex].toLowerCase()) {
      setState(() {
        _feedback = 'Correct! Next sentence...';
      });
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _currentSentenceIndex++;
          _feedback = '';
          if (_currentSentenceIndex >= widget.sampleSentences.length) {
            _feedback = 'You have completed all sentences!';
          }
        });
      });
    } else {
      setState(() {
        _feedback = 'Try again!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start Speaking Exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sentence ${_currentSentenceIndex + 1}:',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              widget.sampleSentences[_currentSentenceIndex],
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Text(
              'Your spoken sentence: $_spokenText',
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            _isListening
                ? ElevatedButton(
                    onPressed: _stopListening,
                    child: const Text('Stop Listening'),
                  )
                : ElevatedButton(
                    onPressed: _startListening,
                    child: const Text('Start Listening'),
                  ),
            const SizedBox(height: 20),
            Text(
              _feedback,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}
