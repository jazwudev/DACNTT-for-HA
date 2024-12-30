import 'package:flutter/material.dart';

class AddCourseDialog extends StatefulWidget {
  final Future<List> lessons;
  final GlobalKey<FormState> formKey;
  final Function(String, String, String, String, String, List<String>) onAddCourse;

  const AddCourseDialog({
    super.key,
    required this.lessons,
    required this.formKey,
    required this.onAddCourse,
  });

  @override
  // ignore: library_private_types_in_public_api
  _AddCourseDialogState createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  String courseName = '';
  String courseDescription = '';
  String courseLevel = 'Beginner';
  String coursePrice = 'Free';
  String courseDuration = '30 days';
  List<String> selectedLessons = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Course'),
      content: Form(
        key: widget.formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(
                label: 'Course Name',
                onChanged: (value) => courseName = value,
                validator: (value) => value!.isEmpty ? 'Please enter course name' : null,
              ),
              _buildTextField(
                label: 'Description',
                onChanged: (value) => courseDescription = value,
                validator: (value) => value!.isEmpty ? 'Please enter description' : null,
              ),
              _buildTextField(
                label: 'Course Level',
                onChanged: (value) => courseLevel = value,
                validator: (value) => value!.isEmpty ? 'Please enter course level' : null,
              ),
              _buildTextField(
                label: 'Course Price',
                onChanged: (value) => coursePrice = value,
                validator: (value) => value!.isEmpty ? 'Please enter course price' : null,
              ),
              _buildTextField(
                label: 'Course Duration',
                onChanged: (value) => courseDuration = value,
                validator: (value) => value!.isEmpty ? 'Please enter course duration' : null,
              ),
              const SizedBox(height: 10),
              const Text('Select Lessons'),
              _buildLessonSelector(),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitCourse,
                child: const Text('Add Course'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required Function(String) onChanged,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _buildLessonSelector() {
    return FutureBuilder<List>(
      future: widget.lessons,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No lessons available.');
        } else {
          var lessonList = snapshot.data!;
          return Column(
            children: lessonList.map((lesson) {
              return CheckboxListTile(
                title: Text(lesson['title'] ?? 'Untitled Lesson'),
                value: selectedLessons.contains(lesson['id']),
                onChanged: (bool? value) {
                  setState(() {
                    if (value == true) {
                      selectedLessons.add(lesson['id']);
                    } else {
                      selectedLessons.remove(lesson['id']);
                    }
                  });
                },
              );
            }).toList(),
          );
        }
      },
    );
  }

  void _submitCourse() {
    if (widget.formKey.currentState!.validate()) {
      widget.onAddCourse(
        courseName,
        courseDescription,
        courseLevel,
        coursePrice,
        courseDuration,
        selectedLessons,
      );
    }
  }
}