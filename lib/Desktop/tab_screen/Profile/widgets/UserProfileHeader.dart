import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
    Widget buildProfileAvatar(String photoUrl) {
      if (photoUrl.isEmpty) {
        return CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          child: const Icon(
            FontAwesomeIcons.solidUser,
            color: Colors.grey,
            size: 20,
          ),
        );
      }

      return CachedNetworkImage(
        imageUrl: photoUrl,
        imageBuilder: (context, imageProvider) => CircleAvatar(
          radius: 30,
          backgroundImage: imageProvider,
        ),
        placeholder: (context, url) => CircleAvatar(
          radius: 30,
          backgroundColor: Colors.grey[200],
          child: const Icon(
            FontAwesomeIcons.solidUser,
            color: Colors.grey,
            size: 20,
          ),
        ),
        errorWidget: (context, url, error) {
          return CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[200],
            child: const Icon(
              FontAwesomeIcons.solidUser,
              color: Colors.grey,
              size: 20,
            ),
          );
        },
      );
    }
    final String displayName = userInfo['displayName'] ?? 'Unnamed User';
    final String email = userInfo['email'] ?? 'No email';
    final String photoUrl = userInfo['photoUrl'] ?? '';

    return Center(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onPickImage,
                child: buildProfileAvatar(photoUrl),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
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
