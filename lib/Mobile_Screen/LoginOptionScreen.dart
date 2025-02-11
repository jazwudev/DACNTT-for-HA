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
  const LoginOptionScreen({Key? key}) : super(key: key);

  @override
  State<LoginOptionScreen> createState() => _LoginOptionScreenState();
}

class _LoginOptionScreenState extends State<LoginOptionScreen> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoggedIn = false;
      });
      _showErrorSnackBar('Lỗi kiểm tra trạng thái đăng nhập');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    return _isLoggedIn ? const HomeScreen() : _buildLoginScreen();
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Đang tải...',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTitleText(),
                const SizedBox(height: 20),
                _buildLoginButtons(),
                _buildSignUpRow(),
              ],
            ),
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
        color: Colors.black
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildLoginButtons() {
    return Column(
      children: [
        _buildLoginButton(
          text: 'Tiếp tục bằng số điện thoại',
          onPressed: _handlePhoneLogin,
          buttonStyle: customElevatedButtonStyle,
        ),
        const SizedBox(height: 10),
        _buildLoginButton(
          text: 'Tiếp tục bằng email',
          onPressed: _handleEmailLogin,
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

  void _handlePhoneLogin() {
    try {
      numberPhoneLoginScreen(context);
    } catch (e) {
      _showErrorSnackBar('Lỗi đăng nhập bằng số điện thoại');
    }
  }

  void _handleEmailLogin() {
    try {
      emailLoginScreen(context);
    } catch (e) {
      _showErrorSnackBar('Lỗi đăng nhập bằng email');
    }
  }

  void _handleGoogleLogin() {
    try {
      GoogleLoginService(context).handleGoogleLogin();
    } catch (e) {
      _showErrorSnackBar('Lỗi đăng nhập Google');
    }
  }

  void _handleFacebookLogin() {
    try {
      FacebookLoginService(context).handleFacebookLogin();
    } catch (e) {
      _showErrorSnackBar('Lỗi đăng nhập Facebook');
    }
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
            color: textColor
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
            color: Colors.black54
          ),
        ),
        TextButton(
          onPressed: _handleSignUp,
          child: const Text(
            'Đăng ký',
            style: TextStyle(
              fontSize: 14, 
              fontWeight: FontWeight.bold, 
              color: Color(0xFF1c49ff)
            ),
          ),
        ),
      ],
    );
  }

  void _handleSignUp() {
    try {
      signUpOptionScreen(context);
    } catch (e) {
      _showErrorSnackBar('Lỗi chuyển đến trang đăng ký');
    }
  }
}
