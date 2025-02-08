// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/pages/Study/Courses/widgets/course_content.dart';
import 'package:my_project/pages/Study/Courses/widgets/course_register_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CourseDetailPage extends StatefulWidget {
  final Map<String, dynamic> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  String? _currentUserId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    try {
      _currentUserId = await _getUserId();
    } catch (e) {
      _handleError('Lỗi tải thông tin người dùng', e);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<String?> _getUserId() async {
    if (kIsWeb) {
      return const FlutterSecureStorage().read(key: 'userId');
    } else {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('userId') ?? 'user1';
    }
  }

  void _handleError(String message, dynamic error) {
    if (kDebugMode) {
      print('$message: $error');
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  bool _checkUserRegistration(Map<String, dynamic> courseData) {
    if (courseData['registors'] == null) {
      return false;
    }
    if (courseData['registors'] is List) {
      return (courseData['registors'] as List).any((registor) {
        return registor['userId'] == _currentUserId;
      });
    }
    if (courseData['registors'] is Map) {
      return (courseData['registors'] as Map).containsKey(_currentUserId);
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
              color: const Color(0xFFE4E4E3),
              height: 1.0,
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    bool isRegistered = _currentUserId != null
        ? _checkUserRegistration(widget.course)
        : false;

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
            color: const Color(0xFFE4E4E3),
            height: 1.0,
          ),
        ),
      ),
      bottomNavigationBar: !isRegistered && _currentUserId != null
          ? CourseRegisterButton(currentUserId: _currentUserId!)
          : null,
      body: CourseContent(course: widget.course, isRegistered: isRegistered),
    );
  }
}
