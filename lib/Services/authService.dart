import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  final bool success;
  final String? message;
  final UserCredential? userCredential;

  AuthResult({
    required this.success,
    this.message,
    this.userCredential,
  });
}
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
final GoogleSignIn _googleSignIn = GoogleSignIn();


  Future<AuthResult> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        return AuthResult(
          success: false,
          message: 'Đăng nhập bị hủy',
        );
      }

      final googleAuth = await googleUser.authentication;

      final cred = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(cred);

      if (userCredential.user != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userUID', userCredential.user!.uid);

        return AuthResult(
          success: true,
          userCredential: userCredential,
          message: 'Đăng nhập thành công',
        );
      } else {
        return AuthResult(
          success: false,
          message: 'Không nhận được thông tin người dùng',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Google Login Error: ${e.toString()}');
      }
      return AuthResult(
        success: false,
        message: 'Lỗi đăng nhập: ${e.toString()}',
      );
    }
  }


Future<User?> signupWithGoogle() async {
    try {
      // Yêu cầu người dùng chọn tài khoản
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw 'User cancelled the sign-in';
      }

      // Lấy thông tin đăng nhập từ Google
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Đăng nhập vào Firebase với token Google
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Đăng nhập với credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      throw 'Lỗi khi đăng nhập bằng Google: $e';
    }
  }

  Future<void> signUpWithPhone({
    required String phoneNumber,
    required String otpCode,
    required String password,
    required String username,
    required Function(String?) onCodeSent,
required Function(User?) onVerificationCompleted,
    required Function(String) onError,
  }) async {
    try {
      String formattedPhoneNumber = phoneNumber.trim();

      if (!formattedPhoneNumber.startsWith('+')) {
        formattedPhoneNumber =
            '+84${formattedPhoneNumber.replaceFirst('0', '')}';
      }

      if (!RegExp(r'^\+84\d{9}$').hasMatch(formattedPhoneNumber)) {
        onError(
            'Số điện thoại không hợp lệ! Vui lòng nhập số điện thoại của Việt Nam theo định dạng E.164.');
        return;
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            UserCredential userCredential =
                await _auth.signInWithCredential(credential);
            onVerificationCompleted(userCredential.user);
          } catch (e) {
            onError('Xác thực tự động thất bại: ${e.toString()}');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? "Xác minh thất bại!");
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      onError('Đã xảy ra lỗi: ${e.toString()}');
    }
  }

  Future<void> verifyOTP({
    required String verificationId,
    required String otpCode,
    required String password,
    required String username,
    required Function(User?) onSuccess,
    required Function(String) onError,
  }) async {
    try {
      if (otpCode.isEmpty || otpCode.length < 6) {
        onError('Mã OTP không hợp lệ!');
        return;
      }

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      await userCredential.user?.updatePassword(password);
      await userCredential.user?.updateDisplayName(username);

      onSuccess(userCredential.user);
    } catch (e) {
      onError('Xác minh OTP thất bại: ${e.toString()}');
    }
  }

  

  

}