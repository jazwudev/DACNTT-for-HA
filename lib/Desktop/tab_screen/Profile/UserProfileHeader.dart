import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class UserProfileHeader extends StatelessWidget {
  final Map<String, dynamic> userInfo;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;
  final VoidCallback onAvatarTap;
  final VoidCallback onPickImage;

  const UserProfileHeader({
    super.key,
    required this.userInfo,
    required this.onEditProfile,
    required this.onLogout,
    required this.onAvatarTap,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onPickImage,
                child: CircleAvatar(
                  radius: 30,
                  backgroundImage: userInfo["photoUrl"] != null
                      ? NetworkImage(userInfo["photoUrl"])
                      : null,
                  child: userInfo["photoUrl"] == null
                      ? const Icon(FontAwesomeIcons.solidUser, size: 20)
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              // Thông tin hiển thị bên cạnh avatar
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userInfo['displayName'] ?? 'Tên không xác định',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      userInfo['email'] ?? 'Email không xác định',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEditProfile,
                icon: const Icon(
                  FontAwesomeIcons.pen,
                  size: 15,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
