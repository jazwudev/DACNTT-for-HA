import 'package:flutter/material.dart';

class LessonsList extends StatelessWidget {
  final List<dynamic> lessons;
  final Function(Map<String, dynamic>) onLessonTap;

  const LessonsList({
    super.key,
    required this.lessons,
    required this.onLessonTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: lessons.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          return ListTile(
            title: Text(
              lesson['title'] ?? 'Bài học không có tiêu đề',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: Icon(Icons.chevron_right, color: Colors.deepPurple[400]),
            onTap: () => onLessonTap(lesson),
          );
        },
      ),
    );
  }
}
