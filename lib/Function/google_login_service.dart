import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleLoginService {
  final BuildContext context;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );


  GoogleLoginService(this.context);

  Future<void> handleGoogleLogin() async {
    await _googleSignIn.signOut();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      String? idToken = googleAuth.idToken;
      String? accessToken = googleAuth.accessToken;

      if (idToken != null && accessToken != null) {
        await _saveUserInfo(googleUser);

        await _saveUserPreferences(googleUser, idToken);

        _navigateToHomePage();
      } else {
        _showError('Không thể lấy thông tin từ Google.');
      }
    } catch (e) {
      _showError('Lỗi không xác định: ${e.toString()}');
    }
  }

  Future<void> _saveUserInfo(GoogleSignInAccount googleUser) async {
    await UserService().saveUserInfo(
      uid: googleUser.id,
      displayName: googleUser.displayName ?? '',
      email: googleUser.email,
      photoURL: googleUser.photoUrl,
      userType: "GoogleUser",
    );
  }

  Future<void> _saveUserPreferences(GoogleSignInAccount googleUser, String idToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userId', googleUser.id);
    await prefs.setString('token', idToken);
  }

  void _navigateToHomePage() {
    if (kIsWeb) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomePageDesktop()),
      );
    } else if (Platform.isAndroid || Platform.isIOS) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomePageDesktop()),
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
