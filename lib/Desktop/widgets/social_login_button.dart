import 'package:flutter/material.dart';

class SocialLoginButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final double buttonWidth;
  final Color iconColor;
  final VoidCallback? onPressed;

  const SocialLoginButton({
    super.key,
    required this.icon,
    required this.label,
    required this.buttonWidth,
    required this.iconColor,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: buttonWidth, // Áp dụng buttonWidth được truyền vào
        height: 45, // Chiều cao cố định
        child: OutlinedButton.icon(
          onPressed: onPressed ?? () {},
          icon: Icon(icon, size: 25, color: iconColor),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xff191919),
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xffcfcfcf), width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
      ),
    );
  }
}
