import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Lesson/AddDialog/AddGrammarExerciseDialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/AddDialog/AddListeningExerciseDialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/AddDialog/AddReadingExerciseDialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/AddDialog/AddSpeakingExerciseDialog.dart';
import 'package:my_project/Admin/tab_admin/Lesson/AddDialog/AddWritingTopicDialog.dart';
import 'package:uuid/uuid.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

class AddLessonDialog extends StatefulWidget {
  final List<String> skills;
  final Function(Lesson) onAddLesson;
  final VoidCallback onFetchData;

  const AddLessonDialog({
    super.key,
    required this.skills,
    required this.onAddLesson,
    required this.onFetchData,
  });

  @override
  _AddLessonDialogState createState() => _AddLessonDialogState();
}

class _AddLessonDialogState extends State<AddLessonDialog> {
  late String title;
  late String level;
  late String selectedSkill;
  late String status;
  late String instructions;
  late String questionType;
  late String questionText;
  late String answer;

  final Uuid _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    title = '';
    level = '';
    selectedSkill = widget.skills.first;
    status = 'Chưa kiểm tra';
    instructions = '';
    questionType = '';
    questionText = '';
    answer = '';
  }

  @override
  Widget build(BuildContext context) {
    final ButtonStyle commonButtonStyle = ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.blue,
      textStyle: const TextStyle(fontSize: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      minimumSize: const Size(0, 40),
    );

    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Thêm bài học mới',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Tiêu đề bài học', (value) => title = value),
              const SizedBox(height: 12),
              _buildDropdown(
                'Kỹ năng',
                widget.skills,
                selectedSkill,
                (value) {
                  setState(() {
                    selectedSkill = value!;
                  });
                },
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Trạng thái',
                ['Chưa kiểm tra', 'Đã kiểm tra', 'Lỗi chính tả'],
                status,
                (value) => setState(() {
                  status = value!;
                }),
              ),
              const SizedBox(height: 12),
              if (selectedSkill == 'Grammar') ...[
                ElevatedButton(
                  style: commonButtonStyle,
                  onPressed: () {
                    _showAddGrammarExerciseDialog(context, widget.onFetchData);
                  },
                  child: const Text('Thêm bài tập Grammar'),
                ),
              ],
              if (selectedSkill == 'Speaking') ...[
                ElevatedButton(
                  style: commonButtonStyle,
                  onPressed: () {
                    _showAddSpeakingExerciseDialog(context, widget.onFetchData);
                  },
                  child: const Text('Thêm bài tập Speaking'),
                ),
              ],
              if (selectedSkill == 'Writing') ...[
                ElevatedButton(
                  style: commonButtonStyle,
                  onPressed: () {
                    _showAddWritingTopicDialog(context, widget.onFetchData);
                  },
                  child: const Text('Thêm bài tập Writing'),
                ),
              ],
              if (selectedSkill == 'Listening') ...[
                ElevatedButton(
                  style: commonButtonStyle,
                  onPressed: () {
                    _showAddListeningTopicDialog(context, widget.onFetchData);
                  },
                  child: const Text('Thêm bài tập Listening'),
                ),
              ],
              if (selectedSkill == 'Reading') ...[
                ElevatedButton(
                  style: commonButtonStyle,
                  onPressed: () {
                    _showAddReadingExerciseDialog(context, widget.onFetchData);
                  },
                  child: const Text('Thêm bài tập Reading'),
                ),
              ],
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
          onPressed: () async {
            if (title.isEmpty || selectedSkill.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vui lòng nhập đủ thông tin!')),
              );
              return;
            }

            final newLesson = Lesson(
              id: _uuid.v4(),
              level: level,
              transcript: '',
              title: title,
              skill: selectedSkill,
              status: status,
              content: LessonContent(
                video: '',
                exercises: {},
                images: [],
                errors: [],
              ),
            );

            await widget.onAddLesson(newLesson);
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: const Size(0, 40),
          ),
          child: const Text(
            'Thêm',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],

    );
  }

  _showAddReadingExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return AddReadingExerciseDialog(
          onAddExercise: (exerciseData) {
            onFetchData();
          },
        );
      },
    );
  }

  void _showAddGrammarExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return AddGrammarExerciseDialog(
          onAddExercise: (exerciseData) {
            onFetchData();
          },
        );
      },
    );
  }

  void _showAddSpeakingExerciseDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return AddSpeakingExerciseDialog(
          onAddExercise: (exerciseData) {
            onFetchData();
          },
        );
      },
    );
  }

  void _showAddWritingTopicDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return AddWritingTopicDialog(
          onAddTopic: (topicData) {
            onFetchData();
          },
        );
      },
    );
  }

  void _showAddListeningTopicDialog(
      BuildContext context, VoidCallback onFetchData) {
    showDialog(
      context: context,
      builder: (context) {
        return AddListeningExerciseDialog(
          onAddExercise: (topicData) {
            onFetchData();
          },
        );
      },
    );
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

  Widget _buildDropdown(String label, List<String> items, String value,
      ValueChanged<String?> onChanged) {
    return SizedBox(
      height: 40,
      child: DropdownButtonFormField<String>(
        dropdownColor: Colors.white,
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
          fillColor: Colors.white,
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
