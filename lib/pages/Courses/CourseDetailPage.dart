import 'package:flutter/material.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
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
          title: Text(course['title'] ?? 'Unknown Course'),
        ),
        body: const Center(
          child: Text('No lessons available'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          course['title'] ?? 'Unknown Course',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thông tin khóa học
            Text(
              course['title'] ?? 'No name available',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Level:', course['level'] ?? 'Not specified'),
            _buildInfoRow('Price:', course['price'] ?? 'Not available'),
            _buildInfoRow('Duration:', course['duration'] ?? 'Not specified'),
            const SizedBox(height: 24),

            // Danh sách bài học
            const Text(
              'Course Content:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  var lesson = lessons[index];
                  return FutureBuilder<Map<String, dynamic>?>(
                    future: LessonService().getLessonById(lesson['lessonId']),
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
                      } else if (snapshot.hasData) {
                        var lessonDetails = snapshot.data;
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.grey[100],
                          child: ListTile(
                            title: Text(
                              lessonDetails?['title'] ?? 'No title available',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              lessonDetails?['content'] ??
                                  'No content available',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            trailing:
                                const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              if (lessonDetails != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => LessonDetailPage(
                                        lessonData: lessonDetails),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Lesson details not available')),
                                );
                              }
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
