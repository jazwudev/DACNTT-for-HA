import 'package:flutter/material.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';
import 'package:my_project/Api/ApiService.dart';

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();

    if (course.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Course Details'),
        ),
        body: const Center(
          child: Text('No course data available'),
        ),
      );
    }

    final lessons = course['lessons'];
    if (lessons == null || lessons.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(course['name'] ?? 'Unknown Course'),
        ),
        body: const Center(
          child: Text('No lessons available'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(course['name'] ?? 'Unknown Course'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course['name'] ?? 'No name available',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Level: ${course['level'] ?? 'Not specified'}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Price: ${course['price'] ?? 'Not available'}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Duration: ${course['duration'] ?? 'Not specified'}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            const Text(
              'Course Content:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  var lesson = lessons[index];

                  return FutureBuilder<Map<String, dynamic>?>(
                    future: apiService.getLessonById(lesson['lessonId']),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const ListTile(
                          title: Text('Loading...'),
                        );
                      } else if (snapshot.hasError) {
                        return ListTile(
                          title: Text('Error: ${snapshot.error}'),
                        );
                      } else if (snapshot.hasData) {
                        var lessonDetails = snapshot.data;
                        return ListTile(
                          title: Text(lessonDetails?['content'] ?? 'No content available'),
                          onTap: () {
                            if (lessonDetails != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LessonDetailPage(lessonData: lessonDetails),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Lesson details not available')));
                            }
                          },
                        );
                      } else {
                        return const ListTile(
                          title: Text('No data available'),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
