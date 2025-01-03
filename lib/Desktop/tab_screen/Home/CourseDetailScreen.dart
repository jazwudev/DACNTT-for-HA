import 'package:flutter/material.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';

class CourseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> course;
  final Function(String) setState;

  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.setState,
  });

  @override
  Widget build(BuildContext context) {
    final String title = course['title'] ?? 'Không có tiêu đề';
    final String description = course['description'] ?? 'Không có mô tả';
    final String duration = course['duration'] ?? 'Không có thời lượng';
    final String level = course['level'] ?? 'Không có cấp độ';
    final String price = course['price'] ?? 'Miễn phí';
    final List<dynamic> lessons = course['lessons'] ?? [];

    if (lessons.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.blue,
        ),
        body: const Center(
          child: Text('Không có bài học nào.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCourseInfo(title, description, duration, level, price),
            const SizedBox(height: 24),

            // _buildLessonList(lessons),
            // const SizedBox(height: 24),

            _buildRegisterButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseInfo(
    String title,
    String description,
    String duration,
    String level,
    String price,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Thời lượng:', duration),
        _buildInfoRow('Cấp độ:', level),
        _buildInfoRow('Giá:', price),
      ],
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonList(List<dynamic> lessons) {
    return Column(
      children: lessons.map((lesson) {
        return _buildLessonCard(lesson);
      }).toList(),
    );
  }

  Widget _buildLessonCard(Map<String, dynamic> lesson) {
    final String lessonId = lesson['lessonId'] ?? 'Không có ID';
    final String lessonTitle = lesson['title'] ?? 'Không có tiêu đề';

    return FutureBuilder<Map<String, dynamic>?>(
      future: LessonService().getLessonById(lessonId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            margin: EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              title: Text('Loading...'),
            ),
          );
        } else if (snapshot.hasError) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              title: Text('Error: ${snapshot.error}'),
            ),
          );
        } else if (snapshot.hasData) {
          final lessonDetails = snapshot.data;
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              title: Text(
                lessonTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                lessonDetails?['content'] ?? 'No content available',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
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
                    const SnackBar(content: Text('Lesson details not available')),
                  );
                }
              },
            ),
          );
        } else {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListTile(
              title: Text(lessonTitle),
              subtitle: const Text('No data available'),
            ),
          );
        }
      },
    );
  }

  Widget _buildRegisterButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          _handleRegisterCourse(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        child: const Text(
          'Đăng ký khóa học',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  void _handleRegisterCourse(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận đăng ký'),
          content: const Text('Bạn có chắc chắn muốn đăng ký khóa học này không?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                _registerCourse(context);
                Navigator.pop(context);
              },
              child: const Text('Đăng ký'),
            ),
          ],
        );
      },
    );
  }

  void _registerCourse(BuildContext context) {
    // Giả lập việc gọi API và hiển thị kết quả
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đăng ký khóa học thành công!'),
        backgroundColor: Colors.green,
      ),
    );

    // Sau khi đăng ký thành công, bạn có thể thực hiện các hành động khác
    // Ví dụ: Chuyển hướng người dùng đến trang khác, cập nhật trạng thái, v.v.
  }
}