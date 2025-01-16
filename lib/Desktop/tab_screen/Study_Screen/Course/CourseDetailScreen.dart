import 'package:flutter/material.dart';
import 'package:my_project/Api/LessonService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Course/LessonDetailWebPage.dart';
import 'package:my_project/pages/Lessons/LessonDetailPage.dart';

class CourseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailScreen({
    super.key,
    required this.course,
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
          backgroundColor: Colors.white,
          shape: const Border(
            bottom: BorderSide(
              color: Color(0xeff4e4e3),
              width: 1,
            ),
          ),
        ),
        body: const Center(
          child: Text('Không có bài học nào.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          title,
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
      body: Center(
        child: Container(
          width: 800, 
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thông tin khóa học
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildInfoRow('Cấp độ:', level),
                _buildInfoRow('Giá:', price),
                _buildInfoRow('Thời lượng:', duration),
                const SizedBox(height: 24),

                // Danh sách bài học
                const Text(
                  'Nội dung khóa học:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap:
                      true, // Để ListView không chiếm toàn bộ không gian
                  physics:
                      const NeverScrollableScrollPhysics(), // Vô hiệu hóa cuộn của ListView
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    var lesson = lessons[index];
                    return FutureBuilder<Map<String, dynamic>?>(
                      future: LessonService().getLessonById(lesson['lessonId']),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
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
                                      builder: (context) => LessonDetailWebPage(
                                          lessonData: lessonDetails),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Lesson details not available')),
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
                const SizedBox(height: 24),

                // Nút đăng ký khóa học
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _handleRegisterCourse(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: const Text(
                      'Đăng ký khóa học',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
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

  void _handleRegisterCourse(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: FractionallySizedBox(
            widthFactor: 0.5,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Xác nhận đăng ký',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bạn có chắc chắn muốn đăng ký khóa học này không?',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Hủy',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          _registerCourse(context);
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Đăng ký',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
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
