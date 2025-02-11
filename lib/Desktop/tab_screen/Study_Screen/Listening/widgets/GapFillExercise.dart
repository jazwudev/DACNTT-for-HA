import 'package:flutter/material.dart';

class GapFillExercise extends StatelessWidget {
  final Map<String, dynamic> gapFill;
  final Function(String, String) onAnswerChanged;

  const GapFillExercise({
    super.key,
    required this.gapFill,
    required this.onAnswerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> questions = gapFill["questions"] ?? [];

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Gap Fill Exercise",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Text(
              gapFill["instructions"] ?? "",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ...questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Text("${index + 1}. "),
                    Expanded(
                      child: TextField(
  autofillHints: null,
                        decoration: const InputDecoration(
                          hintText: "Điền vào chỗ trống",
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          onAnswerChanged(question, value);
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
}
