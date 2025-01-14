import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class ListeningExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final bool isTest;
  final Function(int)? onTestCompleted; // Callback để trả về kết quả

  const ListeningExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.isTest,
    this.onTestCompleted, // Thêm callback
  });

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
            ),

            if (widget.exercise["audio_url"] != null)
              _buildAudioSection(widget.exercise["audio_url"]!),

            if (widget.exercise["exercises"] != null)
              _buildExercisesSection(widget.exercise["exercises"]!),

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
        if (exercises["gap_fill"] != null)
          _buildGapFillExercise(
            "Gap Fill Exercise",
            exercises["gap_fill"]!,
          ),
        if (exercises["multiple_choice"] != null)
          _buildMultipleChoiceExercise(
            "Multiple Choice Exercise",
            exercises["multiple_choice"]!,
          ),
        if (exercises["preparation"] != null)
          _buildPreparationExercise(
            "Preparation Exercise",
            exercises["preparation"]!,
          ),
      ],
    );
  }

  Widget _buildGapFillExercise(String title, Map<String, dynamic> exercise) {
    final List<String> questions = List<String>.from(exercise["questions"] ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          exercise["instructions"] ?? "No instructions",
          style: const TextStyle(fontSize: 16),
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
                  Text(question),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: "Enter your answer here",
                    ),
                    onChanged: (value) {
                      setState(() {
                        userAnswers[question] = value;
                      });
                    },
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

  Widget _buildMultipleChoiceExercise(String title, Map<String, dynamic> exercise) {
    final List<String> questions = List<String>.from(exercise["questions"] ?? []);
    final List<String> options = List<String>.from(exercise["options"] ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          exercise["instructions"] ?? "No instructions",
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (options != null)
          ...questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${index + 1}. $question"),
                    ...options.map((option) {
                      return RadioListTile<String>(
                        title: Text(option),
                        value: option,
                        groupValue: userAnswers[question],
                        onChanged: (value) {
                          setState(() {
                            userAnswers[question] = value;
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPreparationExercise(String title, Map<String, dynamic> exercise) {
    final List<String> questions = List<String>.from(exercise["questions"] ?? []);
    final Map<String, String> definitions = Map<String, String>.from(exercise["definitions"] ?? {});

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          exercise["instructions"] ?? "No instructions",
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (definitions != null)
          ...questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${index + 1}. $question"),
                    DropdownButton<String>(
                      value: userAnswers[question],
                      onChanged: (value) {
                        setState(() {
                          userAnswers[question] = value;
                        });
                      },
                      items: definitions.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text("${entry.key}: ${entry.value}"),
                        );
                      }).toList(),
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

  void _checkAnswers() {
    final Map<String, dynamic>? correctAnswers = widget.exercise["answers"];
    if (correctAnswers != null) {
      int totalCorrect = 0;
      int totalQuestions = 0;

      // Gap Fill Questions Scoring
      if (correctAnswers["gap_fill"] != null) {
        final List<String> gapFillAnswers = List<String>.from(correctAnswers["gap_fill"]);
        final List<String> gapFillQuestions = List<String>.from(widget.exercise["exercises"]?["gap_fill"]?["questions"] ?? []);

        if (gapFillQuestions != null) {
          for (var i = 0; i < gapFillQuestions.length; i++) {
            final question = gapFillQuestions[i];
            final userAnswer = userAnswers[question];
            final correctAnswer = gapFillAnswers[i];

            if (userAnswer != null && userAnswer.toLowerCase().trim() == correctAnswer.toLowerCase().trim()) {
              totalCorrect++;
            }
            totalQuestions++;
          }
        }
      }

      // Multiple Choice Questions Scoring
      if (correctAnswers["multiple_choice"] != null) {
        final List<String> multipleChoiceAnswers = List<String>.from(correctAnswers["multiple_choice"]);
        final List<String> multipleChoiceQuestions = List<String>.from(widget.exercise["exercises"]?["multiple_choice"]?["questions"] ?? []);

        if (multipleChoiceQuestions != null) {
          for (var i = 0; i < multipleChoiceQuestions.length; i++) {
            final question = multipleChoiceQuestions[i];
            final userAnswer = userAnswers[question];
            final correctAnswer = multipleChoiceAnswers[i];

            if (userAnswer != null && userAnswer == correctAnswer) {
              totalCorrect++;
            }
            totalQuestions++;
          }
        }
      }

      // Preparation Questions Scoring
      if (correctAnswers["preparation"] != null) {
        final List<String> preparationAnswers = List<String>.from(correctAnswers["preparation"]);
        final List<String> preparationQuestions = List<String>.from(widget.exercise["exercises"]?["preparation"]?["questions"] ?? []);

        if (preparationQuestions != null) {
          for (var i = 0; i < preparationQuestions.length; i++) {
            final question = preparationQuestions[i];
            final userAnswer = userAnswers[question];
            final correctAnswer = preparationAnswers[i];

            if (userAnswer != null && userAnswer == correctAnswer) {
              totalCorrect++;
            }
            totalQuestions++;
          }
        }
      }

      // Display Score
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Your score: $totalCorrect / $totalQuestions",
            style: const TextStyle(fontSize: 16),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      // Nếu là bài test, gọi callback để trả về kết quả
      if (widget.isTest && widget.onTestCompleted != null) {
        widget.onTestCompleted!(totalCorrect);
      }

      // Trả về kết quả để TestScreen có thể tiếp tục
      Navigator.pop(context, totalCorrect);
    }
  }
}