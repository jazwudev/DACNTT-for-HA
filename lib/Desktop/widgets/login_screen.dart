// lib/widgets/login_screen.dart
import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:my_project/Desktop/widgets/or_divider.dart';
import 'package:my_project/Desktop/widgets/social_login_button.dart';

class LoginScreen extends StatelessWidget {
  final double commonWidth;
  final VoidCallback onContinueWithEmail;
  final VoidCallback onFacebookLogin;
  final VoidCallback onGoogleLogin;
  final VoidCallback onSignUpTap;

  const LoginScreen({
    super.key,
    required this.commonWidth,
    required this.onContinueWithEmail,
    required this.onFacebookLogin,
    required this.onGoogleLogin,
    required this.onSignUpTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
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
            onPressed: onContinueWithEmail,
          ),
          const SizedBox(height: 20),
          const OrDivider(),
          const SizedBox(height: 20),
          SocialLoginButton(
            icon: EvaIcons.facebook,
            label: 'Continue with Facebook',
            buttonWidth: commonWidth,
            iconColor: Color(0xFF1c49ff),
            onPressed: onFacebookLogin,
          ),
          const SizedBox(height: 5),
          SocialLoginButton(
            icon: EvaIcons.google,
            label: 'Continue with Google',
            buttonWidth: commonWidth,
            iconColor: Colors.red,
            onPressed: onGoogleLogin,
          ),
          const SizedBox(height: 20),
          _buildSignUpLink(context),
        ],
      ),
    );
  }

  Widget _buildContinueButton(
    double buttonWidth, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: buttonWidth,
        height: 45,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1c49ff),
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
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignUpLink(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Don't have an account?",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          GestureDetector(
            onTap: onSignUpTap,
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
      ),
    );
  }
}
