// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/Profile/ProfileService.dart';
import 'package:my_project/Desktop/tab_screen/Profile/UserProfileHeader.dart';

class WebProfileTab extends StatefulWidget {
  const WebProfileTab({super.key});

  @override
  State<WebProfileTab> createState() => _WebProfileTabState();
}

class _WebProfileTabState extends State<WebProfileTab> {
  late Future<Map<String, dynamic>> _userInfo;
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
      String? userId = await secureStorage.read(key: 'userId');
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
                  onPressed: () {
                    _pickImage();
                  },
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
                Navigator.of(context).pop();
              },
              child: const Text(
                'Hủy',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _profileService.updateProfile(
                  context: context,
                  displayName: _displayNameController.text,
                  username: _usernameController.text,
                );

                if (mounted) {
                  _loadUserInfo();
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
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Container(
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
                        child: Text('Không tìm thấy thông tin người dùng'));
                  }
                },
              ),
            ),
          ),
        ));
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          children: [
            _buildProfileLeftColumn(userInfo),
            _buildProfileRightColumn(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileLeftColumn(Map<String, dynamic> userInfo) {
    return Expanded(
      flex: 2,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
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
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.3,
                      child: const Divider(
                        color: Colors.black12,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Thành tích',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              _buildAchievements(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.3,
                      child: const Divider(
                        color: Colors.black12,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'Lịch học tập',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              _buildStudySchedule(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakWidget(int streak) {
    bool isFireActive = streak >= 3;

    return Column(
      children: [
        Icon(
          Icons.whatshot,
          color: isFireActive ? Colors.orange : Colors.grey,
          size: 60,
        ),
        const SizedBox(height: 8),
        Text(
          '$streak ngày',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isFireActive ? Colors.orange : Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isFireActive ? 'Ngọn lửa đang cháy!' : 'Hãy tiếp tục điểm danh!',
          style: TextStyle(
            fontSize: 14,
            color: isFireActive ? Colors.orange : Colors.grey,
          ),
        ),
      ],
    );
  }

  Expanded _buildProfileRightColumn() {
    return Expanded(
      flex: 1,
      child: Padding(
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
              final streak = (attendanceData['data']
                      as Map<String, dynamic>?)?['streak'] ??
                  0;

              return Column(
                children: [
                  _buildStreakWidget(streak),
                ],
              );
            } else {
              return const Center(
                child: Text('Không có dữ liệu điểm danh'),
              );
            }
          },
        ),
      ),
    );
  }

  Row _buildAchievements() {
    return Row(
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
                // ignore: deprecated_member_use
                color: Colors.grey.withOpacity(0.2),
              ),
              child: const Icon(Icons.star, color: Colors.grey, size: 30),
            ),
            const SizedBox(height: 8),
            Text('Hạng ${index + 1}'),
          ],
        ),
      ),
    );
  }

  Container _buildStudySchedule() {
    return Container(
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
    );
  }
}
