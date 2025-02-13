// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Admin/admin_panel.dart';
import 'package:zap/Desktop/home_page_desktop.dart';
import 'package:zap/Mobile_Screen/home_screen.dart';
import 'package:zap/NotificationService.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleLoginService {
  final BuildContext context;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final NotificationService _notificationService = NotificationService();

  GoogleLoginService(this.context);

  Future<void> handleGoogleLogin() async {
    try {
      await _signOutPreviousSession();

      if (kIsWeb) {
        await _handleWebLogin();
      } else {
        await _handleMobileLogin();
      }
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _signOutPreviousSession() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> _handleWebLogin() async {
    try {
      _showLoadingDialog();

      final googleProvider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');

      final userCredential = await _auth.signInWithPopup(googleProvider);
      await _processFirebaseUser(userCredential.user);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _handleMobileLogin() async {
    try {
      _showLoadingDialog();

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _showError('Đăng nhập bị hủy');
        return;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      await _processFirebaseUser(userCredential.user);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _processFirebaseUser(User? user) async {
    final String fcmToken =
        await _getDeviceToken().timeout(const Duration(seconds: 5));

    if (user == null) {
      _showError('Đăng nhập không thành công');
      return;
    }

    try {
      final userService = UserService();
      await userService.saveUserInfo(
        uid: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        userType: "GoogleUser",
        fcmToken: fcmToken,
      );

      final String role = await userService.getUserRole(user.uid);

      final Map<String, dynamic> userData = {
        'id': user.uid,
        'role': role,
      };
      await _saveLoginCredentials(userData);

      _navigateBasedOnRole(context, role);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _saveLoginCredentials(Map<String, dynamic> response) async {
    final Map<String, dynamic> data = {
      'isLoggedIn': true,
      'userId': response['id'] ?? '',
      'token': response['token'] ?? '',
      'role': response['role'] ?? 'user',
    };

    try {
      if (kIsWeb) {
        await Future.wait(
          data.entries.map((entry) => _secureStorage.write(
              key: entry.key, value: entry.value.toString())),
        );
      } else {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await Future.wait(
          data.entries.map((entry) {
            if (entry.key == 'isLoggedIn') {
              return prefs.setBool(entry.key, entry.value as bool);
            } else {
              return prefs.setString(entry.key, entry.value.toString());
            }
          }),
        );
      }
    } catch (e) {
      debugPrint('Lỗi khi lưu thông tin đăng nhập: $e');
    }
  }

  Future<String> _getDeviceToken() async {
    await _notificationService.requestNotificationPermission();
    final String? fcmToken = await _notificationService.getDeviceToken();
    _notificationService.isTokenRefresh();
    return fcmToken ?? '';
  }

  void _navigateBasedOnRole(BuildContext context, String role) {
    try {
      Widget targetPage;

      if (role == 'admin' && kIsWeb) {
        targetPage = const AdminPanel();
      } else {
        targetPage = kIsWeb ? const HomePageDesktop() : const HomeScreen();
      }

      Navigator.of(context, rootNavigator: true).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      debugPrint('Lỗi chuyển trang: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _handleLoginError(dynamic error) {
    final String errorMessage = error is FirebaseAuthException
        ? _mapFirebaseAuthError(error.code)
        : 'Lỗi đăng nhập không xác định';
    _showError(errorMessage);
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'account-exists-with-different-credential':
        return 'Tài khoản đã tồn tại với thông tin đăng nhập khác';
      case 'invalid-credential':
        return 'Thông tin đăng nhập không hợp lệ';
      case 'operation-not-allowed':
        return 'Phương thức đăng nhập này không được phép';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hóa';
      case 'user-not-found':
        return 'Không tìm thấy người dùng';
      default:
        return 'Lỗi không xác định';
    }
  }
}
