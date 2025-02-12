import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';
import 'package:my_project/Api/AdminService.dart';

class LessonTable extends StatefulWidget {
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
  State<LessonTable> createState() => _LessonTableState();
}

class _LessonTableState extends State<LessonTable> {
  @override
  void initState() {
    AdminService.initialize();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lessons.isEmpty) {
      return const Center(
        child: Text(
          'Không có bài học nào để hiển thị.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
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
            fontSize: 12, // giảm từ 14 xuống 12
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Kỹ năng',
          style: TextStyle(
            fontSize: 12, // giảm từ 14 xuống 12
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Trạng thái',
          style: TextStyle(
            fontSize: 12, // giảm từ 14 xuống 12
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DataColumn(
        label: Text(
          'Hành động',
          style: TextStyle(
            fontSize: 12, // giảm từ 14 xuống 12
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];
  }

  List<DataRow> _buildRows(BuildContext context) {
    return widget.lessons.map((lesson) {
      final lessonIndex = widget.lessons.indexOf(lesson);
      return DataRow(
        cells: [
          DataCell(
            Text(
              lesson.title,
              style: const TextStyle(fontSize: 10), // giảm từ 12 xuống 10
            ),
          ),
          DataCell(
            Text(
              lesson.skill ?? 'Unknown',
              style: const TextStyle(fontSize: 10), // giảm từ 12 xuống 10
            ),
          ),
          DataCell(
            Text(
              lesson.status,
              style: TextStyle(
                fontSize: 10, // giảm từ 12 xuống 10
                color: _getStatusColor(lesson.status),
              ),
            ),
          ),
          DataCell(
            _buildActionButtons(lessonIndex, lesson, context),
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

  Widget _buildActionButtons(
      int lessonIndex, Lesson lesson, BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit, size: 14), // giảm từ 16 xuống 14
          onPressed: () => widget.onEditLesson(lessonIndex),
        ),
        IconButton(
          icon: const Icon(Icons.delete, size: 14), // giảm từ 16 xuống 14
          onPressed: () async {
            final confirmed = await _showDeleteConfirmationDialog(
              context,
              lesson.skill ?? 'Unknown',
              lesson.id,
              widget.onFetchData,
              category: lesson.category,
            );
            if (confirmed && mounted) {
              try {
                await AdminService.deleteExercise(
                  lesson.skill ?? 'Unknown',
                  lesson.id,
                  category: lesson.category,
                );
                widget.onDeleteLesson(lessonIndex);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Bài học đã được xóa thành công.')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lỗi khi xóa bài học: $e')),
                  );
                }
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.visibility, size: 14), // giảm từ 16 xuống 14
          onPressed: () => widget.onViewLessonDetails(lessonIndex),
        ),
        IconButton(
          icon: const Icon(Icons.assignment, size: 14), // giảm từ 16 xuống 14
          onPressed: () => widget.onManageContent(lessonIndex),
        ),
      ],
    );
  }

  Future<bool> _showDeleteConfirmationDialog(
    BuildContext context,
    String skill,
    String id,
    VoidCallback onFetchData, {
    String? category,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Xác nhận xóa', style: TextStyle(fontSize: 12)),
              content: const Text(
                'Bạn có chắc chắn muốn xóa bài học này không?',
                style: TextStyle(fontSize: 10),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    if (!context.mounted) return;
                    Navigator.of(context).pop(false);
                  },
                  child: const Text('Hủy', style: TextStyle(fontSize: 10)),
                ),
                TextButton(
                  onPressed: () async {
                    if (!context.mounted) return;
                    try {
                      await AdminService.deleteExercise(skill, id, category: category);
                      if (!context.mounted) return;
                      onFetchData();
                      Navigator.of(context).pop(true);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Lỗi khi xóa bài học: $e')),
                      );
                      Navigator.of(context).pop(false);
                    }
                  },
                  child: const Text('Xóa', style: TextStyle(fontSize: 10, color: Colors.red)),
                ),
              ],
            );
          },

        ) ??
        false;
  }
}
