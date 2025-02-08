// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/PaymentService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Course/widgets/course_details_card.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Course/widgets/course_header.dart';
import 'package:my_project/pages/Study/Lessons/LessonDetailPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/confirmation_dialog.dart';
import 'widgets/lessons_list.dart';
import 'widgets/register_button.dart';

class CourseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final _paymentService = PaymentService();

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
      if (_currentUserId != null) {
      }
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

  @override
  Widget build(BuildContext context) {
    final courseData = widget.course;
    final lessons = courseData['lessons'] ?? [];

    if (lessons.isEmpty) {
      return _buildEmptyCoursePage(courseData['title']);
    }

    return Scaffold(
      body: _isLoading
          ? _buildLoadingScreen()
          : _buildCourseDetailView(courseData, lessons),
    );
  }

  Widget _buildLoadingScreen() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
      ),
    );
  }

  Widget _buildCourseDetailView(
      Map<String, dynamic> courseData, List<dynamic> lessons) {
    return CustomScrollView(
      slivers: [
        CourseHeader(courseData: courseData),
        SliverToBoxAdapter(
          child: _buildCourseContent(courseData, lessons),
        ),
      ],
    );
  }

Widget _buildCourseContent(Map<String, dynamic> courseData, List<dynamic> lessons) {
  bool isUserRegistered = _checkUserRegistration(courseData);

  return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CourseDetailsCard(courseData: courseData),
            const SizedBox(height: 16),

            if (isUserRegistered)
              LessonsList(
                lessons: lessons,
                onLessonTap: _navigateToLessonDetail,
              )
            else 
              RegisterButton(
                onRegister: () => _handleRegisterCourse(context),
              ),
          ],
        ),
      ),
    );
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

  void _navigateToLessonDetail(Map<String, dynamic> lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonDetailPage(lessonData: lesson),
      ),
    );
  }

  Scaffold _buildEmptyCoursePage(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
      ),
      body: const Center(
        child: Text('Không có bài học nào.'),
      ),
    );
  }

  void _handleRegisterCourse(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: 'Xác nhận đăng ký',
        message: 'Bạn có chắc chắn muốn đăng ký khóa học này không?',
        onConfirm: () {
          Navigator.pop(dialogContext);
          _registerCourse(context);
        },
      ),
    );
  }

  void _registerCourse(BuildContext context) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      if (_currentUserId == null) {
        throw Exception('Vui lòng đăng nhập để đăng ký khóa học');
      }

      final paymentResult = await _paymentService.createPayment(
        amount: int.parse(widget.course['price']
            .replaceAll(RegExp(r'[^0-9]'), '')),
        orderInfo: 'Đăng ký khóa học ${widget.course['title']}',
        userId: _currentUserId!,
        type: 'course',
        itemId: widget.course['id'],
      );

      Navigator.of(context, rootNavigator: true).pop();

      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          _showSuccessSnackBar(context,
              'Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!');
        } else {
          _showErrorSnackBar(context, 'Không thể mở liên kết thanh toán');
        }
      } else {
        _showErrorSnackBar(context, 'Không thể tạo liên kết thanh toán');
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorSnackBar(
          context, 'Đăng ký khóa học thất bại: ${e.toString()}');
    }
  }

  void _showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
