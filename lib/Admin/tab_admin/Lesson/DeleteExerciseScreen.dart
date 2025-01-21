import 'package:flutter/material.dart';

class DeleteExerciseDialog extends StatelessWidget {
  final String skill;
  final String id;
  final Function(bool) onDelete;

  const DeleteExerciseDialog({
    super.key,
    required this.skill,
    required this.id,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Xóa bài tập $skill'),
      content: const Text('Bạn có chắc chắn muốn xóa bài tập này không?'),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () async {
            try {
              Navigator.of(context).pop(true);
            } catch (e) {
              Navigator.of(context).pop(false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Lỗi khi xóa bài tập: $e')),
              );
            }
          },
          child: const Text('Xóa'),
        ),
      ],
    );
  }
}