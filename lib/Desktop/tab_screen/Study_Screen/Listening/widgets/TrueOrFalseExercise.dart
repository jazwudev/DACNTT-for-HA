import 'package:flutter/material.dart';

class TrueOrFalseExercise extends StatelessWidget {
  final Map<String, dynamic> trueOrFalse;
  final Function(String, String) onAnswerChanged;

  const TrueOrFalseExercise({
    super.key,
    required this.trueOrFalse,
    required this.onAnswerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> questions = trueOrFalse["questions"] ?? [];

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề
            const Text(
              "True or False Exercise",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            // Hướng dẫn
            Text(
              trueOrFalse["instructions"] ?? "",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            // Danh sách câu hỏi
            ...questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    // Hiển thị số thứ tự và câu hỏi
                    Expanded(
                      child: Text(
                        "${index + 1}. $question",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    // Radio button cho đáp án "Đúng"
                    Radio<String>(
                      value: "True",
                      groupValue: null, // Cần thay đổi nếu có giá trị được chọn
                      onChanged: (value) {
                        onAnswerChanged(question, value!);
                      },
                    ),
                    const Text(
                      "Đúng",
                      style: TextStyle(fontSize: 12),
                    ),
                    // Radio button cho đáp án "Sai"
                    Radio<String>(
                      value: "False",
                      groupValue: null, // Cần thay đổi nếu có giá trị được chọn
                      onChanged: (value) {
                        onAnswerChanged(question, value!);
                      },
                    ),
                    const Text(
                      "Sai",
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
