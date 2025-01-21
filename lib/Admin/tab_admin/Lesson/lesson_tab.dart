import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/models/LessonModel.dart';
import 'lesson_service.dart';
import 'lesson_table.dart';
import 'lesson_charts.dart';
import 'lesson_header.dart';
import 'add_lesson_dialog.dart';
import 'edit_lesson_dialog.dart';
import 'view_lesson_details_dialog.dart';
import 'manage_content_dialog.dart';

class LessonTab extends StatefulWidget {
  const LessonTab({super.key});

  @override
  State<LessonTab> createState() => _LessonTabState();
}

class _LessonTabState extends State<LessonTab> {
  String _errorMessage = '';
  bool _isLoading = true;
  List<Lesson> lessons = [];
  String _selectedSkill = 'Listening';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final lessonService = LessonService();
      lessons = await lessonService.fetchAllLessons();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              LessonHeader(
                selectedSkill: _selectedSkill,
                onSkillChanged: (newValue) {
                  setState(() {
                    _selectedSkill = newValue;
                  });
                },
              ),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_errorMessage.isNotEmpty)
                Center(
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              else
                Column(
                  children: [
                    LessonCharts(lessons: lessons),
                    const SizedBox(height: 16),
                    LessonTable(
                      lessons: lessons,
                      selectedSkill: _selectedSkill,
                      onEditLesson: _editLesson,
                      onDeleteLesson: _deleteLesson,
                      onViewLessonDetails: _viewLessonDetails,
                      onManageContent: _manageContent,
                      onFetchData: _fetchData,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addLesson,
        child: const Icon(Icons.add),
      ),
    );
  }

void _addLesson() {
  showDialog(
    context: context,
    builder: (context) {
      return AddLessonDialog(
        onFetchData: _fetchData,
        skills: const [
          'Reading',
          'Listening',
          'Speaking',
          'Writing',
          'Grammar',
          'Kiểm tra',
        ],
        onAddLesson: (newLesson) async {
          try {
            setState(() {
              lessons.add(newLesson);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Bài học đã được thêm thành công.')),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lỗi khi thêm bài học: $e')),
            );
          }
        },
      );
    },
  );
}

  void _editLesson(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return EditLessonDialog(
          lesson: lessons[index],
          skills: const [
            'Reading',
            'Listening',
            'Speaking',
            'Writing',
            'Grammar',
            'Kiểm tra',
          ],
          onSave: (updatedLesson) async {
            try {
              _fetchData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bài học đã được cập nhật thành công.')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Lỗi khi cập nhật bài học: $e')),
              );
            }
          },
        );
      },
    );
  }

  void _manageContent(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ManageContentDialog(
          lesson: lessons[index],
          onSave: (updatedContent) async {
            try {
              _fetchData(); // Làm mới dữ liệu sau khi cập nhật nội dung thành công
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nội dung bài học đã được cập nhật thành công.')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Lỗi khi cập nhật nội dung: $e')),
              );
            }
          },
        );
      },
    );
  }

  void _deleteLesson(int index) async {
    try {
      _fetchData(); // Làm mới dữ liệu sau khi xóa thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bài học đã được xóa thành công.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi xóa bài học: $e')),
      );
    }
  }

  void _viewLessonDetails(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ViewLessonDetailsDialog(
          lesson: lessons[index],
        );
      },
    );
  }
}