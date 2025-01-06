// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/TestService.dart';

class TestDetailScreen extends StatefulWidget {
  final String testId;

  const TestDetailScreen({super.key, required this.testId});

  @override
  // ignore: library_private_types_in_public_api
  _TestDetailScreenState createState() => _TestDetailScreenState();
}

class _TestDetailScreenState extends State<TestDetailScreen> {
  Map<String, dynamic>? questions;
  bool isLoading = false;
  String errorMessage = '';
  Map<String, int> userAnswers = {};
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    fetchQuestions();
  }

  Future<void> fetchQuestions() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = await TestService.getTestQuestions(widget.testId);
      if (mounted) {
        if (data.isEmpty) {
          setState(() {
            errorMessage = "Không có câu hỏi nào cho bài kiểm tra này";
          });
        } else {
          setState(() {
            questions = data;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = "Lỗi khi tải câu hỏi: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void onAnswerSelected(String questionId, int selectedAnswerIndex) {
    setState(() {
      userAnswers[questionId] = selectedAnswerIndex;
    });
  }

Future<void> submitTest() async {
  if (questions == null || userAnswers.isEmpty) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lỗi"),
        content: const Text("Vui lòng trả lời tất cả câu hỏi trước khi nộp bài."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  try {
    final String? userId = await _secureStorage.read(key: 'userId');
    if (userId == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Lỗi"),
          content: const Text("Không tìm thấy userId. Vui lòng đăng nhập lại."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
      return;
    }

    final List<int> answersList = [];
    questions!.forEach((questionId, question) {
      answersList.add(userAnswers[questionId] ?? -1);
    });

    final result = await TestService.submitTest(widget.testId, userId, answersList);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kết quả bài kiểm tra"),
        content: Text("Bạn đã đúng ${result["score"]}/${result["totalQuestions"]} câu hỏi."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  } catch (e) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lỗi"),
        content: Text("Lỗi khi nộp bài kiểm tra: $e"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết bài kiểm tra"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                )
              : questions == null || questions!.isEmpty
                  ? const Center(
                      child: Text(
                        "Không có câu hỏi nào cho bài kiểm tra này",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(16.0),
                            children: questions!.entries.map((entry) {
                              final questionId = entry.key;
                              final question = entry.value;
                              return Card(
                                margin: const EdgeInsets.only(bottom: 16.0),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        question["question"],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ...question["options"].asMap().entries.map((option) {
                                        return RadioListTile<int>(
                                          title: Text(option.value),
                                          value: option.key,
                                          groupValue: userAnswers[questionId],
                                          onChanged: (value) {
                                            onAnswerSelected(questionId, value!);
                                          },
                                        );
                                      }).toList(),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ElevatedButton(
                            onPressed: submitTest,
                            child: const Text("Nộp bài"),
                          ),
                        ),
                      ],
                    ),
    );
  }
}