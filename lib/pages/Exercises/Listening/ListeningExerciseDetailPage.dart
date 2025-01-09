// ignore: file_names
// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ListeningExerciseDetailPage extends StatefulWidget {
  final Map<String, dynamic> exercise;
  const ListeningExerciseDetailPage({required this.exercise, super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ListeningExerciseDetailPageState createState() => _ListeningExerciseDetailPageState();
}

class _ListeningExerciseDetailPageState extends State<ListeningExerciseDetailPage> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  final Map<int, String> _userAnswers = {};
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    if (kDebugMode) {
      print('Exercise data: ${widget.exercise}');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _toggleAudio() async {
    final audioUrl = widget.exercise['audioUrl']['url'];
    if (audioUrl is! String) {
      if (kDebugMode) {
        print('Error: audioUrl is not a string');
      }
      return;
    }
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(UrlSource(audioUrl));
    }
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _submitQuiz() {
    setState(() {
      _showResults = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> questionsList = [];
    if (widget.exercise['questions'] is String) {
      try {
        questionsList = jsonDecode(widget.exercise['questions']);
      } catch (e) {
        if (kDebugMode) {
          print('Error decoding questions: $e');
        }
      }
    } else if (widget.exercise['questions'] is List) {
      questionsList = widget.exercise['questions'];
    } else {
      if (kDebugMode) {
        print('Error: questions is not a valid format');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise['title'] ?? 'Listening Exercise'),
        actions: [
          IconButton(
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: _toggleAudio,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questionsList.length,
              itemBuilder: (context, questionIndex) {
                final question = questionsList[questionIndex];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${questionIndex + 1}: ${question['question']}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(
                          question['options'].length,
                          (optionIndex) => RadioListTile<String>(
                            title: Text(question['options'][optionIndex]),
                            value: question['options'][optionIndex],
                            groupValue: _userAnswers[questionIndex],
                            onChanged: _showResults ? null : (value) {
                              setState(() {
                                _userAnswers[questionIndex] = value!;
                              });
                            },
                            selected: true,
                            tileColor: _showResults
                                ? _getAnswerColor(
                                    question['options'][optionIndex],
                                    question['answer'],
                                    _userAnswers[questionIndex],
                                  )
                                : null,
                          ),
                        ),
                        if (_showResults) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Correct answer: ${question['answer']}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_showResults)
            Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.article, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Transcript',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      widget.exercise['transcript'] ?? 'No transcript available',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                            letterSpacing: 0.3,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _userAnswers.length == questionsList.length && !_showResults
                  ? _submitQuiz
                  : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(_showResults ? 'Quiz Completed' : 'Submit Answers'),
            ),
          ),
        ],
      ),
    );
  }

  Color? _getAnswerColor(String option, String correctAnswer, String? userAnswer) {
    if (option == correctAnswer) {
      return Colors.green.withOpacity(0.1);
    }
    if (option == userAnswer && userAnswer != correctAnswer) {
      return Colors.red.withOpacity(0.1);
    }
    return null;
  }
}