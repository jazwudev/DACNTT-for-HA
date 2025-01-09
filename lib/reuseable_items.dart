// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

final ButtonStyle customElevatedButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF1c49ff),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);
final ButtonStyle customEmailButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFFd0011c),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final ButtonStyle customGoogleButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFFFFFFFF),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final ButtonStyle customFacebookButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF3a5997),
  shadowColor: null,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  ),
  textStyle: const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

final InputDecoration customTextFieldDecoration = InputDecoration(
  filled: true,
  fillColor: const Color(0xFFD9D9D9),
  hintStyle: const TextStyle(
    color: Colors.grey,
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  ),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(50),
    borderSide: BorderSide.none,
  ),
  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
);

class ReusableCard extends StatelessWidget {
  final String title;

  final Color color;
  final VoidCallback onTap;

  const ReusableCard({
    super.key,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        color: color,
        child: Container(
          alignment: Alignment.center,
          height: MediaQuery.of(context).size.height * 0.08,
          child: ListTile(
            // contentPadding: const EdgeInsets.all(16),

            title: Text(
              title,
              style: const TextStyle(
                  // color: Color(0xff020202),
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold),
            ),
            // subtitle: Text(
            //   subtitle,
            //   style: const TextStyle(
            //     color: Colors.white70,
            //     fontSize: 12,
            //   ),
            // ),
          ),
        ),
      ),
    );
  }
}

class CustomReusableCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon; // Thêm biến icon
  final VoidCallback onTap;

  const CustomReusableCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon, // Thêm tham số icon
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16.0), // Đổi radius để có góc bo tròn khác
        ),
        color: const Color(0XFFfdfdfd), // Thay đổi màu ở đây
        child: Container(
          alignment: Alignment.center,
          height: MediaQuery.of(context).size.height *
              0.11, // Chiều cao khác so với card cũ
          child: ListTile(
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.yellow.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 25,
                color: Colors.yellow,
              ),
            ),
            title: Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward, // Thêm icon "arrow_forward" bên phải
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

final ButtonStyle customChatButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: Colors.blue, // Background color of the button, // Text color
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  textStyle:
      const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  ),
);

