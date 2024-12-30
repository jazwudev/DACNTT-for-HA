import 'package:flutter/material.dart';

class InforContainer extends StatelessWidget {
  final String title;
  final String buttonText;
  final String imagePath;
  final String description;
  final VoidCallback onButtonPressed;

  // Constructor nhận các giá trị cần thiết
  InforContainer({
    required this.title,
    required this.buttonText,
    required this.imagePath,
    required this.description,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Color(0xffe5e5e5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hàng 1
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff4f4f4f)),
              ),
              TextButton(
                onPressed: onButtonPressed,
                child: Text(
                  buttonText,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff1c49ff)),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          // Hàng 2
          Row(
            children: [
              Image.asset(
                imagePath,
                width: 50,
                height: 50,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  description,
                  style: TextStyle(fontSize: 12, color: Color(0xff777777)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
