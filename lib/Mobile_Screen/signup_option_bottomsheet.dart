import 'package:flutter/material.dart';
import 'package:my_project/Mobile_Screen/LoginOptionScreen.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/Mobile_Screen/signup_email_bottomsheet.dart';
import 'package:my_project/Mobile_Screen/signup_numberphone_bottomsheet.dart';
import 'package:my_project/reuseable_items.dart';
import 'package:my_project/Services/authService.dart' as service_auth;

void signUpOptionScreen(BuildContext context) {
  final service_auth.AuthService authService = service_auth.AuthService();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    builder: (BuildContext context) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Đăng ký để tiếp tục',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                child: ElevatedButton(
                  onPressed: () {
                    numberphoneSignUpScreen(context);
                  },
                  style: customElevatedButtonStyle,
                  child: const Text(
                    'Tiếp tục bằng số điện thoại',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                child: ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      builder: (BuildContext context) {
                        return const EmailSignUpBottomSheet();
                      },
                    );
                  },
                  style: customEmailButtonStyle,
                  child: const Text(
                    'Tiếp tục bằng email',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                child: ElevatedButton(
                  onPressed: () async {
                    await _signupWithGoogle(context, authService);
                  },
                  style: customGoogleButtonStyle,
                  child: const Text(
                    'Tiếp tục bằng Google',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                child: ElevatedButton(
                  onPressed: () {},
                  style: customFacebookButtonStyle,
                  child: const Text(
                    'Tiếp tục bằng Facebook',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Bạn đã có tài khoản?',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54),
                  ),
                  const SizedBox(width: 0),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginOptionScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Đăng nhập',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1c49ff),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _signupWithGoogle(
    BuildContext context, service_auth.AuthService authService) async {
  try {
    await authService.signupWithGoogle();
    Navigator.pushReplacement(
      // ignore: use_build_context_synchronously
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  } catch (e) {
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lỗi khi đăng ký bằng Google: $e')),
    );
  }
}
