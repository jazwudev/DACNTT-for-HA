import 'package:flutter/material.dart';
import 'package:my_project/pages/Exercises/Speaking/StartSpeakingPage.dart';

class SpeakingExerciseDetailPage extends StatelessWidget {
  final Map<String, dynamic> exercise;

  const SpeakingExerciseDetailPage({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    // Lấy danh sách câu hội thoại từ dữ liệu mẫu
    List<String> dialogues = List<String>.from(exercise['sample_sentences']);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise['title']),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tên bài Speaking
            Text(
              exercise['title'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // Subtitle
            Text(
              exercise['subtitle'],
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            // Hiển thị danh sách câu hội thoại
            Text(
              'Dialogues:',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dialogues.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(dialogues[index]),
                );
              },
            ),
            const SizedBox(height: 20),
            // Nút Start
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Thực hiện hành động khi người dùng bấm Start
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => StartSpeakingPage(sampleSentences: dialogues)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                child: const Text('Start'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
