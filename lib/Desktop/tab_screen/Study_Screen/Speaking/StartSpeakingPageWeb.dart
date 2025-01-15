import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class StartSpeakingPageWeb extends StatefulWidget {
  final List<String> sampleSentences;

  const StartSpeakingPageWeb({super.key, required this.sampleSentences});

  @override
  _StartSpeakingPageWebState createState() => _StartSpeakingPageWebState();
}

class _StartSpeakingPageWebState extends State<StartSpeakingPageWeb> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = '';
  int _currentSentenceIndex = 0;
  String _feedback = '';
  double _accuracy = 0.0;
  List<WordAccuracy> _wordAccuracyList = [];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _startListening() async {
    try {
      bool available = await _speech.initialize(
        onError: (error) {
          debugPrint('SpeechToText Error: $error');
          setState(() {
            _feedback = 'Error initializing speech recognition.';
          });
        },
        onStatus: (status) {
          debugPrint('SpeechToText Status: $status');
        },
      );

      if (available) {
        setState(() {
          _isListening = true;
          _spokenText = '';
          _feedback = '';
          _wordAccuracyList.clear();
        });

        _speech.listen(
          onResult: (result) {
            setState(() {
              _spokenText = result.recognizedWords;
              _wordAccuracyList = _checkWordAccuracy(
                  _spokenText, widget.sampleSentences[_currentSentenceIndex]);
              _accuracy = _calculateOverallAccuracy(_wordAccuracyList);
            });
          },
          listenFor: const Duration(seconds: 10),
          pauseFor: const Duration(seconds: 5),
          localeId: 'en_US',
          cancelOnError: true,
          partialResults: true,
        );
      } else {
        setState(() {
          _feedback = 'Speech recognition is not available.';
        });
      }
    } catch (e) {
      debugPrint('Error starting listening: $e');
      setState(() {
        _feedback = 'An error occurred while starting speech recognition.';
      });
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
    _checkSentence();
  }

  void _checkSentence() {
    if (_accuracy >= 75.0) {
      setState(() {
        _feedback = 'Great job! Moving to the next sentence...';
      });
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          if (_currentSentenceIndex + 1 < widget.sampleSentences.length) {
            _currentSentenceIndex++;
            _feedback = '';
            _spokenText = '';
            _wordAccuracyList.clear();
            _accuracy = 0.0;
          } else {
            _feedback = 'Congratulations! You have completed all sentences!';
            _currentSentenceIndex = 0;
          }
        });
      });
    } else {
      setState(() {
        _feedback = 'Try again! Aim for at least 75% accuracy.';
      });
    }
  }

  List<WordAccuracy> _checkWordAccuracy(
      String spokenText, String sampleSentence) {
    List<String> spokenWords = spokenText.toLowerCase().split(' ');
    List<String> sampleWords = sampleSentence.toLowerCase().split(' ');

    List<WordAccuracy> accuracyList = [];
    for (var word in spokenWords) {
      double maxMatch = 0.0;
      String bestMatch = '';
      for (var sampleWord in sampleWords) {
        double match = _calculateMatchPercentage(word, sampleWord);
        if (match > maxMatch) {
          maxMatch = match;
          bestMatch = sampleWord;
        }
      }
      accuracyList.add(WordAccuracy(word, bestMatch, maxMatch));
    }
    return accuracyList;
  }

  double _calculateMatchPercentage(String word1, String word2) {
    int correctCharCount = 0;
    for (int i = 0; i < word1.length && i < word2.length; i++) {
      if (word1[i] == word2[i]) {
        correctCharCount++;
      }
    }
    return (correctCharCount / word2.length) * 100;
  }

  double _calculateOverallAccuracy(List<WordAccuracy> accuracyList) {
    int correctCount = 0;
    for (var accuracy in accuracyList) {
      if (accuracy.matchPercentage >= 80) {
        correctCount++;
      }
    }
    return (correctCount / accuracyList.length) * 100;
  }

  Color _getWordColor(double matchPercentage) {
    if (matchPercentage >= 80) {
      return Colors.green;
    } else if (matchPercentage >= 50) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Start Speaking Exercise',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Container(
          width: 800,
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  color: Colors.white,
                  elevation: 6,
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sentence ${_currentSentenceIndex + 1}:',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.sampleSentences[_currentSentenceIndex],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  color: Colors.white,
                  elevation: 6,
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your spoken sentence:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _wordAccuracyList.map((accuracy) {
                            return Text(
                              accuracy.spokenWord,
                              style: TextStyle(
                                color: _getWordColor(accuracy.matchPercentage),
                                fontSize: 14,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          'Accuracy: ${_accuracy.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: ElevatedButton(
                    onPressed: _isListening ? _stopListening : _startListening,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffe5e5e5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      _isListening ? 'Stop Listening' : 'Start Listening',
                      style: const TextStyle(
                        color: Color(0xffafafaf),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_feedback.isNotEmpty)
                  Center(
                    child: Text(
                      _feedback,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _feedback ==
                                'Great job! Moving to the next sentence...'
                            ? Colors.green
                            : Colors.red,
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

class WordAccuracy {
  final String spokenWord;
  final String matchedWord;
  final double matchPercentage;

  WordAccuracy(this.spokenWord, this.matchedWord, this.matchPercentage);
}
