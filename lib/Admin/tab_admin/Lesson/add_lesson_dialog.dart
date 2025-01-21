import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';

class AddLessonDialog extends StatefulWidget {
  final List<String> skills;
  final Function(Lesson) onAddLesson;

  const AddLessonDialog({
    super.key,
    required this.skills,
    required this.onAddLesson,
  });

  @override
  _AddLessonDialogState createState() => _AddLessonDialogState();
}

class _AddLessonDialogState extends State<AddLessonDialog> {
  late String title;
  late String selectedSkill;
  late String status;

  @override
  void initState() {
    super.initState();
    title = '';
    selectedSkill = widget.skills.first;
    status = 'Chưa kiểm tra';
  }

  @override
  Widget build(BuildContext context) {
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
                (value) => selectedSkill = value!,
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                'Trạng thái',
                ['Chưa kiểm tra', 'Đã kiểm tra', 'Lỗi chính tả'],
                status,
                (value) => status = value!,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text(
            'Hủy',
            style: TextStyle(fontSize: 12, color: Colors.red),
          ),
        ),
        OutlinedButton(
          onPressed: () {
            final newLesson = Lesson(
              title: title,
              skill: selectedSkill,
              status: status,
              content: LessonContent(
                video: '',
                exercises: [],
                images: [],
                errors: [],
              ),
            );
            widget.onAddLesson(newLesson);
            Navigator.of(context).pop();
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.blue),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Thêm',
            style: TextStyle(fontSize: 12, color: Colors.blue),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, Function(String) onChanged, {String? initialValue}) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: TextEditingController(text: initialValue),
        cursorColor: const Color(0xFF1c49ff),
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
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          isDense: true,
          hintStyle: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        style: const TextStyle(fontSize: 10),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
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
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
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