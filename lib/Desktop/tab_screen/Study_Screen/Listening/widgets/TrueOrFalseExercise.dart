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
            ...questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(child: Text("${index + 1}. $question")),
                    Radio<String>(
                      value: "True",
                      groupValue: null, // Replace with the current selected value
                      onChanged: (value) {
                        onAnswerChanged(question, value!);
                      },
                    ),
                    const Text("Đúng"),
                    Radio<String>(
                      value: "False",
                      groupValue: null, // Replace with the current selected value
                      onChanged: (value) {
                        onAnswerChanged(question, value!);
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
}
