// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class ReusableCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData iconData;
  final Color iconColor;
  final Color iconBgColor;
  final VoidCallback onTap;

  const ReusableCard({super.key, 
    required this.title,
    required this.subtitle,
    required this.iconData,
    required this.iconColor,
    required this.iconBgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0XFFfdfdfd),
      elevation: 4.0,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBgColor.withAlpha((0.2 * 255).toInt()),
            shape: BoxShape.circle,
          ),
          child: Icon(
            iconData,
            size: 25,
            color: iconColor,
          ),
        ),
        titleAlignment: ListTileTitleAlignment.center,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}