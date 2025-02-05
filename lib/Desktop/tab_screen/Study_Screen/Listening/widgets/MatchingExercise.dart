import 'package:flutter/material.dart';

class MatchingExercise extends StatelessWidget {
  final Map<String, dynamic> matching;
  final Function(String, String) onAnswerChanged;

  const MatchingExercise({
    super.key,
    required this.matching,
    required this.onAnswerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> questions = matching["questions"] ?? [];
    final Map<String, dynamic> definitions = matching["definitions"] ?? {};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Matching Exercise",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              matching["instructions"] ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    "Vocabulary",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    "Definition",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    "Answer",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(),
            for (var i = 0; i < questions.length; i++)
              if (questions[i] != null && i < definitions.length)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          questions[i].toString(),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          definitions.values.elementAt(i)?.toString() ?? "No definition",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          width: 100,
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: "Ghép",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onChanged: (value) {
                              onAnswerChanged(questions[i], value);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
