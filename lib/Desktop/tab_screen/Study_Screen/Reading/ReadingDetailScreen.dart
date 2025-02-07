// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/pdf_service.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/questions_panel.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_content.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reading;
  final bool isTest;
  final Function(int)? onTestCompleted;
  final String? exerciseId;
  const ReadingDetailScreen({
    super.key,
    required this.reading,
    required this.isTest,
    this.onTestCompleted,
    this.exerciseId,
  });

  @override
  // ignore: library_private_types_in_public_api
  _ReadingDetailScreenState createState() => _ReadingDetailScreenState();
}

class _ReadingDetailScreenState extends State<ReadingDetailScreen> {
  late List<Question> questions;
  late List<String?> selectedAnswers;
  late List<bool> isCorrect;
  int correctCount = 0;
  int incorrectCount = 0;
  bool isDownloading = false;
  final PdfService _pdfService = PdfService();
  final PersonalizedService _personalizedService = PersonalizedService();
  String? userId;

  @override
  void initState() {
    super.initState();
    questions = Question.parseQuestions(widget.reading["questions"]);
    selectedAnswers = List.filled(questions.length, null);
    isCorrect = List.filled(questions.length, false);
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

  void checkAnswers() {
    int correct = 0;
    int incorrect = 0;

    for (int i = 0; i < questions.length; i++) {
      if (selectedAnswers[i] == questions[i].answer) {
        isCorrect[i] = true;
        correct++;
      } else {
        isCorrect[i] = false;
        incorrect++;
      }
    }

    setState(() {
      correctCount = correct;
      incorrectCount = incorrect;
    });

    _saveLearningHistory(correctCount);

    if (widget.isTest && widget.onTestCompleted != null) {
      widget.onTestCompleted!(correctCount);
    }

    Navigator.pop(context, correctCount);
  }

  Future<void> _saveLearningHistory(int score) async {
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User ID is not loaded.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await _personalizedService.addLearningHistory(
        userId: userId!,
        lessonType: 'reading',
        lessonId: widget.exerciseId!,
        score: score,
        duration: 1200,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Learning history saved successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save learning history: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> handlePdfDownload() async {
    setState(() => isDownloading = true);
    try {
      await _pdfService.generateAndDownloadPdf(
        widget.reading,
        questions,
        selectedAnswers,
        isCorrect,
        correctCount,
        incorrectCount,
      );
      _showSuccessMessage();
    } catch (e) {
      _showErrorMessage(e.toString());
    } finally {
      setState(() => isDownloading = false);
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PDF downloaded successfully'),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorMessage(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error downloading PDF: $error'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Reading: ${widget.reading["title"]}",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        if (isDownloading)
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.blue),
                            ),
                          )
                        else
                          IconButton(
                            icon: const Icon(
                              FontAwesomeIcons.download,
                              color: Colors.black54,
                              size: 15,
                            ),
                            onPressed: handlePdfDownload,
                          ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(FontAwesomeIcons.close,
                          color: Colors.black54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ReadingContent(content: widget.reading["content"]),
                      const SizedBox(width: 16),
                      QuestionsPanel(
                        questions: questions,
                        selectedAnswers: selectedAnswers,
                        isCorrect: isCorrect,
                        correctCount: correctCount,
                        incorrectCount: incorrectCount,
                        onAnswerSelected: (index, value) {
                          setState(() => selectedAnswers[index] = value);
                        },
                        onCheckAnswers: checkAnswers,
                      ),
                    ],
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
