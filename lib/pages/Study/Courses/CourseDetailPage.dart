// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:zap/pages/Study/Courses/widgets/course_content.dart';
import 'package:zap/pages/Study/Courses/widgets/course_register_button.dart';

class CourseDetailPage extends StatefulWidget {
  final Map<String, dynamic> course;
  final String? userId;
  const CourseDetailPage({super.key, required this.course, required this.userId});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
      });
    });
  }

  bool _checkUserRegistration(Map<String, dynamic> courseData) {
    if (courseData['registors'] == null) {
      return false;
    }
    if (courseData['registors'] is List) {
      return (courseData['registors'] as List).any((registor) {
        return registor['userId'] == widget.userId;
      });
    }
    if (courseData['registors'] is Map) {
      return (courseData['registors'] as Map).containsKey(widget.userId);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.course['title'] ?? 'Unknown Course'),
          backgroundColor: Colors.white,
          elevation: 1.0,
          iconTheme: const IconThemeData(color: Colors.black87),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0),
            child: Container(
              color: Color(0xFFE4E4E3),
              height: 1.0,
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    bool isRegistered =
        widget.userId != null ? _checkUserRegistration(widget.course) : false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.course['title'] ?? 'Unknown Course',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1.0,
        iconTheme: const IconThemeData(color: Colors.black87),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Color(0xFFE4E4E3),
            height: 1.0,
          ),
        ),
      ),
      bottomNavigationBar: !isRegistered && widget.userId != null
          ? CourseRegisterButton(currentUserId: widget.userId!)
          : null,
      body: CourseContent(course: widget.course, isRegistered: isRegistered),
    );
  }
}
