import 'package:flutter/material.dart';

class TestButton extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onPressed;

  const TestButton({
    super.key,
    required this.title,
    required this.description,
    required this.onPressed, required String imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xfffafafa),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xff4b4b4b),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
            
              foregroundColor: const Color(0xffafafaf),
            ),
            child: Text(
              description,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
