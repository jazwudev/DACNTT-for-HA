import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/Lesson/UpdateDialog/UpdateReadingExerciseDialog.dart';
import 'package:zap/Admin/tab_admin/Lesson/UpdateDialog/UpdateGrammarExerciseDialog.dart';
import 'package:zap/Admin/tab_admin/Lesson/UpdateDialog/UpdateListeningExerciseDialog.dart';
import 'package:zap/Admin/tab_admin/Lesson/UpdateDialog/UpdateSpeakingExerciseDialog.dart';
import 'package:zap/Admin/tab_admin/Lesson/UpdateDialog/UpdateWritingTopicDialog.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';

class EditLessonDialog extends StatefulWidget {
  final Lesson lesson;
  final List<String> skills;
  final VoidCallback onFetchData;
  final Function(Lesson) onEditLesson;

  const EditLessonDialog({
    super.key,
    required this.lesson,
    required this.skills,
    required this.onEditLesson,
    required this.onFetchData,
  });

  @override
  EditLessonDialogState createState() => EditLessonDialogState();
}

class EditLessonDialogState extends State<EditLessonDialog> {
  late String title;
  late String? selectedSkill;
  late String status;

  @override
  void initState() {
    super.initState();
    title = widget.lesson.id;
    selectedSkill = widget.lesson.skill;
    status = widget.lesson.status;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Chỉnh sửa bài học',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Tiêu đề bài học', (value) => title = value,
                  initialValue: title),
              const SizedBox(height: 12),
              _buildDropdown(
                'Kỹ năng',
                widget.skills,
                selectedSkill,
                (value) => selectedSkill = value,
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Trạng thái',
                ['Chưa kiểm tra', 'Đã kiểm tra', 'Lỗi chính tả'],
                status,
                (value) => status = value!,
              ),
              const SizedBox(height: 12),
              if (selectedSkill == 'Speaking') ...[
                ElevatedButton(
                  onPressed: () {
                    _showUpdateSpeakingExerciseDialog(
                        context, widget.onFetchData);
                  },
                  child: const Text('Chỉnh sửa bài tập Speaking'),
                ),
              ],
              if (selectedSkill == 'Grammar') ...[
                ElevatedButton(
                  onPressed: () {
                    _showUpdateGrammarExerciseDialog(
                        context, widget.onFetchData);
                  },
                  child: const Text('Chỉnh sửa bài tập Grammar'),
                ),
              ],
              if (selectedSkill == 'Writing') ...[
                ElevatedButton(
                  onPressed: () {
                    _showUpdateWritingTopicDialog(context, widget.onFetchData);
                  },
                  child: const Text('Chỉnh sửa bài tập Writing'),
                ),
              ],
              if (selectedSkill == 'Listening') ...[
                ElevatedButton(
                  onPressed: () {
                    _showUpdateListeningExerciseDialog(
                        context, widget.onFetchData);
                  },
                  child: const Text('Chỉnh sửa bài tập Listening'),
                ),
              ],
              if (selectedSkill == 'Reading') ...[
                ElevatedButton(
                  onPressed: () {
                    _showUpdateReadingExerciseDialog(
                        context, widget.onFetchData);
                  },
                  child: const Text('Chỉnh sửa bài tập Reading'),
                ),
              ]
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: _saveLesson,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Lưu',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],
    );
  }

  void _showUpdateReadingExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateReadingExerciseDialog(
          exercise: widget.lesson,
          onUpdate: (updatedLesson) {
            widget.onEditLesson(updatedLesson);
            onFetchData();
          },
        );
      },
    );
  }

  void _showUpdateSpeakingExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateSpeakingExerciseDialog(
          lesson: widget.lesson,
          onUpdate: (updatedLesson) {
            widget.onEditLesson(updatedLesson);
            onFetchData();
          },
        );
      },
    );
  }

  void _showUpdateGrammarExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateGrammarExerciseDialog(
          lesson: widget.lesson,
          onUpdate: (updatedLesson) {
            widget.onEditLesson(updatedLesson);
            onFetchData();
          },
        );
      },
    );
  }

  void _showUpdateWritingTopicDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateWritingTopicDialog(
          initialTopic: {
            'title': widget.lesson.title,
            'topic': widget.lesson.title,
            'category': widget.lesson.category,
          },
          onUpdateTopic: (updatedTopic) {
            onFetchData();
          },
        );
      },
    );
  }

  void _showUpdateListeningExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return UpdateListeningExerciseDialog(
          lesson: widget.lesson,
          onUpdate: (updatedLesson) {
            widget.onEditLesson(updatedLesson);
            onFetchData();
          },
        );
      },
    );
  }

  void _saveLesson() async {
    if (title.isEmpty || selectedSkill!.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đủ thông tin bài học!')),
      );
      return;
    }

    final updatedLesson = widget.lesson.copyWith(
      title: title,
      skill: selectedSkill,
      status: status,
    );

    try {
      await widget.onEditLesson(updatedLesson);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật bài học thành công!')),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi cập nhật bài học: $e')),
      );
    }
  }

  Widget _buildTextField(String label, Function(String) onChanged,
      {String? initialValue}) {
    return SizedBox(
      height: 40,
      child: TextField(
        autofillHints: null,
        controller: TextEditingController(text: initialValue),
        cursorColor: Color(0xFF1c49ff),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value,
      ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade500, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          filled: true,
          fillColor: Colors.grey[200],
        ),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 10)),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
