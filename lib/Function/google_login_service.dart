import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleLoginService {
  final BuildContext context;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  GoogleLoginService(this.context);

  Future<void> handleGoogleLogin() async {
    await _googleSignIn.signOut();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return; // Login was canceled
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        // Lưu thông tin người dùng vào backend hoặc local storage
        await UserService().saveUserInfo(
          uid: firebaseUser.uid,
          displayName: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          photoURL: firebaseUser.photoURL,
          userType: "GoogleUser",
        );

        // Lưu trạng thái đăng nhập trong SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true); // Set isLoggedIn thành true
        await prefs.setString('userId', firebaseUser.uid);

        // Điều hướng đến màn hình phù hợp
        if (kIsWeb) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        } else if (Platform.isAndroid || Platform.isIOS) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          // Default case, nếu cần
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng nhập không thành công.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi không xác định: ${e.toString()}')),
      );
    }
  }
}
