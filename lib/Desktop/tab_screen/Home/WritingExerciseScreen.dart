import 'package:flutter/material.dart';

class WritingExerciseScreen extends StatelessWidget {
  final Function(Map<String, dynamic>) onWritingTap;
  final Function(String) setState;

  const WritingExerciseScreen({
    required this.onWritingTap,
    required this.setState,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Giả sử bạn có một danh sách các bài tập viết
    final List<Map<String, dynamic>> writingExercises = [
      {
        "id": "1",
        "title": "Write about your favorite hobby",
        "description": "Describe your favorite hobby in 200 words.",
      },
      {
        "id": "2",
        "title": "Describe your last vacation",
        "description": "Write about your last vacation in 150 words.",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Writing Exercises"),
      ),
      body: ListView.builder(
        itemCount: writingExercises.length,
        itemBuilder: (context, index) {
          final exercise = writingExercises[index];
          return ListTile(
            title: Text(exercise["title"]),
            subtitle: Text(exercise["description"]),
            onTap: () => onWritingTap(exercise),
          );
        },
      ),
    );
  }
}