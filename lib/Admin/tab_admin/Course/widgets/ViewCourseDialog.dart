import 'package:flutter/material.dart';

class ViewCourseDialog extends StatelessWidget {
  final Map<String, dynamic> course;

  const ViewCourseDialog({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(course['title'] ?? 'Không có tiêu đề',
          style: const TextStyle(fontSize: 10)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ngôn ngữ: ${course['language'] ?? 'Không có ngôn ngữ'}',
                style: const TextStyle(fontSize: 10)),
            Text('Cấp độ: ${course['level'] ?? 'Không có cấp độ'}',
                style: const TextStyle(fontSize: 10)),
            Text('Trạng thái: ${course['status'] ?? 'Không có trạng thái'}',
                style: const TextStyle(fontSize: 10)),
            Text('Giảng viên: ${course['instructor'] ?? 'Không có giảng viên'}',
                style: const TextStyle(fontSize: 10)),
            Text('Số học viên: ${course['enrolledStudents']?.toString() ?? '0'}',
                style: const TextStyle(fontSize: 10)),
            Text('Danh mục: ${course['category'] ?? 'Không có danh mục'}',
                style: const TextStyle(fontSize: 10)),
            Text('Mô tả: ${course['description'] ?? 'Không có mô tả'}',
                style: const TextStyle(fontSize: 10)),
            Text('Giá: ${course['price'] ?? 'Không có giá'}',
                style: const TextStyle(fontSize: 10)),
            Text('Thời lượng: ${course['duration'] ?? 'Không có thời lượng'}',
                style: const TextStyle(fontSize: 10)),
            Text('Ngày tạo: ${DateTime.fromMillisecondsSinceEpoch(course['createdAt'] ?? 0).toString()}', style: const TextStyle(fontSize: 10)),
            Text('Ngày cập nhật: ${DateTime.fromMillisecondsSinceEpoch(course['updatedAt'] ?? 0).toString()}', style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
        actions: [
          TextButton(
            onPressed: () {
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            child: const Text('Đóng', style: TextStyle(fontSize: 10)),
          ),
        ],

    );
  }
}