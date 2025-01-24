import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ListeningExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final bool isTest;
  final Function(int)? onTestCompleted;

  const ListeningExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.isTest,
    this.onTestCompleted,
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
          widget.exercise["title"] ?? "Listening Exercise",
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
    );
  }

  Widget _buildAudioSection(String audioUrl) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Audio",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: FaIcon(
                _isPlaying ? FontAwesomeIcons.volumeHigh : FontAwesomeIcons.volumeXmark,
                size: 30,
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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gap Fill Exercise",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
                child: Row(
                  children: [
                    Text("${index + 1}. "),
                    Expanded(
                      child: TextField(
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
  final Map<String, dynamic> definitions = matching["definitions"] ?? {};

  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Matching Exercise",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            matching["instructions"] ?? "",
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  "Vocabulary",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  "Definition",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  "Answer",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(),
          for (var i = 0; i < questions.length; i++)
            if (questions[i] != null && i < definitions.length)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        questions[i].toString(),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        definitions.values.elementAt(i)?.toString() ?? "No definition",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: SizedBox(
                        width: 100,
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: "Ghép",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onChanged: (value) {
                            setState(() {
                              userAnswers[questions[i]] = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    ),
  );
}

  Widget _buildTrueOrFalseExercise(Map<String, dynamic> trueOrFalse) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "True or False Exercise",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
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
                child: Row(
                  children: [
                    Expanded(child: Text("${index + 1}. $question")),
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
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscussionExercise(Map<String, dynamic> discussion) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Discussion Exercise",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ...discussion["questions"].map((question) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextField(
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
      final List<dynamic> gapFillCorrectAnswersDynamic = correctAnswers["gap_fill"];
      final List<dynamic> gapFillQuestionsDynamic = 
          widget.exercise["exercises"]["gap_fill"]["questions"];
      
      for (int i = 0; i < gapFillQuestionsDynamic.length; i++) {
        final userAnswer = userAnswers[gapFillQuestionsDynamic[i]];
        final correctAnswer = gapFillCorrectAnswersDynamic[i].split(". ")[1];
        
        if (userAnswer != null && 
            userAnswer.toLowerCase().trim() == correctAnswer.toLowerCase().trim()) {
          totalCorrect++;
        }
        totalQuestions++;
      }
    }

    if (correctAnswers["matching"] != null) {
      final List<dynamic> matchingCorrectAnswersDynamic = correctAnswers["matching"];
      final List<dynamic> matchingQuestionsDynamic = 
          widget.exercise["exercises"]["matching"]["questions"];
      
      for (int i = 0; i < matchingQuestionsDynamic.length; i++) {
        if (matchingQuestionsDynamic[i] != null) {
          final userAnswer = userAnswers[matchingQuestionsDynamic[i]];
          final correctAnswer = matchingCorrectAnswersDynamic[i];
          
          if (userAnswer != null && 
              userAnswer.toLowerCase().trim() == correctAnswer.toString().toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }
    }

    if (correctAnswers["true_or_false"] != null) {
      final List<dynamic> trueOrFalseCorrectAnswersDynamic = correctAnswers["true_or_false"];
      final List<dynamic> trueOrFalseQuestionsDynamic = 
          widget.exercise["exercises"]["true_or_false"]["questions"];
      
      for (int i = 0; i < trueOrFalseQuestionsDynamic.length; i++) {
        final userAnswer = userAnswers[trueOrFalseQuestionsDynamic[i]];
        final correctAnswer = trueOrFalseCorrectAnswersDynamic[i].split(". ")[1];
        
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
