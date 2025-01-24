import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleLoginService {
  final BuildContext context;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
  );

  GoogleLoginService(this.context);

  Future<void> handleGoogleLogin() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();

      if (kIsWeb) {
        await _handleWebLogin();
      } else {
        await _handleMobileLogin();
      }
    } catch (e) {
      _handleDetailedLoginError(e);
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
      _handleDetailedLoginError(e);
    }
  }

  Future<void> _handleMobileLogin() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        _showError('Đăng nhập bị hủy');
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      await _processFirebaseUser(userCredential.user);
    } catch (e) {
      _handleDetailedLoginError(e);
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
        photoUrl: user.photoURL,
        userType: "GoogleUser",
      );

      final String role = await UserService().getUserRole(user.uid);

      await _saveLoginPreferences(
        user.uid,
        user.email ?? '',
        user.displayName,
        role,
      );

      _navigateBasedOnRole(role);
    } catch (e) {
      _handleDetailedLoginError(e);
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

  void _handleDetailedLoginError(dynamic error) {
    String errorMessage = 'Lỗi đăng nhập không xác định';


    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'account-exists-with-different-credential':
          errorMessage = 'Tài khoản đã tồn tại với thông tin đăng nhập khác';
          break;
        case 'invalid-credential':
          errorMessage = 'Thông tin đăng nhập không hợp lệ';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Phương thức đăng nhập này không được phép';
          break;
        case 'user-disabled':
          errorMessage = 'Tài khoản đã bị vô hiệu hóa';
          break;
        case 'user-not-found':
          errorMessage = 'Không tìm thấy người dùng';
          break;
      }
    } else if (error is PlatformException) {
      switch (error.code) {
        case 'sign_in_failed':
          errorMessage = 'Đăng nhập thất bại';
          break;
        case 'network_error':
          errorMessage = 'Lỗi kết nối mạng';
          break;
        default:
          errorMessage = 'Lỗi: ${error.message}';
      }
    } else if (error.toString().contains('canceled')) {
      errorMessage = 'Đăng nhập bị hủy';
    }

    _showError(errorMessage);
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();

      if (kIsWeb) {
        const FlutterSecureStorage secureStorage = FlutterSecureStorage();
        await secureStorage.deleteAll();
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.clear();
      }
    } catch (e) {
      print('Lỗi đăng xuất: $e');
    }
  }
}
