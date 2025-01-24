// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/pages/Profile/setting_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>> _userInfo;
  dynamic _imageFile;
  late Future<Map<String, dynamic>> _attendanceHistory;
  int streak = 0;

  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();
    _attendanceHistory = _loadAttendanceHistory();
  }

  Future<Map<String, dynamic>> _loadAttendanceHistory() async {
    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      String? userId = pref.getString('userId');
      if (userId == null) {
        throw 'User not found';
      }
      
      final history = await UserService.getAttendanceHistory(userId);

      if (history == null || history['data'] == null) {
        setState(() {
          streak = 0;
        });
        return {};
      }

      setState(() {
        streak = (history['data'] as Map<String, dynamic>?)?['streak'] ?? 0;
      });

      return history;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading attendance history: $e');
      }

      setState(() {
        streak = 0;
      });
      
      rethrow;
    }
  }


  Future<Map<String, dynamic>> _loadUserInfo() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('userId');
      if (userId == null) {
        throw 'User not found';
      }
      return await UserService().getUserProfile(userId);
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

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      title: const Text(
        'Hồ Sơ',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
        ),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.black54),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingPage()),
            );
          },
        ),
      ],
    ),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _userInfo,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('Lỗi: Không có dữ liệu người dùng.'));
        }

        final userData = snapshot.data;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: userData?["photoUrl"] != null
                        ? NetworkImage(userData?["photoUrl"])
                        : null,
                    child: userData?["photoUrl"] == null
                        ? const Icon(Icons.person,
                            size: 50, color: Colors.black54)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  userData?["displayName"] ?? "Người dùng",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  userData?["email"] ?? "email@example.com",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Streak: $streak ngày',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.whatshot,
                      color: streak >= 3 ? Colors.orange : Colors.grey,
                      size: 30,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
}
