import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Function/facebook_login_service.dart';
import '../Function/google_login_service.dart';
import '../Mobile_Screen/home_screen.dart';
import '../Mobile_Screen/EmailLogin.dart';
import '../Mobile_Screen/login_numberphone_bottomsheet.dart';
import '../Mobile_Screen/signup_option_bottomsheet.dart';
import '../reuseable_items.dart';

class LoginOptionScreen extends StatefulWidget {
  const LoginOptionScreen({super.key});

  @override
  State<LoginOptionScreen> createState() => _LoginOptionScreenState();
}

class _LoginOptionScreenState extends State<LoginOptionScreen> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkLoginStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } 
        
        if (snapshot.hasData && snapshot.data == true) {
          return const HomeScreen();
        } 
        
        return _buildLoginScreen(context);
      },
    );
  }

  Widget _buildLoginScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _buildTitleText(),
              const SizedBox(height: 20),
              _buildLoginButtons(),
              _buildSignUpRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleText() {
    return const Text(
      'Đăng nhập để tiếp tục',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildLoginButtons() {
    return Column(
      children: [
        _buildLoginButton(
          text: 'Tiếp tục bằng số điện thoại',
          onPressed: () => numberPhoneLoginScreen(context),
          buttonStyle: customElevatedButtonStyle,
        ),
        const SizedBox(height: 10),
        _buildLoginButton(
          text: 'Tiếp tục bằng email',
          onPressed: () => emailLoginScreen(context),
          buttonStyle: customEmailButtonStyle,
        ),
        const SizedBox(height: 10),
        _buildLoginButton(
          text: 'Tiếp tục bằng Google',
          onPressed: _handleGoogleLogin,
          buttonStyle: customGoogleButtonStyle,
          textColor: Colors.black54,
        ),
        const SizedBox(height: 10),
        _buildLoginButton(
          text: 'Tiếp tục bằng Facebook',
          onPressed: _handleFacebookLogin,
          buttonStyle: customFacebookButtonStyle,
        ),
      ],
    );
  }

  Widget _buildLoginButton({
    required String text,
    required VoidCallback onPressed,
    required ButtonStyle buttonStyle,
    Color textColor = Colors.white,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSignUpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Bạn chưa có tài khoản?',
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
    );
  }

  Future<bool> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  void _handleFacebookLogin() {
    FacebookLoginService(context).handleFacebookLogin();
  }

  void _handleGoogleLogin() {
    GoogleLoginService(context).handleGoogleLogin();
  }
}
