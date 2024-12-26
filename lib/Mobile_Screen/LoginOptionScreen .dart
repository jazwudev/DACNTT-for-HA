import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/Mobile_Screen/login_email_bottomsheet.dart';
import 'package:my_project/Mobile_Screen/login_numberphone_bottomsheet.dart';
import 'package:my_project/Mobile_Screen/signup_option_bottomsheet.dart';
import 'package:my_project/reuseable_items.dart';
import 'package:my_project/Services/authService.dart' as service_auth;
import 'package:shared_preferences/shared_preferences.dart';

class LoginOptionScreen extends StatelessWidget {
  final service_auth.AuthService authService;

  const LoginOptionScreen({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _checkLoginStatus(),
      builder: (context, snapshot) {
        // Chờ kết quả kiểm tra trạng thái đăng nhập
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.data == true) {
          // Nếu đã đăng nhập, chuyển tới màn hình chính
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          });
          return Container(); // Trả về một widget trống trong lúc chờ
        } else {
          // Nếu chưa đăng nhập, hiển thị màn hình đăng nhập
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text(
                    'Đăng nhập để tiếp tục',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  LoginOptionButton(
                    text: 'Tiếp tục bằng số điện thoại',
                    onPressed: () => numberPhoneLoginScreen(context),
                    buttonStyle: customElevatedButtonStyle,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LoginOptionButton(
                    text: 'Tiếp tục bằng email',
                    onPressed: () => emailLoginScreen(context),
                    buttonStyle: customEmailButtonStyle,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LoginOptionButton(
                    text: 'Tiếp tục bằng Google',
                    onPressed: () async {
                      await _loginWithGoogle(context);
                    },
                    buttonStyle: customGoogleButtonStyle,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LoginOptionButton(
                    text: 'Tiếp tục bằng Facebook',
                    onPressed: () {},
                    buttonStyle: customFacebookButtonStyle,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Bạn chưa tài khoản?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      TextButton(
                        onPressed: () => signUpOptionScreen(context),
                        child: const Text(
                          'Đăng ký',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1c49ff),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  Future<bool> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    return isLoggedIn;
  }
Future<void> _loginWithGoogle(BuildContext context) async {
  try {
    await GoogleSignIn().signOut();

    final result = await authService.loginWithGoogle();

    if (result.success) {
      Navigator.pushReplacement(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Đăng nhập thất bại')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lỗi không xác định: $e')),
    );
  }
}


}

class LoginOptionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final ButtonStyle buttonStyle;
  final TextStyle textStyle;

  const LoginOptionButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.buttonStyle,
    required this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.75,
      child: ElevatedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: Text(
          text,
          style: textStyle,
        ),
      ),
    );
  }
}
