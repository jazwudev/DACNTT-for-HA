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
        builder: (context) => _buildCustomDialog(
          context,
          title: "Lỗi",
          content: "Vui lòng trả lời tất cả câu hỏi trước khi nộp bài.",
        ),
      );
      return;
    }

    try {
      final String? userId = await _secureStorage.read(key: 'userId');
      if (userId == null) {
        showDialog(
          context: context,
          builder: (context) => _buildCustomDialog(
            context,
            title: "Lỗi",
            content: "Không tìm thấy userId. Vui lòng đăng nhập lại.",
          ),
        );
        return;
      }

      final List<int> answersList = [];
      questions!.forEach((questionId, question) {
        answersList.add(userAnswers[questionId] ?? -1);
      });

      final result =
          await TestService.submitTest(widget.testId, userId, answersList);

      showDialog(
        context: context,
        builder: (context) => _buildCustomDialog(
          context,
          title: "Kết quả bài kiểm tra",
          content:
              "Bạn đã đúng ${result["score"]}/${result["totalQuestions"]} câu hỏi.",
        ),
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => _buildCustomDialog(
          context,
          title: "Lỗi",
          content: "Lỗi khi nộp bài kiểm tra: $e",
        ),
      );
    }
  }

  Widget _buildCustomDialog(BuildContext context,
      {required String title, required String content}) {
    return Dialog(
      backgroundColor: const Color(0xFFf3f3f3), // Màu nền dialog
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1c49ff),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "OK",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Chi tiết bài kiểm tra",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1c49ff),
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: const Color(0xFFf3f3f3), // Màu nền chính của body
        child: isLoading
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
                                  color: Colors.white, // Màu nền card
                                  margin: const EdgeInsets.only(bottom: 16.0),
                                  elevation: 4,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          question["question"],
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        ...question["options"]
                                            .asMap()
                                            .entries
                                            .map((option) {
                                          return RadioListTile<int>(
                                            title: Text(
                                              option.value,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            value: option.key,
                                            groupValue: userAnswers[questionId],
                                            onChanged: (value) {
                                              onAnswerSelected(
                                                  questionId, value!);
                                            },
                                            activeColor:
                                                const Color(0xFF1c49ff),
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
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: submitTest,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1c49ff),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  "Nộp bài",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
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
