import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';
import 'package:my_project/Api/AdminService.dart';

class LessonTable extends StatelessWidget {
  final List<Lesson> lessons;
  final String selectedSkill;
  final Function(int) onEditLesson;
  final Function(int) onDeleteLesson;
  final Function(int) onViewLessonDetails;
  final Function(int) onManageContent;
  final VoidCallback onFetchData;

  const LessonTable({
    super.key,
    required this.lessons,
    required this.selectedSkill,
    required this.onEditLesson,
    required this.onDeleteLesson,
    required this.onViewLessonDetails,
    required this.onManageContent,
    required this.onFetchData,
  });

  @override
  Widget build(BuildContext context) {
    if (lessons.isEmpty) {
      return const Center(
        child: Text(
          'Không có bài học nào để hiển thị.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: DataTable(
          columnSpacing: 20,
          dataRowColor: WidgetStateProperty.all(Colors.white),
          columns: _buildColumns(),
          rows: _buildRows(context),
        ),
      ),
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

  List<DataRow> _buildRows(BuildContext context) {
    return lessons.map((lesson) {
      final lessonIndex = lessons.indexOf(lesson);
      return DataRow(
        cells: [
          DataCell(
            Text(
              lesson.title,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          DataCell(
            Text(
              lesson.skill ?? 'Unknown',
              style: const TextStyle(fontSize: 12),
            ),
          ),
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
            _buildActionButtons(lessonIndex, context),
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

  Widget _buildActionButtons(int lessonIndex, BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit, size: 16),
          onPressed: () => onEditLesson(lessonIndex),
        ),
        IconButton(
          icon: const Icon(Icons.delete, size: 16),
          onPressed: () async {
            final confirmed = await _showDeleteConfirmationDialog(context, lessons[lessonIndex].skill ?? 'Unknown', lessons[lessonIndex].id, onFetchData);
            if (confirmed) {
              onDeleteLesson(lessonIndex);
            }
          },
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

  Future<bool> _showDeleteConfirmationDialog(
    BuildContext context,
    String skill,
    String id,
    VoidCallback onFetchData,
  ) async {
    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc chắn muốn xóa bài học này không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await AdminService.deleteExercise(skill, id);
                  onFetchData();
                  Navigator.of(context).pop(true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lỗi khi xóa bài học: $e')),
                  );
                  Navigator.of(context).pop(false);
                }
              },
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    ) ?? false;
  }
}