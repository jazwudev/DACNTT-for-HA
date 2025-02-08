import 'package:flutter/material.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/pages/Study/Lessons/LessonDetailPage.dart';

class LessonList extends StatelessWidget {
  final List<dynamic> lessons;

  const LessonList({super.key, required this.lessons});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: lessons.length,
      itemBuilder: (context, index) {
        var lesson = lessons[index];
        final lessonId = lesson['lessonId'];
        if (lessonId == null) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            color: Colors.grey[100],
            child: const ListTile(
              title: Text(
                'Invalid lesson data',
                style: TextStyle(fontSize: 14),
              ),
            ),
          );
        }
        return FutureBuilder<Map<String, dynamic>?>(
          future: LessonService().getLessonById(lessonId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                color: Colors.grey[100],
                child: const ListTile(
                  title: Text(
                    'Loading...',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              );
            } else if (snapshot.hasError) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                color: Colors.grey[100],
                child: ListTile(
                  title: Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            } else if (snapshot.hasData && snapshot.data != null) {
              final lessonDetails = snapshot.data!;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.grey[100],
                child: ListTile(
                  title: Text(
                    lessonDetails['title'] ?? 'No title available',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    lessonDetails['content'] ?? 'No content available',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            LessonDetailPage(lessonData: lessonDetails),
                      ),
                    );
                  },
                ),
              );
            } else {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                color: Colors.grey[100],
                child: const ListTile(
                  title: Text(
                    'No data available',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
}
