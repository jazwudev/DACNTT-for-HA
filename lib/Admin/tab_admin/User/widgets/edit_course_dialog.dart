// edit_course_dialog.dart
import 'package:flutter/material.dart';

class EditCourseDialog extends StatefulWidget {
  final Map<String, dynamic> course;
  final Function(Map<String, dynamic>) onSave;

  const EditCourseDialog({
    Key? key,
    required this.course,
    required this.onSave,
  }) : super(key: key);

  @override
  _EditCourseDialogState createState() => _EditCourseDialogState();
}

class _EditCourseDialogState extends State<EditCourseDialog> {
  late String name;
  late String language;
  late String level;
  late String status;
  late String instructor;
  late String category;

  @override
  void initState() {
    super.initState();
    name = widget.course['name'];
    language = widget.course['language'];
    level = widget.course['level'];
    status = widget.course['status'];
    instructor = widget.course['instructor'];
    category = widget.course['category'];
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      contentPadding: const EdgeInsets.all(20),
      title: const Text(
        'Chỉnh sửa khóa học',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField('Tên khóa học', (value) => name = value, initialValue: name),
                    const SizedBox(height: 12),
                    _buildTextField('Ngôn ngữ', (value) => language = value, initialValue: language),
                    const SizedBox(height: 12),
                    _buildTextField('Giảng viên', (value) => instructor = value, initialValue: instructor),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDropdown(
                      'Cấp độ',
                      ['Cơ bản', 'Trung cấp', 'Nâng cao'],
                      level,
                      (value) => level = value!,
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      'Trạng thái',
                      ['Đang hoạt động', 'Sắp ra mắt', 'Đã ẩn'],
                      status,
                      (value) => status = value!,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField('Danh mục', (value) => category = value, initialValue: category),
                  ],
                ),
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
            widget.onSave({
              'name': name,
              'language': language,
              'level': level,
              'status': status,
              'instructor': instructor,
              'category': category,
            });
            Navigator.of(context).pop();
          },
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