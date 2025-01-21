import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

class LessonTable extends StatelessWidget {
  final List<Lesson> lessons;
  final String selectedSkill;
  final Function(int) onEditLesson;
  final Function(int) onDeleteLesson;
  final Function(int) onViewLessonDetails;
  final Function(int) onManageContent;

  const LessonTable({
    super.key,
    required this.lessons,
    required this.selectedSkill,
    required this.onEditLesson,
    required this.onDeleteLesson,
    required this.onViewLessonDetails,
    required this.onManageContent,
  });

  @override
  Widget build(BuildContext context) {
    final filteredLessons = lessons
        .where((lesson) =>
            selectedSkill == 'All' || 
            (lesson.skill != null && lesson.skill == selectedSkill))
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
            ),
            child: DataTable(
              columnSpacing: 20,
              dataRowColor: WidgetStateProperty.all(Colors.white),
              columns: _buildColumns(),
              rows: _buildRows(filteredLessons),
            ),
          ),
        );
      },
    );
  }

  List<DataColumn> _buildColumns() {
    return const [
      DataColumn(
        label: Text(
          'Tiêu đề bài học',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Kỹ năng',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Trạng thái',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Hành động',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];
  }

  List<DataRow> _buildRows(List<Lesson> filteredLessons) {
    return filteredLessons.map((lesson) {
      final lessonIndex = lessons.indexOf(lesson);
      return DataRow(
        cells: [
          DataCell(Text(
            lesson.title,
            style: const TextStyle(fontSize: 12),
          )),

          DataCell(Text(
            lesson.skill ?? 'Unknown',
            style: const TextStyle(fontSize: 12),
          )),

          DataCell(
            Text(
              lesson.status,
              style: TextStyle(
                fontSize: 12,
                color: _getStatusColor(lesson.status),
              ),
            ),
          ),

          DataCell(
            _buildActionButtons(lessonIndex),
          ),
        ],
      );
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Đã kiểm tra':
        return Colors.green;
      case 'Lỗi chính tả':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Widget _buildActionButtons(int lessonIndex) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit, size: 16),
          onPressed: () => onEditLesson(lessonIndex),
        ),

        IconButton(
          icon: const Icon(Icons.delete, size: 16),
          onPressed: () => onDeleteLesson(lessonIndex),
        ),

        IconButton(
          icon: const Icon(Icons.visibility, size: 16),
          onPressed: () => onViewLessonDetails(lessonIndex),
        ),

        IconButton(
          icon: const Icon(Icons.assignment, size: 16),
          onPressed: () => onManageContent(lessonIndex),
        ),
      ],
    );
  }
}
