import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

class ViewLessonDetailsDialog extends StatelessWidget {
  final Lesson lesson;

  const ViewLessonDetailsDialog({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(lesson.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kỹ năng: ${lesson.skill ?? "Unknown"}'),
          Text('Trạng thái: ${lesson.status}'),
          Text('Video: ${lesson.content.video}'),
          Text('Bài tập: ${lesson.content.exercises.values.join(", ")}'),
          Text('Hình ảnh: ${lesson.content.images.join(", ")}'),
          Text('Lỗi: ${lesson.content.errors.join(", ")}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text('Đóng'),
        ),
      ],

    );
  }
}