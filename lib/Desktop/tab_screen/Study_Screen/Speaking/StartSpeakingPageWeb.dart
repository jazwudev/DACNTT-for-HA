// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:my_project/Api/PersonalizedService.dart';

class StartSpeakingPageWeb extends StatefulWidget {
  final List<String> sampleSentences;
  final String? exerciseId;
  const StartSpeakingPageWeb(
      {super.key, required this.sampleSentences, this.exerciseId});

  @override
  // ignore: library_private_types_in_public_api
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

  final PersonalizedService _personalizedService = PersonalizedService();
  final Stopwatch _exerciseStopwatch = Stopwatch();
  final List<double> _sentenceAccuracies = [];
  String? userId;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _exerciseStopwatch.start();
    _loadUserId();
  }

  void _loadUserId() async {
    if (kIsWeb) {
      FlutterSecureStorage storage = const FlutterSecureStorage();
      String? id = await storage.read(key: 'userId');
      setState(() {
        userId = id;
      });
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      setState(() {
        userId = pref.getString('userId');
      });
    }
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

  Future<void> _checkSentence() async {
    if (_accuracy >= 75.0) {
      // Lưu lại độ chính xác của câu hiện tại
      _sentenceAccuracies.add(_accuracy);
      setState(() {
        _feedback = 'Great job! Moving to the next sentence...';
      });
      Future.delayed(const Duration(seconds: 2), () async {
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

        if (_feedback.startsWith('Congratulations')) {
          _exerciseStopwatch.stop();
          int durationInSeconds = _exerciseStopwatch.elapsed.inSeconds;
          double avgAccuracy = _sentenceAccuracies.reduce((a, b) => a + b) /
              _sentenceAccuracies.length;
          int score = avgAccuracy.round();

          try {
            await _personalizedService.addLearningHistory(
              userId: userId!,
              lessonType: "Speaking",
              lessonId: widget.exerciseId!,
              score: score,
              duration: durationInSeconds,
            );
            debugPrint('Learning history recorded for Speaking.');
          } catch (error) {
            debugPrint("Error recording learning history for Speaking: $error");
          }

          setState(() {
            _sentenceAccuracies.clear();
            _spokenText = '';
            _wordAccuracyList.clear();
            _accuracy = 0.0;
            _exerciseStopwatch.reset();
            _exerciseStopwatch.start();
          });
        }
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
    if (accuracyList.isEmpty) return 0.0;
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
      backgroundColor: const Color(0xfff2f4fa),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Start Speaking Exercise',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(FontAwesomeIcons.close,
                            color: Colors.black87),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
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
                              fontSize: 12,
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
                              fontSize: 12,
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
                                  color:
                                      _getWordColor(accuracy.matchPercentage),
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
                              fontSize: 12,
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
                      onPressed:
                          _isListening ? _stopListening : _startListening,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                            0xFF1c49ff), // Màu nền xanh giống giao diện Desktop
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      child: Text(
                        _isListening ? 'Stop Listening' : 'Start Listening',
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
