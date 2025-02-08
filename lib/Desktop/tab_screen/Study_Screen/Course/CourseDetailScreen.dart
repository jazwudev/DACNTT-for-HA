// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:my_project/Admin/tab_admin/Lesson/lesson_service.dart';
import 'package:my_project/Api/CourseService.dart';
import 'package:my_project/Api/PaymentService.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Course/LessonDetailWebPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final Map<String, dynamic> dummyCourse = {
    'id': 'course1',
    'title': 'Khóa học Flutter',
    'imageUrl': 'https://via.placeholder.com/600x250.png?text=Flutter+Course',
    'level': 'Cơ bản',
    'duration': '10 giờ',
    'price': '100000 VND',
    'lessons': [
      {'id': 'lesson1', 'title': 'Giới thiệu'},
      {'id': 'lesson2', 'title': 'Cài đặt Flutter'},
      {'id': 'lesson3', 'title': 'Hello World'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Course Detail',
      home: CourseDetailScreen(course: dummyCourse),
    );
  }
}

class CourseDetailScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const CourseDetailScreen({Key? key, required this.course}) : super(key: key);

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final _userService = UserService();
  final _lessonService = LessonService();
  final _paymentService = PaymentService();
  final _courseService = CourseService();

  Map<String, dynamic>? _userData;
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
        _userData = await _userService.getUserProfile(_currentUserId!);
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
        _buildSliverAppBar(courseData),
        SliverToBoxAdapter(
          child: _buildCourseContent(courseData, lessons),
        ),
      ],
    );
  }

  SliverAppBar _buildSliverAppBar(Map<String, dynamic> courseData) {
    return SliverAppBar(
      expandedHeight: 250.0,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          courseData['title'],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: _buildCourseHeaderImage(courseData),
      ),
      backgroundColor: Colors.deepPurple[400],
    );
  }

  Widget _buildCourseHeaderImage(Map<String, dynamic> courseData) {
    return CachedNetworkImage(
      imageUrl: courseData['imageUrl'] ??
          'https://via.placeholder.com/600x250.png?text=Course+Image',
      fit: BoxFit.cover,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.school, size: 100, color: Colors.white),
      ),
    );
  }

  Widget _buildCourseContent(
      Map<String, dynamic> courseData, List<dynamic> lessons) {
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
            _buildCourseDetailsCard(courseData),
            const SizedBox(height: 16),
            _buildLessonsList(lessons),
            const SizedBox(height: 16),
            _buildRegisterButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseDetailsCard(Map<String, dynamic> courseData) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.trending_up, 'Cấp độ',
                courseData['level'] ?? 'Không có cấp độ'),
            const Divider(),
            _buildDetailRow(Icons.timer, 'Thời lượng',
                courseData['duration'] ?? 'Không xác định'),
            const Divider(),
            _buildDetailRow(Icons.monetization_on, 'Giá',
                courseData['price'] ?? 'Miễn phí'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.deepPurple[400], size: 24),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const Spacer(),
        Text(value, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }

  Widget _buildLessonsList(List<dynamic> lessons) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: lessons.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          return ListTile(
            title: Text(
              lesson['title'] ?? 'Bài học không có tiêu đề',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing:
                Icon(Icons.chevron_right, color: Colors.deepPurple[400]),
            onTap: () => _navigateToLessonDetail(lesson),
          );
        },
      ),
    );
  }

  void _navigateToLessonDetail(Map<String, dynamic> lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonDetailWebPage(lessonData: lesson),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () => _handleRegisterCourse(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple[400],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding:
              const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        ),
        child: const Text(
          'Đăng ký khóa học',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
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

  void _handleRegisterCourse(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) =>
          _buildConfirmationDialog(parentContext, dialogContext),
    );
  }

  Widget _buildConfirmationDialog(
      BuildContext parentContext, BuildContext dialogContext) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: FractionallySizedBox(
        widthFactor: 0.5,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xác nhận đăng ký',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bạn có chắc chắn muốn đăng ký khóa học này không?',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _registerCourse(parentContext);
                    },
                    child: const Text(
                      'Đăng ký',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _registerCourse(BuildContext parentContext) async {
    try {
      showDialog(
        context: parentContext,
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

      Navigator.of(parentContext, rootNavigator: true).pop();


      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          _showSuccessSnackBar(parentContext,
              'Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!');
        } else {
          _showErrorSnackBar(parentContext, 'Không thể mở liên kết thanh toán');
        }
      } else {
        _showErrorSnackBar(parentContext, 'Không thể tạo liên kết thanh toán');
      }
    } catch (e) {
      Navigator.of(parentContext).pop();
      _showErrorSnackBar(
          parentContext, 'Đăng ký khóa học thất bại: ${e.toString()}');
    }
  }

  void _showSuccessSnackBar(BuildContext parentContext, String message) {
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorSnackBar(BuildContext parentContext, String message) {
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
