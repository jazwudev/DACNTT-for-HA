// lib/widgets/email_sign_in_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';


class EmailSignInScreen extends StatelessWidget {
  final double commonWidth;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onForgotPassword;
  final VoidCallback onSignIn;
  final bool isLoading;
  final VoidCallback onSignUpTap;
  final VoidCallback onBack;

  const EmailSignInScreen({
    super.key,
    required this.commonWidth,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePasswordVisibility,
    required this.onForgotPassword,
    required this.onSignIn,
    required this.isLoading,
    required this.onSignUpTap,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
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
          obscureText: obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              obscurePassword ? Iconsax.eye_slash5 : Iconsax.eye4,
              color: Colors.grey,
              size: 20,
            ),
            onPressed: onTogglePasswordVisibility,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onForgotPassword,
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
          width: commonWidth,
          height: 50,
          child: ElevatedButton(
            onPressed: isLoading ? null : onSignIn,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1c49ff),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            child: isLoading
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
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
        _buildSignUpLink(context),
        const SizedBox(height: 20),
        TextButton(
          onPressed: onBack,
          child: const Text('Back'),
        ),
      ],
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
