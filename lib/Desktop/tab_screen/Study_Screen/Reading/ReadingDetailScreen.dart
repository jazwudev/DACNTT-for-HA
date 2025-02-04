import 'package:flutter/material.dart';
import 'package:my_project/Api/PersonalizedService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/pdf_service.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/questions_panel.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_content.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Reading/widgets/reading_model.dart';

class ReadingDetailScreen extends StatefulWidget {
  final Map<String, dynamic> reading;
  final bool isTest;
  final Function(int)? onTestCompleted;

  const ReadingDetailScreen({
    super.key,
    required this.reading,
    required this.isTest,
    this.onTestCompleted,
  });

  @override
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
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    questions = Question.parseQuestions(widget.reading["questions"]);
    selectedAnswers = List.filled(questions.length, null);
    isCorrect = List.filled(questions.length, false);

    _personalizedService.loadUserId();
    _stopwatch.start();
  }

  Future<void> checkAnswers() async {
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

    // Dừng đồng hồ để lấy thời gian làm bài
    _stopwatch.stop();
    final int durationInSeconds = _stopwatch.elapsed.inSeconds;

    // Gọi API thêm lịch sử học tập
    try {
      await _personalizedService.addLearningHistory(
        lessonType: "Reading",
        lessonId: widget.reading["id"].toString(), // đảm bảo reading có key "id"
        score: correctCount,
        duration: durationInSeconds,
      );
      print('Learning history recorded.');
    } catch (error) {
      print("Error recording learning history: $error");
    }

    // Nếu là bài test, gọi callback trả về số điểm
    if (widget.isTest && widget.onTestCompleted != null) {
      widget.onTestCompleted!(correctCount);
    }

    Navigator.pop(context, correctCount);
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Reading: ${widget.reading["title"]}",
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
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isDownloading)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download, color: Colors.black87),
              onPressed: handlePdfDownload,
            ),
        ],
      ),
      body: Center(
        child: Container(
          width: 1200,
          padding: const EdgeInsets.all(16.0),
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
      ),
    );
  }
}
