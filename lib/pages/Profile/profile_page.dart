// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_project/Api/PaymentService.dart';
import 'dart:io';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/Profile/widgets/CustomStatistics.dart';
import 'package:my_project/Desktop/tab_screen/Profile/widgets/ProfileService.dart';
import 'package:my_project/Desktop/tab_screen/Profile/widgets/StudySchedule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();

  final PaymentService _paymentService = PaymentService();
  late Future<Map<String, dynamic>> _userInfo;
  dynamic _imageFile;
  late Future<Map<String, dynamic>> _attendanceHistory;
  int streak = 0;
  String? _userId;
  @override
  void initState() {
    super.initState();
    _userInfo = _loadUserInfo();
    _attendanceHistory = _loadAttendanceHistory();
  }

  void _upgradePremium() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      const String amountStr = "150000";
      const String orderInfo = "Mua Premium";
      String userId = _userId!;
      const String type = "premium";
      const String itemId = "";

      final paymentResult = await _paymentService.createPayment(
        amount: int.parse(amountStr),
        orderInfo: orderInfo,
        userId: userId,
        type: type,
        itemId: itemId,
      );

      Navigator.of(context, rootNavigator: true).pop();

      if (paymentResult['payUrl'] != null) {
        final payUrl = paymentResult['payUrl'];
        if (await canLaunch(payUrl)) {
          await launch(payUrl);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  "Đã chuyển đến trang thanh toán, vui lòng hoàn tất thanh toán!"),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Không thể mở liên kết thanh toán"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Không thể tạo liên kết thanh toán"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Thanh toán thất bại: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _getUserId() async {
    if (kIsWeb) {
      return const FlutterSecureStorage().read(key: 'userId');
    } else {
      final prefs = await SharedPreferences.getInstance();
      print("USERID: ");
      print(prefs.getString('userId'));
      return prefs.getString('userId');
    }
  }

  Future<Map<String, dynamic>> _loadAttendanceHistory() async {
    try {
      String? userId = await _getUserId();
      if (userId == null) {
        throw 'User not found';
      }

      final history = await UserService.getAttendanceHistory(userId);

      if (history['data'] == null) {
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
      String? userId = await _getUserId();
      if (userId == null) {
        throw 'User not found';
      }
      setState(() {
        _userId = userId;
      });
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
        automaticallyImplyLeading: false,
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
            return const Center(
                child: Text('Lỗi: Không có dữ liệu người dùng.'));
          }

          final userData = snapshot.data!;
          final premium = userData['premium'];
          final isPremium = premium?['isPremium'] ?? false;
          final premiumStart = premium?['premiumStart'] ?? 'Chưa có thông tin';
          final premiumExpiry =
              premium?['premiumExpiry'] ?? 'Chưa có thông tin';

          String formattedPremiumStart =
              (premiumStart != null && premiumStart is int)
                  ? _formatDateTime(
                      DateTime.fromMillisecondsSinceEpoch(premiumStart))
                  : 'Chưa có thông tin';

          String formattedPremiumExpiry =
              (premiumExpiry != null && premiumExpiry is int)
                  ? _formatDateTime(
                      DateTime.fromMillisecondsSinceEpoch(premiumExpiry))
                  : 'Chưa có thông tin';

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
                      backgroundImage: userData["photoUrl"] != null
                          ? NetworkImage(userData["photoUrl"])
                          : null,
                      child: userData["photoUrl"] == null
                          ? const Icon(Icons.person,
                              size: 50, color: Colors.black54)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userData["displayName"] ?? "Người dùng",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userData["email"] ?? "email@example.com",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  isPremium
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade400,
                                Colors.green.shade700
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.5),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'Bạn đã là Premium!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ngày kích hoạt: $formattedPremiumStart',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hạn sử dụng: $formattedPremiumExpiry',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _upgradePremium,
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 8,
                            shadowColor: Colors.black45,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.upgrade, color: Colors.amber),
                              SizedBox(width: 8),
                              Text(
                                'Nâng cấp Premium',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text(
                        'Chuỗi ngày học tập',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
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
                  const Padding(
                    padding: EdgeInsets.all(16.0),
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: 80, vertical: 20),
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
            ),
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
