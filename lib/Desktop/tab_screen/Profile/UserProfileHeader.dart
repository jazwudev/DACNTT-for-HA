import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';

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

  Future<String> getImageUrl(String path) async {
    final ref = FirebaseStorage.instance.ref().child(path);
    return await ref.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: onPickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundImage: userInfo["photoUrl"] != null
                  ? NetworkImage(userInfo["photoUrl"])
                  : null,
              child: userInfo["photoUrl"] == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userInfo['displayName'] ?? 'Tên không xác định',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            userInfo['email'] ?? 'Email không xác định',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onEditProfile,
            child: const Text('Chỉnh sửa thông tin'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onLogout,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}