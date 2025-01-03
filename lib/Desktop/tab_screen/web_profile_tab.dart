// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/SignInForm.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WebProfileTab extends StatefulWidget {
  const WebProfileTab({super.key});

  @override
  State<WebProfileTab> createState() => _WebProfileTabState();
}

class _WebProfileTabState extends State<WebProfileTab> {
  late Future<Map<String, dynamic>> _userInfo;

  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();
  }

  Future<Map<String, dynamic>> _loadUserInfo() async {
    try {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      String? userId = await secureStorage.read(key: 'userId');
      if (userId == null) {
        throw 'User not found';
      }
      // Gọi API để lấy thông tin user
      return await UserService().getUserProfile(userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      rethrow;
    }
  }

Future<void> _logout() async {
  try {
    const FlutterSecureStorage secureStorage = FlutterSecureStorage();
    await secureStorage.delete(key: 'userId');
    await secureStorage.write(key: 'isLoggedIn', value: 'false');
    await secureStorage.delete(key: 'token');
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const SignInForm()),
    );
  } catch (e) {
    if (kDebugMode) {
      print('Error logging out: $e');
    }
  }
}


  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return FutureBuilder<Map<String, dynamic>>(
      future: _userInfo,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return 
                                            ElevatedButton(
                                    onPressed: _logout,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text('Đăng xuất'),
                                  );
          // Center(
          //   child: Text(
          //     'Lỗi khi tải thông tin người dùng: ${snapshot.error}',
          //     style: const TextStyle(color: Colors.red),
          //   ),
          // );
        } else if (snapshot.hasData) {
          final userInfo = snapshot.data!;
          return _buildProfileScreen(width, userInfo);
        } else {
          return const Center(
              child: Text('Không tìm thấy thông tin người dùng'));
        }
      },
    );
  }

  Widget _buildProfileScreen(double width, Map<String, dynamic> userInfo) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    left: BorderSide(color: Color(0xffe5e5e5), width: 2.0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar và thông tin cá nhân
                            Center(
                              child: Column(
                                children: [
                                  const CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.blueAccent,
                                    child: Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    userInfo['displayName'] ??
                                        'Tên không xác định',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    userInfo['email'] ?? 'Email không xác định',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Nút đăng xuất
                                  ElevatedButton(
                                    onPressed: _logout,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    child: const Text('Đăng xuất'),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 32, thickness: 1),

                            // Thành tích
                            const Text(
                              'Thành tích',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: List.generate(
                                5,
                                (index) => Column(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.blue.withOpacity(0.1),
                                      ),
                                      child: const Icon(
                                        Icons.star,
                                        color: Colors.blue,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Hạng ${index + 1}'),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 32, thickness: 1),

                            // Lịch học tập
                            const Text(
                              'Lịch học tập',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 400,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Center(
                                child: Text(
                                  'Lịch học sẽ được hiển thị ở đây',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
                  children: [
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {
                        if (kDebugMode) {
                          print('Button pressed');
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {
                        if (kDebugMode) {
                          print('Button pressed');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
