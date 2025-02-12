import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Grammar/pdf_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'widgets/matching_game.dart';
import 'widgets/multiple_choice.dart';
import 'widgets/ordering_questions.dart';
import 'widgets/gap_fill_questions.dart';
import 'widgets/error_correction.dart';
import 'widgets/true_false_questions.dart';
import 'package:my_project/Api/PersonalizedService.dart';

class GrammarExerciseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const GrammarExerciseDetailScreen({super.key, required this.exercise});

  @override

  GrammarExerciseDetailScreenState createState() =>
      GrammarExerciseDetailScreenState();
}

class GrammarExerciseDetailScreenState
    extends State<GrammarExerciseDetailScreen> {
  Map<int, dynamic> userAnswers = {};
  bool isDownloading = false;
  bool isSubmitted = false;
  int correctAnswers = 0;

  final PersonalizedService _personalizedService = PersonalizedService();
  final Stopwatch _stopwatch = Stopwatch();
  String? userId;
  @override
  void initState() {
    super.initState();
    _initializeExercise();
    _stopwatch.start();
    _loadUserId();
  }

  void _loadUserId() async {
    if (kIsWeb) {
      FlutterSecureStorage storage = const FlutterSecureStorage();
      final userIdFromStorage = await storage.read(key: 'userId');
      if (mounted) {
        setState(() {
          userId = userIdFromStorage;
        });
      }
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      final userIdFromPrefs = pref.getString('userId');
      if (mounted) {
        setState(() {
          userId = userIdFromPrefs;
        });
      }
    }
  }

  void _initializeExercise() {
    for (var question in widget.exercise['questions']) {
      userAnswers[question['id']] = null;
    }
  }

  Future<void> _submitAnswers() async {
    int correctCount = 0;
    final questions = widget.exercise['questions'];

    for (var question in questions) {
      final userAnswer = userAnswers[question['id']];
      bool isCorrect = false;

      switch (widget.exercise['type']) {
        case 'multiple_choice':
          isCorrect = userAnswer == question['correct_answer'];
          break;
        case 'true_false':
          isCorrect = userAnswer == question['correct_answer'];
          break;
        case 'gap_fill':
          isCorrect = userAnswer == question['correct_answer'];
          break;
        case 'matching':
          break;
        case 'error_correction':
          break;
      }

      if (isCorrect) correctCount++;
    }

    setState(() {
      isSubmitted = true;
      correctAnswers = correctCount;
    });

    _stopwatch.stop();
    final int durationInSeconds = _stopwatch.elapsed.inSeconds;

    try {
      await _personalizedService.addLearningHistory(
        userId: userId!,
        lessonType: "Grammar",
        lessonId: widget.exercise["id"].toString(),
        score: correctCount,
        duration: durationInSeconds,
      );
    } catch (error) {
      if (kDebugMode) {
        print("Error recording learning history: $error");
      }
    }

    _showResultDialog(correctCount, questions.length);
  }

  void _showResultDialog(int correctCount, int totalQuestions) {
    final percentage = (correctCount / totalQuestions * 100).toStringAsFixed(1);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exercise Result'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Questions: $totalQuestions'),
            Text('Correct Answers: $correctCount'),
            Text('Percentage: $percentage%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              _downloadLesson();
              Navigator.of(context).pop();
            },
            child: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadLesson() async {
    setState(() {
      isDownloading = true;
    });

    try {
      final pdfData = _preparePdfData();
      await PDFGenerator.generateExercisePDF(
        context: context,
        exercise: pdfData,
        userAnswers: userAnswers,
        onError: (errorMessage) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(errorMessage)),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate PDF: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isDownloading = false;
        });
      }
    }
  }

  Map<String, dynamic> _preparePdfData() {
    Map<String, dynamic> pdfData = Map.from(widget.exercise);

    if (pdfData['questions'] is List) {
      List<dynamic> questionsForPdf = [];

      for (var question in pdfData['questions']) {
        if (question is Map) {
          Map<String, dynamic> pdfQuestion = Map.from(question);

          if (widget.exercise['type'] == 'ordering') {
            if (pdfQuestion['answer'] is String) {
              pdfQuestion['correct_order'] = pdfQuestion['answer'].split(' ');
              pdfQuestion['sentences'] =
                  List<String>.from(pdfQuestion['correct_order']);
            } else {
              continue;
            }
          }

          questionsForPdf.add(pdfQuestion);
        } else {
          if (kDebugMode) {
            print("Lỗi: Định dạng câu hỏi không hợp lệ: $question");
          }
        }
      }

      pdfData['questions'] = questionsForPdf;
    } else {
      if (kDebugMode) {
        print(
          "Lỗi: Dữ liệu câu hỏi không hợp lệ trong bài tập: ${widget.exercise}");
      }
    }

    return pdfData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.exercise['instructions'] ?? 'Grammar Exercise',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          FontAwesomeIcons.xmark,
                          size: 20,
                          color: Colors.black87,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                  Expanded(
                    child: _buildExerciseContent(),
                  ),
                  if (!isSubmitted)
                    Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ElevatedButton(
                          onPressed: _submitAnswers,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1c49ff),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          child: const Text(
                            'Submit Answers',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        )),
                  if (isSubmitted)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: _downloadLesson,
                            child: isDownloading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text('Download PDF'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                isSubmitted = false;
                                userAnswers.clear();
                                _initializeExercise();
                                // Khởi động lại stopwatch cho lượt làm bài mới
                                _stopwatch.reset();
                                _stopwatch.start();
                              });
                            },
                            child: const Text('Try Again'),
                          ),
                        ],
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

  Widget _buildExerciseContent() {
    switch (widget.exercise['type']) {
      case 'matching':
        return MatchingGameWidget(
          exercise: widget.exercise,
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      case 'multiple_choice':
        return MultipleChoiceWidget(
          questions: widget.exercise['questions'],
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      case 'true_false':
        return TrueFalseQuestionsWidget(
          questions: widget.exercise['questions'],
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      case 'gap_fill':
        return GapFillQuestionsWidget(
          questions: widget.exercise['questions'],
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      case 'error_correction':
        return ErrorCorrectionWidget(
          questions: widget.exercise['questions'],
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      case 'ordering':
        List<dynamic> correctQuestions = [];
        for (var question in widget.exercise['questions']) {
          correctQuestions.add({
            "id": question['id'],
            "words": List<String>.from(question['words']),
            "correct_order": List<String>.from(question['answer'].split(' ')),
          });
        }
        return OrderingQuestionsWidget(
          questions: correctQuestions,
          isSubmitted: isSubmitted,
          onAnswerChanged: (answers) {
            setState(() {
              userAnswers = answers;
            });
          },
        );
      default:
        return const Center(child: Text('Unsupported exercise type'));
    }
  }
}
