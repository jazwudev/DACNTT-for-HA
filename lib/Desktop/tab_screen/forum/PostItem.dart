// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:my_project/Api/UserService.dart';

class PostItem extends StatelessWidget {
  final dynamic post;
  final String userId;
  final Function(String postId) onLike;
  final Function(String postId) onUnlike;
  final Function(String postId) onComment;

  const PostItem({
    super.key,
    required this.post,
    required this.userId,
    required this.onLike,
    required this.onUnlike,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    final isLiked = post['likedBy'] != null && post['likedBy'][userId] == true;

    return FutureBuilder<Map<String, dynamic>>(
      future: UserService().getUserProfile(post['userId']),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (userSnapshot.hasError) {
          return Center(child: Text('Error: ${userSnapshot.error}'));
        } else if (!userSnapshot.hasData) {
          return const Center(child: Text('User not found'));
        } else {
          final userProfile = userSnapshot.data!;
          final username = userProfile['username'] ?? 'username';
          final avatarUrl = userProfile['photoUrl'];

          return Container(
            margin: const EdgeInsets.only(bottom: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.withOpacity(0.1),
                            radius: 15,
                            child: avatarUrl != null && avatarUrl is String
                                ? Image.network(
                                    avatarUrl,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    'assets/images/profile.png',
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                username,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "What's new",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (post['content'] != null && post['content'] is String && (post['content'] as String).isNotEmpty)
                                      Text(
                                        post['content'] as String,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                        ),
                                      ),
                                    const SizedBox(height: 4),

                                    if (post['hashtags'] != null && post['hashtags'] is List)
                                      Wrap(
                                        spacing: 4.0,
                                        children: (post['hashtags'] as List<dynamic>)
                                            .map<Widget>((hashtag) => Chip(
                                                  label: Text(
                                                    '#$hashtag',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                  backgroundColor: Colors.blue.withOpacity(0.1),
                                                ))
                                            .toList(),
                                      ),

                                    const SizedBox(height: 8),

                                    if (post['fileUrl'] != null && post['fileUrl']['url'] != null && post['fileUrl']['url'] is String)
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(5),
                                          color: Colors.yellow,
                                        ),
                                        child: Image.network(
                                          post['fileUrl']['url'],
                                          width: 550,
                                          height: 200,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(
                  color: Color(0xfff5f6fc),
                  thickness: 1,
                  height: 1,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                          size: 16,
                          color: isLiked ? Colors.blue : Colors.grey,
                        ),
                        onPressed: () {
                          if (isLiked) {
                            onUnlike(post['id']);
                          } else {
                            onLike(post['id']);
                          }
                        },
                      ),
                      Text(
                        '${post['likes'] ?? 0} Likes',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.comment, size: 16),
                        onPressed: () {
                          onComment(post['id']);
                        },
                      ),
                      Text(
                        '${post['comments']?.length ?? 0} Comments',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}