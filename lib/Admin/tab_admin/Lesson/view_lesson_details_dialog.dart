import 'package:flutter/material.dart';

class ViewLessonDetailsDialog extends StatelessWidget {
  final Map<String, dynamic> lesson;

  const ViewLessonDetailsDialog({
    super.key,
    required this.lesson,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(lesson['title'], style: const TextStyle(fontSize: 10)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kỹ năng: ${lesson['skill']}', style: const TextStyle(fontSize: 10)),
          Text('Trạng thái: ${lesson['status']}', style: const TextStyle(fontSize: 10)),
          const SizedBox(height: 8),
          const Text('Nội dung:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          Text('Video: ${lesson['content']['video']}', style: const TextStyle(fontSize: 10)),
          Text('Bài tập: ${lesson['content']['exercises'].join(", ")}', style: const TextStyle(fontSize: 10)),
          Text('Hình ảnh: ${lesson['content']['images'].join(", ")}', style: const TextStyle(fontSize: 10)),
          Text('Lỗi: ${lesson['content']['errors'].join(", ")}', style: const TextStyle(fontSize: 10, color: Colors.red)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Đóng', style: TextStyle(fontSize: 10)),
        ),
      ],
    );
  }
}