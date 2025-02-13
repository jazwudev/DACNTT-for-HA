import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';

class ManageContentDialog extends StatefulWidget {
  final Lesson lesson;
  final Function(LessonContent) onSave;

  const ManageContentDialog({
    super.key,
    required this.lesson,
    required this.onSave,
  });

  @override
  ManageContentDialogState createState() => ManageContentDialogState();
}

class ManageContentDialogState extends State<ManageContentDialog> {
  late String video;
  late Map<String, dynamic> exercises;
  late List<String> images;
  late List<String> errors;

  @override
  void initState() {
    super.initState();
    video = widget.lesson.content.video;
    exercises = Map<String, dynamic>.from(widget.lesson.content.exercises);
    images = List.from(widget.lesson.content.images);
    errors = List.from(widget.lesson.content.errors);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Quản lý nội dung bài học'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofillHints: null,
              decoration: const InputDecoration(labelText: 'Video URL'),
              controller: TextEditingController(text: video),
              onChanged: (value) => video = value,
            ),
            const SizedBox(height: 12),
            const Text('Bài tập:', style: TextStyle(fontSize: 12)),
            ...exercises.entries.map((entry) {
              return ListTile(
                title: Text(entry.value.toString()),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, size: 14),
                  onPressed: () {
                    setState(() {
                      exercises.remove(entry.key);
                    });
                  },
                ),
              );
            }),
            TextButton(
              onPressed: () {
                setState(() {
                  exercises['exercise${exercises.length + 1}'] = 'Bài tập mới';
                });
              },
              child: const Text('Thêm bài tập'),
            ),
            const SizedBox(height: 12),
            const Text('Hình ảnh:', style: TextStyle(fontSize: 12)),
            ...images.map((image) {
              return ListTile(
                title: Text(image),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, size: 14),
                  onPressed: () {
                    setState(() {
                      images.remove(image);
                    });
                  },
                ),
              );
            }),
            TextButton(
              onPressed: () {
                setState(() {
                  images.add('https://example.com/new-image.jpg');
                });
              },
              child: const Text('Thêm hình ảnh'),
            ),
            const SizedBox(height: 12),
            const Text('Lỗi:',
                style: TextStyle(fontSize: 12, color: Colors.red)),
            ...errors.map((error) {
              return ListTile(
                title: Text(error),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, size: 14),
                  onPressed: () {
                    setState(() {
                      errors.remove(error);
                    });
                  },
                ),
              );
            }),
            TextButton(
              onPressed: () {
                setState(() {
                  errors.add('Lỗi mới');
                });
              },
              child: const Text('Thêm lỗi'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!context.mounted) return;
            final updatedContent = LessonContent(
              video: video,
              exercises: exercises,
              images: images,
              errors: errors,
            );
            widget.onSave(updatedContent);
            Navigator.of(context).pop();
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
