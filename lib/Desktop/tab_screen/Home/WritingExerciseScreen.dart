import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Home/WritingDetailScreen.dart';

class WritingExerciseScreen extends StatelessWidget {

  const WritingExerciseScreen({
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
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => WritingDetailScreen(writing: exercise)));
            },
          );
        },
      ),
    );
  }
}