import 'package:flutter/material.dart';

class RegisterButton extends StatelessWidget {
  final VoidCallback onRegister;

  const RegisterButton({super.key, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: onRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        ),
        child: const Text(
          'Đăng ký khóa học',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
