import 'package:flutter/material.dart';
import 'course_info_row.dart';
import 'lesson_list.dart';

class CourseContent extends StatelessWidget {
  final Map<String, dynamic> course;
  final bool isRegistered;

  const CourseContent({
    super.key,
    required this.course,
    required this.isRegistered,
  });

  @override
  Widget build(BuildContext context) {
    if (course.isEmpty) {
      return const Center(child: Text('No course data available'));
    }

    final lessons = course['lessons'];
    if (lessons == null || lessons is! List || lessons.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(course['title'] ?? 'Unknown Course'),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course['title'] ?? 'No name available',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          CourseInfoRow(
            label: 'Level:',
            value: course['level']?.toString() ?? 'Not specified',
          ),
          CourseInfoRow(
            label: 'Price:',
            value: course['price']?.toString() ?? 'Not available',
          ),
          CourseInfoRow(
            label: 'Duration:',
            value: course['duration']?.toString() ?? 'Not specified',
          ),
          if (isRegistered) ...[
            const SizedBox(height: 24),
            const Text(
              'Course Content:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: LessonList(lessons: lessons),
            ),
          ],
        ],
      ),
    );
  }
}
