import 'package:flutter/material.dart';

class CourseDetailPage extends StatelessWidget {
  final Map course; // Nhận dữ liệu khóa học từ trang trước

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(course['name']),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description: ${course['description']}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              'Level: ${course['level']}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              'Duration: ${course['duration']}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              'Price: ${course['price']}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            // Hiển thị danh sách bài học
            const Text(
              'Lessons:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: course['lessons'].length,
                itemBuilder: (context, index) {
                  var lesson = course['lessons'][index];
                  return ListTile(
                    title: Text(lesson['title']),
                    subtitle: Text(lesson['content']),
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
