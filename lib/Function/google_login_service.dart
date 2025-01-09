// ignore_for_file: avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleLoginService {
  final BuildContext context;
  final FirebaseAuth _auth = FirebaseAuth.instance;
   final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '79853946102-f1bbei70h1v27iabjkj95anha05t1a5r.apps.googleusercontent.com',
  );

  GoogleLoginService(this.context);

  Future<void> handleGoogleLogin() async {
    try {
      await _googleSignIn.signOut();
      if (kIsWeb) {
        await _handleWebLogin();
      } else {
        await _handleMobileLogin();
      }
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _handleWebLogin() async {
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();

      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      final UserCredential userCredential = await _auth.signInWithPopup(googleProvider);

      await _processFirebaseUser(userCredential.user);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _handleMobileLogin() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);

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
      await UserService().saveUserInfo(
        uid: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoURL: user.photoURL,
        userType: "GoogleUser",
      );

      await _saveLoginPreferences(
        user.uid,
        user.email ?? '',
        user.displayName,
      );

      _navigateToHomePage();
    } catch (e) {
      _handleLoginError(e);
    }
  }

Future<void> _saveLoginPreferences(String userId, String email, String? userName) async {
  try {
    if (kIsWeb) {
      // Sử dụng FlutterSecureStorage cho web
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      await secureStorage.write(key: 'isLoggedIn', value: 'true');
      await secureStorage.write(key: 'userId', value: userId);
      await secureStorage.write(key: 'userEmail', value: email);
      await secureStorage.write(key: 'userName', value: userName ?? '');
    } else {
      // Sử dụng SharedPreferences cho các nền tảng khác
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', userId);
      await prefs.setString('userEmail', email);
      await prefs.setString('userName', userName ?? '');
    }
  } catch (e) {
    print('Lỗi lưu thông tin đăng nhập: $e');
  }
}

  void _navigateToHomePage() {
    try {
      Widget targetPage = _selectHomePageByPlatform();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => targetPage),
      );
    } catch (e) {
      print('Lỗi chuyển trang: $e');
    }
  }

  Widget _selectHomePageByPlatform() {
    if (kIsWeb) return const HomePageDesktop();
    return const HomeScreen();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _handleLoginError(dynamic error) {
    String errorMessage = 'Lỗi không xác định';

    print('Chi tiết lỗi Google Sign In: $error');

    if (error.toString().contains('network')) {
      errorMessage = 'Lỗi kết nối mạng';
    } else if (error.toString().contains('canceled')) {
      errorMessage = 'Đăng nhập bị hủy';
    }

    _showError(errorMessage);
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('isLoggedIn');
      await prefs.remove('userId');
      await prefs.remove('userEmail');
      await prefs.remove('userName');
    } catch (e) {
      print('Lỗi đăng xuất: $e');
    }
  }
}