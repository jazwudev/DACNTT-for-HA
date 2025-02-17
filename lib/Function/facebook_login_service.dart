import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Admin/admin_panel.dart';
import 'package:zap/Desktop/home_page_desktop.dart';
import 'package:zap/Mobile_Screen/home_screen.dart';
import 'package:zap/NotificationService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FacebookLoginService {
  final BuildContext context;
  final UserService _userService = UserService();
  final NotificationService _notificationService = NotificationService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  FacebookLoginService(this.context);

  Future<void> handleFacebookLogin() async {
    if (!context.mounted) return;
    _showLoadingDialog();

    try {
      await _signOutPreviousSession();
      final LoginResult result = await FacebookAuth.instance.login(permissions: ['email', 'public_profile']);

      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(fields: "id,name,email,picture.width(720)");
        await _processSuccessfulLogin(userData);
      } else {
        _showError('Đăng nhập thất bại: ${result.message ?? ''}');
      }
    } catch (e) {
      _handleLoginError(e);
    } finally {
      _hideLoadingDialog();
    }
  }

  Future<void> _signOutPreviousSession() async {
    await FacebookAuth.instance.logOut();
  }

  Future<void> _processSuccessfulLogin(Map<String, dynamic> userData) async {
    if (userData['id'] == null) return _showError('Đăng nhập không thành công');

    try {
      final userInfo = await _userService.getUserProfile(userData['id']);
      final fcmToken = await _getDeviceToken().timeout(const Duration(seconds: 5));

      final savedUserData = {
        'uid': userData['id'],
        'role': userInfo['role'] ?? 'user',
        'displayName': userData['name'] ?? userInfo['displayName'] ?? '',
        'email': userData['email'] ?? userInfo['email'] ?? '',
        'photoUrl': userData['picture']?['data']?['url'] ?? userInfo['photoUrl'] ?? '',
        'premium': userInfo['premium'] ?? '',
        'fcmToken': fcmToken,
      };
      await UserService().saveUserInfo(
        uid: userData['id'],
        role: userInfo['role'] ?? 'user',
        displayName: userData['name'] ?? userInfo['displayName'] ?? '',
        email: userData['email'] ?? userInfo['email'] ?? '',
        photoUrl: userData['picture']?['data']?['url'] ?? userInfo['photoUrl'] ?? '',
        userType: 'GoogleUser',
        fcmToken: fcmToken,
        premium: userInfo['premium'] ?? '',
      );
      await _saveLoginCredentials(savedUserData);
      _navigateBasedOnRole(savedUserData['role']);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _saveLoginCredentials(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {'isLoggedIn': true, 'userData': jsonEncode(userData)};

      if (kIsWeb) {
        await Future.wait(data.entries.map((e) => _secureStorage.write(key: e.key, value: e.value.toString())));
      } else {
        await Future.wait(data.entries.map((e) => e.key == 'isLoggedIn' ? prefs.setBool(e.key, e.value as bool) : prefs.setString(e.key, e.value.toString())));
      }
    } catch (e) {
      debugPrint('Lỗi khi lưu thông tin đăng nhập: $e');
    }
  }

  Future<String> _getDeviceToken() async {
    try {
      await _notificationService.requestNotificationPermission();
      _notificationService.isTokenRefresh();
      return await _notificationService.getDeviceToken() ?? '';
    } catch (error) {
      debugPrint("Lỗi khi lấy device token: $error");
      return '';
    }
  }

  void _navigateBasedOnRole(String role) {
    if (!context.mounted) return;
    try {
      final targetPage = role == 'admin' && kIsWeb 
          ? const AdminPanel() 
          : kIsWeb 
              ? const HomePageDesktop() 
              : const HomeScreen();
      Navigator.of(context, rootNavigator: true).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      debugPrint('Lỗi chuyển trang: $e');
    }
  }

  void _showError(String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

void _handleLoginError(dynamic error) {
  final errorMessage = error is PlatformException
      ? _mapFacebookAuthError(error.code)
      : 'Lỗi đăng nhập không xác định';
  _showError(errorMessage);
}

  void _showLoadingDialog() {
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
    }
  }

  void _hideLoadingDialog() {
    if (context.mounted && Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  String _mapFacebookAuthError(String code) {
    const errorMessages = {
      'CANCELLED': 'Đăng nhập bị hủy',
      'FAILED': 'Đăng nhập thất bại',
      'OPERATION_NOT_ALLOWED': 'Phương thức đăng nhập này không được phép',
      'USER_DISABLED': 'Tài khoản đã bị vô hiệu hóa',
      'USER_NOT_FOUND': 'Không tìm thấy người dùng',
    };
    return errorMessages[code] ?? 'Lỗi không xác định';
  }
}