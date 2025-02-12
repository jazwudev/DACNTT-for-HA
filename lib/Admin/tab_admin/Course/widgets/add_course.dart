import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/CourseModel.dart';
import 'package:my_project/Api/AdminService.dart';

class AddCourseDialog extends StatefulWidget {
  final Function() onCourseAdded;

  const AddCourseDialog({super.key, required this.onCourseAdded});

  @override
  _AddCourseDialogState createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();

  String _title = '';
  String _language = '';
  String _level = '';
  String _status = '';
  String _instructor = '';
  int? _enrolledStudents;
  String _category = '';
  String? _description;
  String? _duration;
  String? _price;
  final List<Lesson> _lessons = [];

  Future<void> _addCourse() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final course = Course(
        id: '',
        createdAt: DateTime.now().millisecondsSinceEpoch, // Đảm bảo là số nguyên
        description: _description ?? 'Không có mô tả',
        duration: _duration ?? 'Không có thời lượng',
        lessons: _lessons,
        level: _level,
        price: _price ?? 'Không có giá',
        title: _title,
        updatedAt: DateTime.now().millisecondsSinceEpoch, // Đảm bảo là số nguyên
        language: _language,
        status: _status,
        instructor: _instructor,
        enrolledStudents: _enrolledStudents,
        category: _category,
      );

    try {
      await _adminService.addCourse(course);
      
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Khóa học đã được thêm thành công!')),
      );

      Navigator.of(context).pop();
      widget.onCourseAdded();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi thêm khóa học: $e')),
      );
    }

    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm Khóa Học Mới'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trường nhập tiêu đề
              TextFormField(
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tiêu đề';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              // Trường nhập ngôn ngữ
              TextFormField(
                decoration: const InputDecoration(labelText: 'Ngôn ngữ'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập ngôn ngữ';
                  }
                  return null;
                },
                onSaved: (value) => _language = value!,
              ),
              // Trường nhập cấp độ
              TextFormField(
                decoration: const InputDecoration(labelText: 'Cấp độ'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập cấp độ';
                  }
                  return null;
                },
                onSaved: (value) => _level = value!,
              ),
              // Trường nhập trạng thái
              TextFormField(
                decoration: const InputDecoration(labelText: 'Trạng thái'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập trạng thái';
                  }
                  return null;
                },
                onSaved: (value) => _status = value!,
              ),
              // Trường nhập giảng viên
              TextFormField(
                decoration: const InputDecoration(labelText: 'Giảng viên'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập tên giảng viên';
                  }
                  return null;
                },
                onSaved: (value) => _instructor = value!,
              ),
              // Trường nhập danh mục
              TextFormField(
                decoration: const InputDecoration(labelText: 'Danh mục'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập danh mục';
                  }
                  return null;
                },
                onSaved: (value) => _category = value!,
              ),
              // Trường nhập mô tả
              TextFormField(
                decoration: const InputDecoration(labelText: 'Mô tả'),
                onSaved: (value) => _description = value,
              ),
              // Trường nhập thời lượng
              TextFormField(
                decoration: const InputDecoration(labelText: 'Thời lượng'),
                onSaved: (value) => _duration = value,
              ),
              // Trường nhập giá
              TextFormField(
                decoration: const InputDecoration(labelText: 'Giá'),
                onSaved: (value) => _price = value,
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
            child: const Text('Hủy'),
          ),

        TextButton(
          onPressed: _addCourse,
          child: const Text('Thêm'),
        ),
      ],
    );
  }
}