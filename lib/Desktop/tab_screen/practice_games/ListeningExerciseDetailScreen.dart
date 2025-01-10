// ignore_for_file: avoid_print

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class ListeningExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const ListeningExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ListeningExerciseDetailScreen> createState() => _ListeningExerciseDetailScreenState();
}

class _ListeningExerciseDetailScreenState extends State<ListeningExerciseDetailScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Map<String, dynamic> userAnswers = {};

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio(String url) async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(UrlSource(url));
      }
      setState(() {
        _isPlaying = !_isPlaying;
      });
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise["id"] ?? "Listening Exercise"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: widget.exercise["id"] ?? "No Title",
              subtitle: "Level: ${widget.exercise["level"] ?? "N/A"}",
            ),

            if (widget.exercise["audiolr1"] != null)
              _buildAudioSection(widget.exercise["audiolr1"]),

            if (widget.exercise["transcript"] != null)
              _buildSection(
                title: "Transcript",
                content: widget.exercise["transcript"],
              ),

            if (widget.exercise["exercises"] != null)
              _buildExercisesSection(widget.exercise["exercises"]),

            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _checkAnswers,
                child: const Text("Submit Answers"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, String? subtitle, String? content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              subtitle,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        if (content != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              content,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAudioSection(String audioUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Audio",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () => _playAudio(audioUrl),
          child: Text(_isPlaying ? "Pause Audio" : "Play Audio"),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildExercisesSection(Map<String, dynamic> exercises) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Exercises",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (exercises["Check your understanding: true or false"] != null)
          _buildTrueFalseExercise(
            "True/False Questions",
            exercises["Check your understanding: true or false"],
          ),
        if (exercises["Check your vocabulary: gap fill"] != null)
          _buildGapFillParagraph(exercises["Check your vocabulary: gap fill"]),
        if (exercises["Check your vocabulary: gap fill"] != null)
          _buildGapFillExercise(
            "Gap Fill Exercise",
            exercises["Check your vocabulary: gap fill"],
          ),
      ],
    );
  }

  Widget _buildGapFillParagraph(String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Paragraph",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildGapFillExercise(String title, String content) {
    final questions = _parseGapFillQuestions(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...questions.map((question) {
          final parts = question["question"].split('_______________');
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(parts[0]),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: "Enter your answer here",
                    ),
                    onChanged: (value) {
                      setState(() {
                        userAnswers[question["question"]] = value;
                      });
                    },
                  ),
                  if (parts.length > 1) Text(parts[1]),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  List<Map<String, dynamic>> _parseGapFillQuestions(String content) {
    final parts = content.split('_______________');

    final List<Map<String, dynamic>> parsedQuestions = [];
    for (int i = 0; i < parts.length - 1; i++) {
      final questionPart = parts[i].trim();

      final regex = RegExp(r'\d+\.\s*(.+)');
      final match = regex.firstMatch(questionPart);

      if (match != null && match.groupCount >= 1) {
        final questionText = match.group(1)?.trim();
        if (questionText != null && questionText.isNotEmpty) {
          parsedQuestions.add({
            "question": questionText,
          });
        }
      }
    }

    return parsedQuestions;
  }

  Widget _buildTrueFalseExercise(String title, String content) {
    final questions = _parseTrueFalseQuestions(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...questions.map((question) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(question["question"]),
                  Row(
                    children: [
                      Radio(
                        value: true,
                        groupValue: userAnswers[question["question"]],
                        onChanged: (value) {
                          setState(() {
                            userAnswers[question["question"]] = value;
                          });
                        },
                      ),
                      const Text("True"),
                      const SizedBox(width: 16),
                      Radio(
                        value: false,
                        groupValue: userAnswers[question["question"]],
                        onChanged: (value) {
                          setState(() {
                            userAnswers[question["question"]] = value;
                          });
                        },
                      ),
                      const Text("False"),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  List<Map<String, dynamic>> _parseTrueFalseQuestions(String content) {
    final regex = RegExp(r'\d+\.\s*([^\.]+)\.\s*True\s*False');
    final matches = regex.allMatches(content);

    final List<Map<String, dynamic>> parsedQuestions = [];
    for (var match in matches) {
      if (match.groupCount >= 1) {
        final question = match.group(1)?.trim();
        if (question != null && question.isNotEmpty) {
          parsedQuestions.add({
            "question": question,
            "options": ["True", "False"],
          });
        }
      }
    }

    return parsedQuestions;
  }

  void _checkAnswers() {
    final correctAnswers = widget.exercise["answers"];
    if (correctAnswers != null) {
      int totalCorrect = 0;
      int totalQuestions = 0;

      // True/False Questions Scoring
      if (correctAnswers["Check your understanding: true or false"] != null) {
        final trueFalseAnswers = _parseTrueFalseAnswers(
          correctAnswers["Check your understanding: true or false"]
        );
        final trueFalseQuestions = _parseTrueFalseQuestions(
          widget.exercise["exercises"]["Check your understanding: true or false"]
        );

        for (var question in trueFalseQuestions) {
          final questionText = question["question"];
          final userAnswer = userAnswers[questionText];
          final correctAnswer = trueFalseAnswers[questionText];

          if (userAnswer != null && userAnswer == correctAnswer) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      // Gap Fill Questions Scoring
      if (correctAnswers["Check your vocabulary: gap fill"] != null) {
        final gapFillAnswers = _parseGapFillAnswers(
          correctAnswers["Check your vocabulary: gap fill"]
        );
        final gapFillQuestions = _parseGapFillQuestions(
          widget.exercise["exercises"]["Check your vocabulary: gap fill"]
        );

        for (var question in gapFillQuestions) {
          final questionText = question["question"];
          final userAnswer = userAnswers[questionText];
          final correctAnswer = gapFillAnswers[questionText];

          if (userAnswer != null && 
              userAnswer.toLowerCase().trim() == correctAnswer?.toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      // Display Score
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Your score: $totalCorrect / $totalQuestions", 
            style: const TextStyle(fontSize: 16)
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Map<String, bool> _parseTrueFalseAnswers(String answersText) {
    final Map<String, bool> answers = {};
    final lines = answersText.split('\n');
    
    for (var line in lines) {
      line = line.trim();
      if (line.startsWith(RegExp(r'\d+\.'))) {
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          final questionNumber = parts[0].replaceAll('.', '');
          final answerText = parts[1].toLowerCase();
          answers['$questionNumber. ${_extractQuestionText(line)}'] = 
              answerText == 'true';
        }
      }
    }
    print("answers: $answers");
    return answers;
  }

  Map<String, String> _parseGapFillAnswers(String answersText) {
    final Map<String, String> answers = {};
    final lines = answersText.split('\n');
    
    for (var line in lines) {
      line = line.trim();
      if (line.startsWith(RegExp(r'\d+\.'))) {
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          final questionNumber = parts[0].replaceAll('.', '');
          final answer = parts.sublist(1).join(' ').trim();
          answers['$questionNumber. ${_extractQuestionText(line)}'] = answer;
        }
      }
    }
    return answers;
  }

  String _extractQuestionText(String line) {
    final regex = RegExp(r'\d+\.\s*(.+)');
    final match = regex.firstMatch(line);
    return match?.group(1)?.split(RegExp(r'\s+True\s+False|\s+with a word from the box'))[0].trim() ?? '';
  }
}