import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/CourseModel.dart';
import 'package:zap/Api/AdminService.dart';

class EditCourseDialog extends StatefulWidget {
  final Map<String, dynamic> course;
  final Function(Map<String, dynamic>) onSave;

  const EditCourseDialog({
    super.key,
    required this.course,
    required this.onSave,
  });

  @override
  State<EditCourseDialog> createState() => _EditCourseDialogState();
}

class _EditCourseDialogState extends State<EditCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();

  late final _titleController =
      TextEditingController(text: widget.course['title']);
  late final _languageController =
      TextEditingController(text: widget.course['language']);
  late final _levelController =
      TextEditingController(text: widget.course['level']);
  late final _statusController =
      TextEditingController(text: widget.course['status']);
  late final _instructorController =
      TextEditingController(text: widget.course['instructor']);
  late final _enrolledStudentsController = TextEditingController(
      text: widget.course['enrolledStudents']?.toString());
  late final _categoryController =
      TextEditingController(text: widget.course['category']);
  late final _descriptionController =
      TextEditingController(text: widget.course['description']);
  late final _priceController =
      TextEditingController(text: widget.course['price']);
  late final _durationController =
      TextEditingController(text: widget.course['duration']);

  @override
  void dispose() {
    _titleController.dispose();
    _languageController.dispose();
    _levelController.dispose();
    _statusController.dispose();
    _instructorController.dispose();
    _enrolledStudentsController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final updatedCourse = {
        'id': widget.course['id'],
        'title': _titleController.text,
        'language': _languageController.text,
        'level': _levelController.text,
        'status': _statusController.text,
        'instructor': _instructorController.text,
        'enrolledStudents': int.tryParse(_enrolledStudentsController.text) ?? 0,
        'category': _categoryController.text,
        'description': _descriptionController.text,
        'price': _priceController.text,
        'duration': _durationController.text,
        'createdAt': widget.course['createdAt'],
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      try {
        final course = Course.fromMap(updatedCourse);
        await _adminService.updateCourse(widget.course['id'], course);

        if (!mounted)
          return; // Corrected: use `mounted` to check if the widget is still in the tree.

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Khóa học đã được cập nhật thành công!')),
        );

        widget.onSave(updatedCourse);

        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted)
          return; // Corrected: check if the widget is mounted before using context.

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi cập nhật khóa học: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sửa khóa học'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Tên khóa học'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên khóa học';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _languageController,
                decoration: const InputDecoration(labelText: 'Ngôn ngữ'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập ngôn ngữ';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _levelController,
                decoration: const InputDecoration(labelText: 'Cấp độ'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập cấp độ';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _statusController,
                decoration: const InputDecoration(labelText: 'Trạng thái'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập trạng thái';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _instructorController,
                decoration: const InputDecoration(labelText: 'Giảng viên'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên giảng viên';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _enrolledStudentsController,
                decoration: const InputDecoration(labelText: 'Số học viên'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số học viên';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Danh mục'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập danh mục';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập mô tả';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Giá'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập giá';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: 'Thời lượng'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập thời lượng';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (!mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
