import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ChatBoxHeader extends StatelessWidget {
  final String groupName;
  final VoidCallback onAddUser;
  final VoidCallback onClose;
  final VoidCallback onMinimize;

  const ChatBoxHeader({
    super.key,
    required this.groupName,
    required this.onAddUser,
    required this.onClose,
    required this.onMinimize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.black12,
            width: 1.0,
          ),
        ),
      ),
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.withAlpha((0.1 * 255).toInt()),
              radius: 15,
              backgroundImage: const AssetImage('assets/images/profile.png')
                  as ImageProvider,
              child: Image.asset(
                'assets/images/profile.png',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              groupName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(
              FontAwesomeIcons.userPlus,
              size: 15,
            ),
            onPressed: onAddUser,
          ),
          IconButton(
            icon: const Icon(Icons.remove, size: 20),
            onPressed: onMinimize,
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}