import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart'; // Thêm import AdminPanel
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
      GoogleSignIn().signOut();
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
      // Lưu thông tin người dùng vào API hoặc Firebase
      await UserService().saveUserInfo(
        uid: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoUrl: user.photoURL,
        userType: "GoogleUser",
      );

      // Lấy thông tin role của người dùng từ API hoặc Firebase
      final String role = await UserService().getUserRole(user.uid);

      // Lưu thông tin đăng nhập và role
      await _saveLoginPreferences(
        user.uid,
        user.email ?? '',
        user.displayName,
        role,
      );

      // Điều hướng dựa trên role
      _navigateBasedOnRole(role);
    } catch (e) {
      _handleLoginError(e);
    }
  }

  Future<void> _saveLoginPreferences(
    String userId,
    String email,
    String? userName,
    String role,
  ) async {
    try {
      if (kIsWeb) {
        const FlutterSecureStorage secureStorage = FlutterSecureStorage();
        await secureStorage.write(key: 'isLoggedIn', value: 'true');
        await secureStorage.write(key: 'userId', value: userId);
        await secureStorage.write(key: 'userEmail', value: email);
        await secureStorage.write(key: 'userName', value: userName ?? '');
        await secureStorage.write(key: 'role', value: role);
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userId', userId);
        await prefs.setString('userEmail', email);
        await prefs.setString('userName', userName ?? '');
        await prefs.setString('role', role);
      }
    } catch (e) {
      print('Lỗi lưu thông tin đăng nhập: $e');
    }
  }

  void _navigateBasedOnRole(String role) {
    try {
      Widget targetPage = _selectHomePageByPlatform();

      // Kiểm tra role và điều hướng
      if (role == 'admin') {
        targetPage = const AdminPanel();
      }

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
      await prefs.remove('role'); // Xóa role khi đăng xuất
    } catch (e) {
      print('Lỗi đăng xuất: $e');
    }
  }
}