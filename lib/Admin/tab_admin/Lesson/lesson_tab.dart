import 'package:flutter/material.dart';
import 'package:zap/Admin/tab_admin/models/LessonModel.dart';
import 'package:zap/Api/AdminService.dart';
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
  List<Lesson> filteredLessons = [];
  String _selectedSkill = 'Listening';
  String _searchQuery = '';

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
      _applyFilters();
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load data: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    setState(() {
      filteredLessons = lessons.where((lesson) {
        final matchesSkill =
            _selectedSkill == 'All' || lesson.skill == _selectedSkill;
        final matchesSearch =
            lesson.title.toLowerCase().contains(_searchQuery.toLowerCase());
        return matchesSkill && matchesSearch;
      }).toList();
    });
  }

  void _onSearchChanged(String newQuery) {
    setState(() {
      _searchQuery = newQuery;
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff5f5f5),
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
                    _applyFilters();
                  });
                },
                onSearchChanged: _onSearchChanged,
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
                      lessons: filteredLessons,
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
              if (mounted) {
                setState(() {
                  lessons.add(newLesson);
                  _applyFilters();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Bài học đã được thêm thành công.')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi khi thêm bài học: $e')),
                );
              }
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
          onFetchData: _fetchData,
          lesson: filteredLessons[index],
          skills: const [
            'Reading',
            'Listening',
            'Speaking',
            'Writing',
            'Grammar',
            'Kiểm tra',
          ],
          onEditLesson: (updatedLesson) async {
            try {
              if (mounted) {
                setState(() {
                  final lessonIndex = lessons.indexOf(filteredLessons[index]);
                  lessons[lessonIndex] = updatedLesson;
                  _applyFilters();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Bài học đã được cập nhật thành công.')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi khi cập nhật bài học: $e')),
                );
              }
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
          lesson: filteredLessons[index],
          onSave: (updatedContent) async {
            try {
              if (mounted) {
                _fetchData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'Nội dung bài học đã được cập nhật thành công.')),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi khi cập nhật nội dung: $e')),
                );
              }
            }
          },
        );
      },
    );
  }

  void _deleteLesson(int index) async {
    try {
      final lesson = filteredLessons[index];
      await AdminService.deleteExercise(lesson.skill ?? 'Unknown', lesson.id);
      setState(() {
        lessons.removeWhere((l) => l.id == lesson.id);
        _applyFilters();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bài học đã được xóa thành công.')),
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

  void _viewLessonDetails(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ViewLessonDetailsDialog(
          lesson: filteredLessons[index],
        );
      },
    );
  }
}
