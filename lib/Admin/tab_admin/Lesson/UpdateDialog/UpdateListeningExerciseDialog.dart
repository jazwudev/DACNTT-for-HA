import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';

class UpdateListeningExerciseDialog extends StatefulWidget {
  final Lesson lesson;
  final Function(Lesson) onUpdate;

  const UpdateListeningExerciseDialog({
    super.key,
    required this.lesson,
    required this.onUpdate,
  });

  @override
  UpdateListeningExerciseDialogState createState() =>
      UpdateListeningExerciseDialogState();
}

class UpdateListeningExerciseDialogState
    extends State<UpdateListeningExerciseDialog> {
  late String title;
  late String level;
  late String transcript;
  late Map<String, dynamic> exercises;
  late Map<String, dynamic> answers;
  final FocusNode _titleFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    title = widget.lesson.title;
    level = widget.lesson.level;
    transcript = widget.lesson.transcript;
    exercises = Map<String, dynamic>.from(
        widget.lesson.listeningExercise?['exercises'] ?? {});

    answers = Map<String, dynamic>.from(
        widget.lesson.listeningExercise?['answers'] ?? {});
  }

  @override
  void dispose() {
    _titleFocusNode.dispose(); // Đảm bảo giải phóng FocusNode
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Chỉnh sửa bài tập Listening',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField('Tiêu đề', (value) => title = value,
                initialValue: title, focusNode: _titleFocusNode),
            const SizedBox(height: 12),
            _buildTextField('Cấp độ', (value) => level = value,
                initialValue: level, focusNode: _titleFocusNode),
            const SizedBox(height: 12),
            _buildTextField('Chuyển ngữ', (value) => transcript = value,
                initialValue: transcript, focusNode: _titleFocusNode),
            const SizedBox(height: 12),
            _buildExerciseSection(
              title: 'Discussion',
              children: [
                _buildTextField(
                  'Câu hỏi thảo luận (phân cách bằng dấu phẩy)',
                  focusNode: _titleFocusNode,
                  (value) {
                    exercises['discussion'] = {'questions': value.split(',')};
                  },
                  initialValue:
                      exercises['discussion']?['questions']?.join(','),
                ),
              ],
            ),
            _buildExerciseSection(
              title: 'Gap Fill',
              children: [
                _buildTextField(
                  'Hướng dẫn Điền từ',
                  focusNode: _titleFocusNode,
                  (value) {
                    exercises['gap_fill'] = {
                      ...?exercises['gap_fill'],
                      'instructions': value
                    };
                  },
                  initialValue: exercises['gap_fill']?['instructions'],
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  'Câu hỏi Điền từ (phân cách bằng dấu phẩy)',
                  focusNode: _titleFocusNode,
                  (value) {
                    exercises['gap_fill'] = {
                      ...?exercises['gap_fill'],
                      'questions': value.split(',')
                    };
                  },
                  initialValue: exercises['gap_fill']?['questions']?.join(','),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  'Hộp từ Điền từ (phân cách bằng dấu phẩy)',
                  focusNode: _titleFocusNode,
                  (value) {
                    exercises['gap_fill'] = {
                      ...?exercises['gap_fill'],
                      'word_box': value.split(',')
                    };
                  },
                  initialValue: exercises['gap_fill']?['word_box']?.join(','),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  'Đáp án Điền từ (phân cách bằng dấu phẩy)',
                  focusNode: _titleFocusNode,
                  (value) {
                    answers['gap_fill'] = value.split(',');
                  },
                  initialValue: answers['gap_fill']?.join(','),
                ),
              ],
            ),
            _buildExerciseSection(
              title: 'Matching',
              children: [
                _buildTextField(
                  'Hướng dẫn Ghép nghĩa',
                  (value) {
                    exercises['matching'] = {
                      ...?exercises['matching'],
                      'instructions': value
                    };
                  },
                  initialValue: exercises['matching']?['instructions'],
                  focusNode: _titleFocusNode,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  'Danh sách từ Ghép nghĩa (phân cách bằng dấu phẩy)',
                  (value) {
                    exercises['matching'] = {
                      ...?exercises['matching'],
                      'words': value.split(',')
                    };
                  },
                  initialValue: exercises['matching']?['words']?.join(','),
                  focusNode: _titleFocusNode,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  'Đáp án Ghép nghĩa (phân cách bằng dấu phẩy)',
                  (value) {
                    answers['matching'] = value.split(',');
                  },
                  initialValue: answers['matching']?.join(','),
                  focusNode: _titleFocusNode,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: _saveExercise,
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

  Widget _buildExerciseSection(
      {required String title, required List<Widget> children}) {
    return ExpansionTile(
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
      children: children,
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged,
      {String? initialValue, FocusNode? focusNode}) {
    return TextFormField(
      initialValue: initialValue,
      focusNode: focusNode,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onChanged: onChanged,
    );
  }

  void _saveExercise() async {
    final currentListeningExercise = widget.lesson.listeningExercise ?? {};
    final updatedFields = <String, dynamic>{};

    if (title != currentListeningExercise['title']) {
      updatedFields['title'] = title;
    }
    if (level != currentListeningExercise['level']) {
      updatedFields['level'] = level;
    }
    if (transcript != currentListeningExercise['transcript']) {
      updatedFields['transcript'] = transcript;
    }
    if (exercises != currentListeningExercise['exercises']) {
      updatedFields['exercises'] = exercises;
    }
    if (answers != currentListeningExercise['answers']) {
      updatedFields['answers'] = answers;
    }

    if (updatedFields.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không có thay đổi nào để cập nhật')),
        );
      }
      return;
    }

    try {
      final updatedListeningExercise = {
        ...currentListeningExercise,
        ...updatedFields,
      };

      final updatedLesson = widget.lesson.copyWith(
        listeningExercise: updatedListeningExercise,
      );

      widget.onUpdate(updatedLesson);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Cập nhật bài tập Listening thành công')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }
}
