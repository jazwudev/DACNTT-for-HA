import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Admin/tab_admin/Course/widgets/ViewCourseDialog.dart';
import 'package:my_project/Admin/tab_admin/Course/widgets/add_course.dart';
import 'package:my_project/Admin/tab_admin/Course/widgets/course_table.dart';
import 'package:my_project/Admin/tab_admin/Course/widgets/course_header.dart';
import 'package:my_project/Admin/tab_admin/Course/widgets/edit_course_dialog.dart';
import 'package:my_project/Admin/tab_admin/models/CourseModel.dart';
import 'package:my_project/Api/AdminService.dart';

class CoursesTab extends StatefulWidget {
  const CoursesTab({super.key});

  @override
  State<CoursesTab> createState() => _CoursesTabState();
}

class _CoursesTabState extends State<CoursesTab> {
  List<Map<String, dynamic>> courses = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  Future<void> _fetchCourses() async {
    try {
      List<Course> courseList = await AdminService().getAllCourses();
      if (mounted) {
        setState(() {
          courses = courseList.map((course) => course.toMap()).toList();
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Lỗi khi lấy dữ liệu: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi tải dữ liệu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _addCourse() {
    showDialog(
      context: context,
      builder: (context) {
        return AddCourseDialog(
          onCourseAdded: _fetchCourses,
        );
      },
    );
  }

  void _editCourse(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return EditCourseDialog(
          course: courses[index],
          onSave: (updatedCourse) {
            setState(() {
              courses[index] = updatedCourse;
            });
          },
        );
      },
    );
  }

  void _deleteCourse(int index) async {
    final courseId = courses[index]['id'];

    setState(() {
      courses.removeAt(index);
    });

    try {
      await AdminService().deleteCourse(courseId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Khóa học đã được xóa thành công!')),
        );
      }
    } catch (e) {
      setState(() {
        courses.insert(index, {'id': courseId});
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi xóa khóa học: $e')),
        );
      }
    }
  }

  void _viewCourseDetails(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return ViewCourseDialog(course: courses[index]);
      },
    );
  }

  List<Map<String, dynamic>> _filterCourses() {
    return courses.where((course) {
      final matchesCategory = _selectedCategory == 'All' || course['level'] == _selectedCategory;
      final matchesSearch = course['title'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCourses = _filterCourses();

    return Scaffold(
      backgroundColor: Color(0xfff5f5f5),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CourseHeader(
              selectedCategory: _selectedCategory,
              onCategoryChanged: (newValue) {
                setState(() {
                  _selectedCategory = newValue;
                });
              },
              onSearchChanged: (query) {
                setState(() {
                  _searchQuery = query;
                });
              },
            ),
            Expanded(
              child: CourseTable(
                courses: filteredCourses,
                selectedCategory: _selectedCategory,
                onEdit: _editCourse,
                onDelete: _deleteCourse,
                onToggleStatus: (index) {},
                onViewDetails: _viewCourseDetails,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCourse,
        child: const Icon(Icons.add),
      ),
    );
  }
}