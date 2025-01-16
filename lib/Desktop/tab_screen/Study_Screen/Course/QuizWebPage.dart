import 'package:flutter/material.dart';

class QuizWebPage extends StatefulWidget {
  final Map<String, dynamic> quiz;

  const QuizWebPage({super.key, required this.quiz});

  @override
  _QuizWebPageState createState() => _QuizWebPageState();
}

class _QuizWebPageState extends State<QuizWebPage> {
  String? selectedAnswer;
  bool? isAnswerCorrect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Câu hỏi trắc nghiệm',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
      ),
      body: Center(
        child: Container(
          width: 800, // Giới hạn chiều rộng của nội dung
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Câu hỏi: ${widget.quiz['question']}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Chọn câu trả lời của bạn:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...widget.quiz['answers'].map<Widget>((answer) {
                  bool isSelected = selectedAnswer == answer;
                  bool isCorrect = answer == widget.quiz['correctAnswer'];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedAnswer = answer;
                        isAnswerCorrect = isCorrect;
                      });
                    },
                    child: Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: isSelected
                          ? (isCorrect
                              ? Colors.green.shade100
                              : Colors.red.shade100)
                          : Colors.grey[100],
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          answer,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? (isCorrect
                                    ? Colors.green.shade900
                                    : Colors.red.shade900)
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1c49ff),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Kết thúc bài trắc nghiệm',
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
        ),
      ),
    );
  }
}
