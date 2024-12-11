import 'package:flutter/material.dart';
import 'package:my_project/pages/Courses/CoursesPage.dart';
import 'package:my_project/pages/Lessons/LessonListPage.dart';
import 'package:my_project/pages/Programs/PersonalizedProgramPage.dart';
import 'package:my_project/pages/Vocabularies/VocabularyPage.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // Thêm mục "Courses" trong AppBar
          IconButton(
            icon: const Icon(Icons.school),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CoursesPage()),
              );
            },
          ),
          // Thêm mục "Vocab" trong AppBar
          IconButton(
            icon: const Icon(Icons.book),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const VocabularyPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4.0,
                child: ListTile(
                  title: const Text('My Personalized Program'),
                  subtitle: const Text('Goal: Improve speaking skills'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PersonalizedProgramPage(),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4.0,
                child: ListTile(
                  title: const Text('Lessons'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LessonListPage(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      )
    );
  }
}
