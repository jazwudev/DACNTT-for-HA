// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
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
      _showLoadingDialog();

      kIsWeb ? await _handleWebLogin() : await _handleMobileLogin();
    } catch (e) {
      _handleLoginError(e);
    } finally {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _signOutPreviousSession() async {
    await Future.wait([
      _googleSignIn.signOut(),
      _auth.signOut(),
    ]);
  }

  Future<void> _handleWebLogin() async {
    try {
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
      debugPrint('Bắt đầu quá trình đăng nhập Google');
      await _googleSignIn.signOut();
      await _auth.signOut();

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('Người dùng hủy đăng nhập');
        _showError('Đăng nhập bị hủy');
        return;
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        debugPrint('Thiếu thông tin xác thực từ Google');
        _showError('Thiếu thông tin xác thực từ Google');
        return;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      if (userCredential.user == null) {
        debugPrint('Đăng nhập không thành công: Người dùng trống');
        _showError('Đăng nhập không thành công');
        return;
      }

      debugPrint('Đăng nhập thành công: ${userCredential.user?.email}');
      await _processFirebaseUser(userCredential.user);
    } catch (e) {
      debugPrint('Lỗi trong quá trình đăng nhập: $e');
      _handleLoginError(e);
    }
  }


  Future<void> _processFirebaseUser(User? user) async {
    if (user == null) return _showError('Đăng nhập không thành công');

    try {
      final userService = UserService();
      final userInfo = await userService.getUserProfile(user.uid);
      final fcmToken = await _getDeviceToken().timeout(const Duration(seconds: 5));

      final userData = {
        'uid': user.uid,
        'role': userInfo['role'] ?? 'user',
        'displayName': user.displayName ?? userInfo['displayName'] ?? '',
        'email': user.email ?? userInfo['email'] ?? '',
        'photoUrl': user.photoURL ?? userInfo['photoUrl'] ?? '',
        'premium': userInfo['premium'] ?? '',
        fcmToken: fcmToken,
      };
      await UserService().saveUserInfo(
        uid: user.uid,
        role: userInfo['role'] ?? 'user',
        displayName: user.displayName ?? userInfo['displayName'] ?? '',
        email: user.email ?? userInfo['email'] ?? '',
        photoUrl: user.photoURL ?? userInfo['photoUrl'] ?? '',
        userType: 'GoogleUser',
        fcmToken: fcmToken,
        premium: userInfo['premium'] ?? '',
      );
      await _saveLoginCredentials(userData);
      _navigateBasedOnRole(userData['role']);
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
    await _notificationService.requestNotificationPermission();
    final fcmToken = await _notificationService.getDeviceToken();
    _notificationService.isTokenRefresh();
    return fcmToken ?? '';
  }

  void _navigateBasedOnRole(String role) {
    try {
      final targetPage = role == 'admin' && kIsWeb ? const AdminPanel() : kIsWeb ? const HomePageDesktop() : const HomeScreen();
      Navigator.of(context, rootNavigator: true).pushReplacement(MaterialPageRoute(builder: (context) => targetPage));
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
    final errorMessage = error is FirebaseAuthException ? _mapFirebaseAuthError(error.code) : 'Lỗi đăng nhập không xác định';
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
    const errorMessages = {
      'account-exists-with-different-credential': 'Tài khoản đã tồn tại với thông tin đăng nhập khác',
      'invalid-credential': 'Thông tin đăng nhập không hợp lệ',
      'operation-not-allowed': 'Phương thức đăng nhập này không được phép',
      'user-disabled': 'Tài khoản đã bị vô hiệu hóa',
      'user-not-found': 'Không tìm thấy người dùng',
    };
    return errorMessages[code] ?? 'Lỗi không xác định';
  }
}