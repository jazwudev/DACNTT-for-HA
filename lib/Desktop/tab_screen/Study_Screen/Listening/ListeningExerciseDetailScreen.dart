// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/AudioSection.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/ExercisesSections.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Listening/widgets/TranscriptSection.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final PersonalizedService _personalizedService = PersonalizedService();
  final Stopwatch _stopwatch = Stopwatch();
  String? userId;
  Map<String, dynamic> userAnswers = {};
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    _loadUserId();
  }

  void _loadUserId() async {
    if(kIsWeb) {
      FlutterSecureStorage storage = const FlutterSecureStorage();
      setState(() async {
        userId = await storage.read(key: 'userId');
      });      
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      setState(() {
        userId = pref.getString('userId');
      });
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  Future<void> _checkAnswers() async {
    final correctAnswers = widget.exercise["answers"];
    if (correctAnswers != null) {
      int totalCorrect = 0;
      int totalQuestions = 0;

      // Check Gap Fill
      if (correctAnswers["gap_fill"] != null) {
        final gapFillCorrectAnswers = correctAnswers["gap_fill"];
        final gapFillQuestions = widget.exercise["exercises"]["gap_fill"]["questions"];
        for (int i = 0; i < gapFillQuestions.length; i++) {
          final userAnswer = userAnswers[gapFillQuestions[i]];
          final correctAnswer = gapFillCorrectAnswers[i].split(". ")[1];
          if (userAnswer != null &&
              userAnswer.toLowerCase().trim() == correctAnswer.toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      // Check Matching
      if (correctAnswers["matching"] != null) {
        final matchingCorrectAnswers = correctAnswers["matching"];
        final matchingQuestions = widget.exercise["exercises"]["matching"]["questions"];
        for (int i = 0; i < matchingQuestions.length; i++) {
          final userAnswer = userAnswers[matchingQuestions[i]];
          final correctAnswer = matchingCorrectAnswers[i];
          if (userAnswer != null &&
              userAnswer.toLowerCase().trim() == correctAnswer.toString().toLowerCase().trim()) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      // Check True or False
      if (correctAnswers["true_or_false"] != null) {
        final trueOrFalseCorrectAnswers = correctAnswers["true_or_false"];
        final trueOrFalseQuestions = widget.exercise["exercises"]["true_or_false"]["questions"];
        for (int i = 0; i < trueOrFalseQuestions.length; i++) {
          final userAnswer = userAnswers[trueOrFalseQuestions[i]];
          final correctAnswer = trueOrFalseCorrectAnswers[i].split(". ")[1];
          if (userAnswer != null && userAnswer == correctAnswer) {
            totalCorrect++;
          }
          totalQuestions++;
        }
      }

      final int durationInSeconds = _stopwatch.elapsed.inSeconds;

      try {
        await _personalizedService.addLearningHistory(
          userId: userId!,
          lessonType: "Listening",
          lessonId: widget.exercise["id"].toString(),
          score: totalCorrect,
          duration: durationInSeconds,
        );
      } catch (error) {
        if (kDebugMode) {
          print("Error recording learning history: $error");
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Điểm của bạn: $totalCorrect / $totalQuestions"),
          duration: const Duration(seconds: 3),
        ),
      );

      if (widget.isTest && widget.onTestCompleted != null) {
        widget.onTestCompleted!(totalCorrect);
      }

      Navigator.pop(context, totalCorrect);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.exercise["title"] ?? "Listening Exercise",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(color: Color(0xeff4e4e3), width: 1),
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
              AudioSection(
                audioUrl: widget.exercise["audio_url"],
                isPlaying: _isPlaying,
                onPlayPause: () {
                  setState(() {
                    _isPlaying = !_isPlaying;
                  });
                },
              ),
            if (widget.exercise["transcript"] != null)
              TranscriptSection(transcript: widget.exercise["transcript"]),
            if (widget.exercise["exercises"] != null)
              ExercisesSections(
                exercises: widget.exercise["exercises"],
                onAnswerChanged: (question, answer) {
                  setState(() {
                    userAnswers[question] = answer;
                  });
                },
              ),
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
}
