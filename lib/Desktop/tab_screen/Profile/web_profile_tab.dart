// lib/Desktop/tab_screen/Profile/web_profile_tab.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/Achievements.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/CustomStatistics.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/NotificationWidget.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/ProfileService.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/StreakWidget.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/StudySchedule.dart';
import 'package:zap/Desktop/tab_screen/Profile/widgets/UserProfileHeader.dart';

class WebProfileTab extends StatefulWidget {
  const WebProfileTab({super.key});

  @override
  State<WebProfileTab> createState() => _WebProfileTabState();
}

class _WebProfileTabState extends State<WebProfileTab> {
  late Future<Map<String, dynamic>> _userInfo;
  String? userId;
  final ProfileService _profileService = ProfileService();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  Uint8List? _webImage;
  dynamic _imageFile;
  late Future<Map<String, dynamic>> _attendanceHistory;

  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();
    _attendanceHistory = _loadAttendanceHistory();
  }

  Future<Map<String, dynamic>> _loadAttendanceHistory() async {
    try {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      String? userId = await secureStorage.read(key: 'userId');
      if (userId == null) {
        throw 'User not found';
      }
      return await UserService.getAttendanceHistory(userId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading attendance history: $e');
      }
      rethrow;
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _loadUserInfo() async {
    try {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      String? retrievedUserId = await secureStorage.read(key: 'userId');
      setState(() {
        userId = retrievedUserId;
      });
      if (retrievedUserId == null) {
        throw 'User not found';
      }
      return await UserService().getUserProfile(retrievedUserId);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      rethrow;
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      if (kIsWeb) {
        final XFile? image =
            await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          final bytes = await image.readAsBytes();
          setState(() {
            _imageFile = bytes;
          });
          await _uploadImage();
        }
      } else {
        final XFile? image =
            await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          setState(() {
            _imageFile = File(image.path);
          });
          await _uploadImage();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi chọn ảnh: $e')),
      );
    }
  }

  Future<void> _uploadImage() async {
    try {
      bool success = await UserService().uploadAvatar(_imageFile);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật avatar thành công!')),
        );
        setState(() {
          _userInfo = _loadUserInfo();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật avatar thất bại!')),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading image: $e');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi tải ảnh lên: $e')),
      );
    }
  }

  void _showAvatarOptions(Map<String, dynamic> userInfo) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Text(
            'Tùy chọn Avatar',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.4,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_webImage != null)
                  Image.memory(
                    _webImage!,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  )
                else if (_imageFile != null)
                  Image.file(
                    _imageFile!,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  )
                else
                  const Text(
                    'Chưa chọn ảnh',
                    style: TextStyle(color: Colors.black54),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _pickImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'Chọn Ảnh',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(Map<String, dynamic> userInfo) {
    _displayNameController.text = userInfo['displayName'] ?? '';
    _usernameController.text = userInfo['username'] ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Text(
            'Chỉnh sửa thông tin',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    autofillHints: null,
                    controller: _displayNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên hiển thị',
                      labelStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    autofillHints: null,
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên người dùng',
                      labelStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text(
                'Hủy',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () async {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
                await _profileService.updateProfile(
                  context: context,
                  displayName: _displayNameController.text,
                  username: _usernameController.text,
                );
                if (mounted) {
                  setState(() {
                    _userInfo = _loadUserInfo();
                  });
                }
              },
              child: const Text(
                'Lưu',
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: FutureBuilder<Map<String, dynamic>>(
                future: _userInfo,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return _buildErrorButton();
                  } else if (snapshot.hasData) {
                    final userInfo = snapshot.data!;
                    return _buildProfileScreen(userInfo);
                  } else {
                    return const Center(
                      child: Text('Không tìm thấy thông tin người dùng'),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () => _profileService.logout(context),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        child: const Text('Đăng xuất'),
      ),
    );
  }

  Widget _buildProfileScreen(Map<String, dynamic> userInfo) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBodyProfile(userInfo),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          flex: 1,
          child: userId != null
              ? NotificationWidget(userId: userId!)
              : const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildBodyProfile(Map<String, dynamic> userInfo) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserProfileHeader(
            userInfo: userInfo,
            onEditProfile: () => _showEditProfileDialog(userInfo),
            onLogout: () => _profileService.logout(context),
            onAvatarTap: () => _showAvatarOptions(userInfo),
            onPickImage: _pickImage,
          ),
          const SizedBox(height: 16),
          const Text(
            'Thành tích',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20.0),
            child: Achievements(),
          ),
          const Text(
            'Thống kê',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: _buildStatisticsGrid(),
          ),
          const Text(
            'Chuỗi ngày học tập',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(child: _buildStreak()),
          ),
          const Padding(
            padding: EdgeInsets.all(20.0),
            child: StudySchedule(),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: () => _profileService.logout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                ),
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreak() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
      child: FutureBuilder<Map<String, dynamic>>(
        future: _attendanceHistory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Lỗi: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (snapshot.hasData) {
            final attendanceData = snapshot.data!;
            final streak =
                (attendanceData['data'] as Map<String, dynamic>?)?['streak'] ??
                    0;
            return Column(
              children: [
                userId != null
                    ? StreakWidget(
                        streak: streak, userId: userId, userData: _userInfo)
                    : const SizedBox()
              ],
            );
          } else {
            return const Center(
              child: Text('Không có dữ liệu điểm danh'),
            );
          }
        },
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
        child: GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            CustomStatistics(
              description: 'Ngày Streak',
              title: '0',
              onPressed: () {},
              icon: FontAwesomeIcons.fire,
            ),
            CustomStatistics(
              description: 'Tổng điểm kinh nghiệm',
              title: '357',
              onPressed: () {},
              icon: FontAwesomeIcons.bolt,
            ),
            CustomStatistics(
              description: 'Giải đấu hiện tại',
              title: 'Đồng',
              onPressed: () {},
              icon: FontAwesomeIcons.trophy,
            ),
            CustomStatistics(
              description: 'Số lần đạt top 3',
              title: '0',
              onPressed: () {},
              icon: FontAwesomeIcons.medal,
            ),
          ],
        ),
      ),
    );
  }
}
