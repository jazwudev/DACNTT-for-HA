import 'package:flutter/material.dart';

class SignUpLink extends StatelessWidget {
  final VoidCallback onTap;
  const SignUpLink({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account?",
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        GestureDetector(
          onTap: onTap,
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
}
