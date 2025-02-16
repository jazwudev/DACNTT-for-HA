import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ListeningExerciseDetailPage extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final bool isTest;
  final Function(int)? onTestCompleted;

  const ListeningExerciseDetailPage({
    super.key,
    required this.exercise,
    required this.isTest,
    this.onTestCompleted,
  });

  @override
  State<ListeningExerciseDetailPage> createState() =>
      _ListeningExerciseDetailPageState();
}

class _ListeningExerciseDetailPageState
    extends State<ListeningExerciseDetailPage> {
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
      if (kDebugMode) {
        print("Error playing audio: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.exercise["title"] ?? "Listening Exercise",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Color(0xFFfdfdfd),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.exercise["audio_url"] != null)
              _buildAudioSection(widget.exercise["audio_url"]!),
            if (widget.exercise["transcript"] != null)
              _buildTranscriptSection(widget.exercise["transcript"]!),
            if (widget.exercise["exercises"] != null)
              _buildExercisesSections(widget.exercise["exercises"]!),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _checkAnswers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xffe5e5e5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Kiểm tra",
                  style: TextStyle(
                    color: Color(0xffafafaf),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioSection(String audioUrl) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Audio",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: FaIcon(
                _isPlaying
                    ? FontAwesomeIcons.volumeHigh
                    : FontAwesomeIcons.volumeXmark,
                size: 24,
              ),
              onPressed: () => _playAudio(audioUrl),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTranscriptSection(String transcript) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          transcript,
          style: const TextStyle(fontSize: 14, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildExercisesSections(Map<String, dynamic> exercises) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (exercises["gap_fill"] != null)
          _buildGapFillExercise(exercises["gap_fill"]),
        if (exercises["matching"] != null)
          _buildMatchingExercise(exercises["matching"]),
        if (exercises["true_or_false"] != null)
          _buildTrueOrFalseExercise(exercises["true_or_false"]),
        if (exercises["discussion"] != null)
          _buildDiscussionExercise(exercises["discussion"]),
      ],
    );
  }

  Widget _buildGapFillExercise(Map<String, dynamic> gapFill) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gap Fill Exercise",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              gapFill["instructions"] ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ...gapFill["questions"].asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${index + 1}. $question"),
                    TextField(
                      autofillHints: null,
                      decoration: const InputDecoration(
                        hintText: "Điền vào chỗ trống",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          userAnswers[question] = value;
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingExercise(Map<String, dynamic> matching) {
    final List<dynamic> questions = matching["questions"] ?? [];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Matching Exercise",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              matching["instructions"] ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ...questions.map((question) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question,
                      style: const TextStyle(fontSize: 14),
                    ),
                    TextField(
                      autofillHints: null,
                      decoration: const InputDecoration(
                        hintText: "Ghép",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() {
                          userAnswers[question] = value;
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTrueOrFalseExercise(Map<String, dynamic> trueOrFalse) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "True or False Exercise",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              trueOrFalse["instructions"] ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ...trueOrFalse["questions"].asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${index + 1}. $question"),
                    Row(
                      children: [
                        Radio<String>(
                          value: "True",
                          groupValue: userAnswers[question],
                          onChanged: (value) {
                            setState(() {
                              userAnswers[question] = value;
                            });
                          },
                        ),
                        const Text("Đúng"),
                        Radio<String>(
                          value: "False",
                          groupValue: userAnswers[question],
                          onChanged: (value) {
                            setState(() {
                              userAnswers[question] = value;
                            });
                          },
                        ),
                        const Text("Sai"),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscussionExercise(Map<String, dynamic> discussion) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Discussion Exercise",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...discussion["questions"].map((question) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextField(
                  autofillHints: null,
                  decoration: InputDecoration(
                    hintText: question,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      userAnswers[question] = value;
                    });
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _checkAnswers() {
    final Map<String, dynamic>? correctAnswers = widget.exercise["answers"];
    if (correctAnswers != null) {
      int totalCorrect = 0;
      int totalQuestions = 0;

      if (correctAnswers["gap_fill"] != null) {
        final List<dynamic> gapFillCorrectAnswers = correctAnswers["gap_fill"];
        final List<dynamic> gapFillQuestions =
            widget.exercise["exercises"]["gap_fill"]["questions"];

        for (int i = 0; i < gapFillQuestions.length; i++) {
          final userAnswer = userAnswers[gapFillQuestions[i]];
          final correctAnswer = gapFillCorrectAnswers[i];

          if (userAnswer != null &&
              userAnswer.toLowerCase().trim() ==
                  correctAnswer.toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      if (correctAnswers["matching"] != null) {
        final List<dynamic> matchingCorrectAnswers = correctAnswers["matching"];
        final List<dynamic> matchingQuestions =
            widget.exercise["exercises"]["matching"]["questions"];

        for (int i = 0; i < matchingQuestions.length; i++) {
          final userAnswer = userAnswers[matchingQuestions[i]];
          final correctAnswer = matchingCorrectAnswers[i];

          if (userAnswer != null &&
              userAnswer.toLowerCase().trim() ==
                  correctAnswer.toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      if (correctAnswers["true_or_false"] != null) {
        final List<dynamic> trueOrFalseCorrectAnswers =
            correctAnswers["true_or_false"];
        final List<dynamic> trueOrFalseQuestions =
            widget.exercise["exercises"]["true_or_false"]["questions"];

        for (int i = 0; i < trueOrFalseQuestions.length; i++) {
          final userAnswer = userAnswers[trueOrFalseQuestions[i]];
          final correctAnswer = trueOrFalseCorrectAnswers[i];

          if (userAnswer != null && userAnswer == correctAnswer) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Điểm của bạn: $totalCorrect / $totalQuestions",
            style: const TextStyle(fontSize: 16),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      if (widget.isTest && widget.onTestCompleted != null) {
        widget.onTestCompleted!(totalCorrect);
      }

      Navigator.pop(context, totalCorrect);
    }
  }
}
