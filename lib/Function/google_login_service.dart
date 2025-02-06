import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Api/UserService.dart';
import '../Admin/admin_panel.dart';
import '../Desktop/home_page_desktop.dart';
import '../Mobile_Screen/home_screen.dart';

class GoogleLoginService {
  final BuildContext context;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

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
      );

      final role = await userService.getUserRole(user.uid);

      await _saveLoginPreferences(user.uid, user.email ?? '', user.displayName, role);

      // Chỉ lưu FCM token trên Android/iOS
      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
        await _saveFCMToken(user.uid);
      }

      print("Navigating to the next screen...");
      _navigateBasedOnRole(role);
    } catch (e) {
      _handleLoginError(e);
    }
  }


  Future<void> _saveLoginPreferences(String userId, String email, String? userName, String role) async {
    try {
      print("Saving login preferences...");
      if (kIsWeb) {
        const secureStorage = FlutterSecureStorage();
        await secureStorage.write(key: 'isLoggedIn', value: 'true');
        await secureStorage.write(key: 'userId', value: userId);
        await secureStorage.write(key: 'userEmail', value: email);
        await secureStorage.write(key: 'userName', value: userName ?? '');
        await secureStorage.write(key: 'role', value: role);
      } else {
        final prefs = await SharedPreferences.getInstance();
        prefs.setBool('isLoggedIn', true);
        prefs.setString('userId', userId);
        prefs.setString('userEmail', email);
        prefs.setString('userName', userName ?? '');
        prefs.setString('role', role);
      }
      print("Login preferences saved successfully.");
    } catch (e) {
      print('Lỗi lưu thông tin đăng nhập: $e');
    }
  }


  Future<void> _saveFCMToken(String userId) async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Yêu cầu quyền thông báo (chỉ cần trên iOS)
      await messaging.requestPermission();

      // Lấy token FCM
      final token = await messaging.getToken();

      if (token == null) {
        print("FCM Token is null");
        return;
      }

      print("FCM Token: $token");

      // Ghi token vào Firebase Realtime Database
      final userRef = FirebaseDatabase.instance.ref("users/$userId");
      await userRef.update({"fcmToken": token});
      print("FCM Token saved successfully");
    } catch (e) {
      print("Error in _saveFCMToken: $e");
    }
  }


  void _navigateBasedOnRole(String role) {
    print("Navigating based on role: $role");

    final targetPage = kIsWeb && role == 'admin'
        ? const AdminPanel()
        : (kIsWeb ? const HomePageDesktop() : const HomeScreen());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
      print("Navigation to $targetPage completed.");
    });
  }



  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _handleLoginError(dynamic error) {
    final errorMessage = error is FirebaseAuthException
        ? _mapFirebaseAuthError(error.code)
        : 'Lỗi đăng nhập không xác định';
    _showError(errorMessage);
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
