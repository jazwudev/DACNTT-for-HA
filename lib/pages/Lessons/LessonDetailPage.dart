import 'package:flutter/material.dart';
import 'package:my_project/pages/Quiz/QuizPage%20.dart';


class LessonDetailPage extends StatelessWidget {
  final Map<String, dynamic> lesson;

  const LessonDetailPage({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lesson['title'])),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(lesson['title'], style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),

            // Hiển thị nội dung bài học
            Text('Content:', style: Theme.of(context).textTheme.titleMedium),
            Text(lesson['content']),
            const SizedBox(height: 20),

            // Hiển thị bài tập (Exercises) và chuyển sang trang làm bài
            if (lesson.containsKey('exercises'))
              Card(
                elevation: 4.0,
                margin: const EdgeInsets.only(bottom: 20),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Exercises:', style: Theme.of(context).textTheme.titleMedium),
                      ...lesson['exercises'].map<Widget>((exercise) {
                        return GestureDetector(
                          onTap: () {
                            // Chuyển sang trang làm bài exercise
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizPage(quizData: exercise), // Đảm bảo truyền đúng dữ liệu
                              ),
                            );
                          },
                          child: Text(exercise['question'], style: TextStyle(color: Colors.blue)),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),

            // Hiển thị quiz dưới dạng trắc nghiệm và chuyển sang trang làm bài
            if (lesson.containsKey('quiz'))
              Card(
                elevation: 4.0,
                margin: const EdgeInsets.only(bottom: 20),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Quiz:', style: Theme.of(context).textTheme.titleMedium),
                      ...lesson['quiz'].map<Widget>((quiz) {
                        return GestureDetector(
                          onTap: () {
                            // Chuyển sang trang làm bài quiz
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizPage(quizData: quiz), // Đảm bảo truyền đúng dữ liệu
                              ),
                            );
                          },
                          child: Text(quiz['question'], style: TextStyle(color: Colors.blue)),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
