import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:iconsax/iconsax.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';
import 'package:my_project/Desktop/widgets/social_login_button.dart';
import 'package:my_project/Function/facebook_login_service.dart';
import 'package:my_project/Function/google_login_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sign_up_chrome_screen.dart';
import 'home_page_desktop.dart';

class LogInChromeScreen extends StatefulWidget {
  const LogInChromeScreen({super.key});

  @override
  State<LogInChromeScreen> createState() => _LogInChromeScreenState();
}

class _LogInChromeScreenState extends State<LogInChromeScreen> {
  String _currentScreen = 'login';
  bool _obscurePassword = true;
  bool _isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  Map<String, dynamic>? _userData;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double commonWidth = screenWidth < 800
        ? MediaQuery.of(context).size.width * 0.7
        : MediaQuery.of(context).size.width * 0.4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: screenWidth > 600
            ? _buildLargeScreenLayout(commonWidth)
            : _buildSmallScreenLayout(commonWidth),
      ),
    );
  }

  Widget _buildLargeScreenLayout(double commonWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: _currentScreen == 'login'
                    ? _buildLoginScreen(commonWidth)
                    : _buildEmailScreen(commonWidth),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallScreenLayout(double commonWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _currentScreen == 'login'
              ? _buildLoginScreen(commonWidth)
              : _buildEmailScreen(commonWidth),
        ),
      ],
    );
  }

  Widget _buildLoginScreen(double commonWidth) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        _buildContinueButton(
          commonWidth, 
          icon: EvaIcons.emailOutline, 
          label: 'Continue with email',
          onPressed: () => setState(() => _currentScreen = 'email'),
        ),
        const SizedBox(height: 20),
        _buildContinueButton(
          commonWidth, 
          icon: EvaIcons.emailOutline, 
          label: 'Home Page',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HomePageDesktop()),
          ),
        ),
        const SizedBox(height: 20),
        const _OrDivider(),
        const SizedBox(height: 20),
        SocialLoginButton(
          icon: EvaIcons.facebook,
          label: 'Continue with Facebook',
          buttonWidth: commonWidth,
          iconColor: const Color(0xFF1c49ff),
          onPressed: _handleFacebookLogin,
        ),
        const SizedBox(height: 20),
        SocialLoginButton(
          icon: EvaIcons.google,
          label: 'Continue with Google',
          buttonWidth: commonWidth,
          iconColor: Colors.red,
          onPressed: _handleGoogleLogin,
        ),
        const SizedBox(height: 20),
        _buildSignUpLink(),
      ],
    );
  }

  Widget _buildEmailScreen(double commonWidth) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 30),
        CustomTextField(
          controller: emailController,
          label: 'Email',
          width: commonWidth,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          controller: passwordController,
          label: 'Password',
          width: commonWidth,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Iconsax.eye_slash5 : Iconsax.eye4,
              color: Colors.grey,
              size: 20,
            ),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        const SizedBox(height: 10),
        const Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _handleForgotPassword,
            child: Text(
              'Forgot Password?',
              style: TextStyle(
                color: Color(0xFF1c49ff),
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: commonWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSignIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: _isLoading 
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
                  'Sign in',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
          ),
        ),
        const SizedBox(height: 20),
        _buildSignUpLink(),
      ],
    );
  }

  Widget _buildContinueButton(
    double width, {
    required IconData icon, 
    required String label, 
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: width,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1c49ff),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account?",
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const SignUpChromeScreen()),
          ),
          child: const Text(
            ' Sign up',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF1c49ff),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  void _handleSignIn() async {
  setState(() {
    _isLoading = true;
  });

  String email = emailController.text.trim();
  String password = passwordController.text.trim();

  if (email.isEmpty || password.isEmpty) {
    _showDialog(context, 'Vui lòng nhập đầy đủ thông tin');
    setState(() {
      _isLoading = false;
    });
    return;
  }

  try {
    final response = await UserService().login(email, password);

    if (response['token'] != null) {
      final String token = response['token'];
      await FirebaseAuth.instance.signInWithCustomToken(token);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', response['user']['uid']);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePageDesktop()),
      );
    } else if (response['user'] != null && !response['user']['isVerified']) {
      _showDialog(context, 'Tài khoản chưa được xác thực');
    } else {
      _showDialog(context, 'Đăng nhập thất bại');
    }
  } catch (error) {
    _showDialog(context, 'Đăng nhập thất bại: $error');
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}


  void _handleFacebookLogin() async {
    FacebookLoginService(context).handleFacebookLogin();
  }

  void _handleGoogleLogin() async {
    GoogleLoginService(context).handleGoogleLogin();
  }
}

  void _handleForgotPassword() {
    // Implement forgot password logic
    // _showDialog(context, 'Forgot password not implemented');
  }

  void _showDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            indent: 100,
          ),
        ),
        Text(
          ' Or ',
          style: TextStyle(color: Color(0xff595959)),
        ),
        Expanded(
          child: Divider(
            color: Color(0xffcfcfcf),
            thickness: 2,
            endIndent: 100,
          ),
        ),
      ],
    );
  }
}
