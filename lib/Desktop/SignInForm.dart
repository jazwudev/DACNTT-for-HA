import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';
import 'package:my_project/Desktop/widgets/social_login_button.dart';
import 'package:my_project/Function/facebook_login_service.dart';
import 'package:my_project/Function/google_login_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page_desktop.dart';
import 'sign_up_chrome_screen.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  String _currentForm = 'login';
  bool _obscurePassword = true;
  bool _isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double formWidth = screenWidth * 0.4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: _currentForm == 'login'
              ? _buildLoginScreen(formWidth)
              : _buildEmailScreen(formWidth),
        ),
      ),
    );
  }

  Widget _buildLoginScreen(double formWidth) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _buildContinueButton(
          formWidth,
          icon: EvaIcons.emailOutline,
          label: 'Continue with email',
          onPressed: () => setState(() => _currentForm = 'email'),
        ),
        const SizedBox(height: 20),
        _buildContinueButton(
          formWidth,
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
          buttonWidth: formWidth,
          iconColor: const Color(0xFF1c49ff),
          onPressed: () => FacebookLoginService(context).handleFacebookLogin(),
        ),
        const SizedBox(height: 10),
        SocialLoginButton(
          icon: EvaIcons.google,
          label: 'Continue with Google',
          buttonWidth: formWidth,
          iconColor: Colors.red,
          onPressed: () => GoogleLoginService(context).handleGoogleLogin(),
        ),
        const SizedBox(height: 20),
        _buildSignUpLink(),
      ],
    );
  }

  Widget _buildEmailScreen(double formWidth) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sign in to continue',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 30),
        CustomTextField(
          controller: emailController,
          label: 'Email',
          width: formWidth,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        CustomTextField(
          controller: passwordController,
          label: 'Password',
          width: formWidth,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? EvaIcons.eyeOff : EvaIcons.eye,
              color: Colors.grey,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _handleForgotPassword,
            child: const Text(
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
          width: formWidth,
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
                    style: TextStyle(fontSize: 14, color: Colors.white),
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
      width: MediaQuery.of(context).size.width * 0.6,
      height: 45,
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
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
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
          onTap: () => Navigator.push(
            context,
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
    // Logic for signing in
  }

  void _handleForgotPassword() {
    // Logic for handling forgotten password
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Divider(color: Color(0xffcfcfcf), thickness: 1.5),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text('Or', style: TextStyle(color: Color(0xff595959))),
        ),
        Expanded(
          child: Divider(color: Color(0xffcfcfcf), thickness: 1.5),
        ),
      ],
    );
  }
}
