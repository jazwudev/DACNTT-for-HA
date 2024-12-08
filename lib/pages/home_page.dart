import 'package:flutter/material.dart';
import 'package:my_project/pages/Courses/CoursesPage.dart';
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
                MaterialPageRoute(builder: (context) => VocabularyPage()),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Text('Welcome to the Home Page!'),
      ),
    );
  }
}
