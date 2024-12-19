import 'package:flutter/material.dart';
import 'package:my_project/pages/Quiz/QuizPage%20.dart';

class LessonDetailPage extends StatelessWidget {
  final Map<String, dynamic> lessonData;

  const LessonDetailPage({super.key, required this.lessonData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Title: ${lessonData['title']}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Content: ${lessonData['content']}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Additional Info: ${lessonData['additionalInfo']}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16.0),
              const Text(
                'Exercises:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              // Kiểm tra null cho 'exercises' và sử dụng ?? [] nếu null
              ...?lessonData['exercises']?.map<Widget>((exercise) {
                return Card(
                  elevation: 2.0,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question: ${exercise['question']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'Answers:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        ...exercise['answers'].map<Widget>((answer) {
                          return Text(
                            ' - $answer',
                            style: const TextStyle(fontSize: 16),
                          );
                        }).toList(),
                        const SizedBox(height: 8.0),
                        Text(
                          'Correct Answer: ${exercise['correctAnswer']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizPage(quiz: exercise),
                              ),
                            );
                          },
                          child: const Text('Take Quiz'),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList() ?? [],
              const SizedBox(height: 16.0),
              const Text(
                'Quizzes:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              // Kiểm tra null cho 'quizzes' và sử dụng ?? [] nếu null
              ...?lessonData['quizzes']?.map<Widget>((quiz) {
                return Card(
                  elevation: 2.0,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question: ${quiz['question']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'Answers:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        ...quiz['answers'].map<Widget>((answer) {
                          return Text(
                            ' - $answer',
                            style: const TextStyle(fontSize: 16),
                          );
                        }).toList(),
                        const SizedBox(height: 8.0),
                        Text(
                          'Correct Answer: ${quiz['correctAnswer']}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizPage(quiz: quiz),
                              ),
                            );
                          },
                          child: const Text('Take Quiz'),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList() ?? [],
            ],
          ),
        ),
      ),
    );
  }
}
