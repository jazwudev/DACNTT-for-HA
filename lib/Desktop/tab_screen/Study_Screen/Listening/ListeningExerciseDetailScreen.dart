import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
  State<ListeningExerciseDetailScreen> createState() =>
      _ListeningExerciseDetailScreenState();
}

class _ListeningExerciseDetailScreenState
    extends State<ListeningExerciseDetailScreen> {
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.exercise["id"] ?? "Listening Exercise",
          style: const TextStyle(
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
        child: SizedBox(
          width: 800, // Giới hạn chiều rộng
          child: SingleChildScrollView(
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffe5e5e5),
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
        ),
      ),
    );
  }

  Widget _buildSection(
      {required String title, String? subtitle, String? content}) {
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Audio",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        IconButton(
          icon: FaIcon(
            _isPlaying
                ? FontAwesomeIcons.volumeHigh
                : FontAwesomeIcons.volumeXmark,
            size: 30,
          ),
          onPressed: () => _playAudio(audioUrl),
        ),
      ],
    );
  }

  Widget _buildExercisesSection(Map<String, dynamic> exercises) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (exercises["gap_fill"] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _buildGapFillExercise(
              "Gap Fill Exercise",
              exercises["gap_fill"]!,
            ),
          ),
        if (exercises["multiple_choice"] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _buildMultipleChoiceExercise(
              "Multiple Choice Exercise",
              exercises["multiple_choice"]!,
            ),
          ),
        if (exercises["preparation"] != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: _buildPreparationExercise(
              "Preparation Exercise",
              exercises["preparation"]!,
            ),
          ),
      ],
    );
  }

Widget _buildGapFillExercise(String title, Map<String, dynamic> exercise) {
  final List<String> questions = List<String>.from(exercise["questions"] ?? []);

  return Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tiêu đề bài tập
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(height: 12),

        // Hướng dẫn (nếu có)
        if (exercise["instructions"] != null)
          Text(
            exercise["instructions"],
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        const SizedBox(height: 16),

        // Danh sách câu hỏi
        ...questions.map((question) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.grey[50], // Màu nền nhẹ
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Câu hỏi
                Text(
                  question,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                // Ô nhập liệu
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                  ),
                  child: TextField(
                    cursorColor: const Color(0xFF1c49ff),
                    decoration: const InputDecoration(
                      hintText: "Enter your answer here",
                      hintStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                    onChanged: (value) {
                      setState(() {
                        userAnswers[question] = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    ),
  );
}

Widget _buildMultipleChoiceExercise(String title, Map<String, dynamic> exercise) {
  final List<Map<String, dynamic>> questions = List<Map<String, dynamic>>.from(exercise["questions"] ?? []);

  return Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(height: 12),

        if (exercise["instructions"] != null)
          Text(
            exercise["instructions"],
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        const SizedBox(height: 16),

        ...questions.asMap().entries.map((entry) {
          final index = entry.key;
          final questionData = entry.value;
          final question = questionData["question"];
          final List<String> options = List<String>.from(questionData["options"] ?? []);

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blueAccent.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${index + 1}. $question",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),

                ...options.map((option) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setState(() {
                          userAnswers[question] = option;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: userAnswers[question] == option
                              ? Colors.blueAccent.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: userAnswers[question] == option
                                ? Colors.blueAccent
                                : Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.radio_button_checked,
                              size: 16,
                              color: userAnswers[question] == option
                                  ? Colors.blueAccent
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: userAnswers[question] == option
                                      ? Colors.blueAccent
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

  Widget _buildPreparationExercise(
      String title, Map<String, dynamic> exercise) {
    final List<String> questions =
        List<String>.from(exercise["questions"] ?? []);
    final Map<String, String> definitions =
        Map<String, String>.from(exercise["definitions"] ?? {});

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            exercise["instructions"] ?? "No instructions",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ...questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blueAccent, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${index + 1}. $question",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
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
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _checkAnswers() {
    final Map<String, dynamic>? correctAnswers = widget.exercise["answers"];
    if (correctAnswers != null) {
      int totalCorrect = 0;
      int totalQuestions = 0;

      // Gap Fill Questions Scoring
      if (correctAnswers["gap_fill"] != null) {
        final List<String> gapFillAnswers =
            List<String>.from(correctAnswers["gap_fill"]);
        final List<String> gapFillQuestions = List<String>.from(
            widget.exercise["exercises"]?["gap_fill"]?["questions"] ?? []);

        for (var i = 0; i < gapFillQuestions.length; i++) {
          final question = gapFillQuestions[i];
          final userAnswer = userAnswers[question];
          final correctAnswer = gapFillAnswers[i];

          if (userAnswer != null &&
              userAnswer.toLowerCase().trim() ==
                  correctAnswer.toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      // Multiple Choice Questions Scoring
      if (correctAnswers["multiple_choice"] != null) {
        final List<String> multipleChoiceAnswers =
            List<String>.from(correctAnswers["multiple_choice"]);
        final List<String> multipleChoiceQuestions = List<String>.from(
            widget.exercise["exercises"]?["multiple_choice"]?["questions"] ??
                []);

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

      // Preparation Questions Scoring
      if (correctAnswers["preparation"] != null) {
        final List<String> preparationAnswers =
            List<String>.from(correctAnswers["preparation"]);
        final List<String> preparationQuestions = List<String>.from(
            widget.exercise["exercises"]?["preparation"]?["questions"] ?? []);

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
