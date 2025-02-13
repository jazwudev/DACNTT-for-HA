// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommentModal extends StatefulWidget {
  final String postId;
  final List<dynamic> comments;
  final Function(String postId, String content) onAddComment;

  const CommentModal({
    super.key,
    required this.postId,
    required this.comments,
    required this.onAddComment,
  });

  @override
  State<CommentModal> createState() => _CommentModalState();
}

class _CommentModalState extends State<CommentModal> {
  final TextEditingController _commentController = TextEditingController();
  List<dynamic> _comments = [];

  @override
  void initState() {
    super.initState();
    _comments = widget.comments;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment(String content) async {
    try {
      String? userId;
      if (kIsWeb) {
        const FlutterSecureStorage secureStorage = FlutterSecureStorage();
        userId = await secureStorage.read(key: 'userId');
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        userId = prefs.getString('userId');
      }
      if (userId == null || userId.isEmpty) {
        throw Exception('User ID is null or empty');
      }
      if (content.isEmpty) {
        throw Exception('Content is empty');
      }

      final newComment = {
        'userId': userId,
        'content': content,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      setState(() {
        _comments.add(newComment);
      });
      widget.onAddComment(widget.postId, content);
    } catch (e) {
      if (mounted) {
        Future.delayed(Duration.zero, () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to add comment: $e')),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text(
          'Comments',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  itemCount: _comments.length,
                  itemBuilder: (context, index) {
                    final comment = _comments[index];
                    return _buildCommentTile(comment);
                  },
                ),
              ),
              const Divider(),
              _buildCommentInput(),
            ],
          ),
        ),
      ),
    );
  }

  final Map<String, Map<String, dynamic>> _userProfileCache = {};

  Widget _buildCommentTile(Map<String, dynamic> comment) {
    return FutureBuilder<Map<String, dynamic>>(
      future: Future.sync(() => _getUserProfile(comment['userId'])),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return _buildSkeletonCommentTile();
        }

        if (!userSnapshot.hasData) {
          return _buildEmptyCommentTile();
        }

        return _buildLoadedCommentTile(comment, userSnapshot.data!);
      },
    );
  }

  Future<Map<String, dynamic>> _getUserProfile(String userId) async {

    if (_userProfileCache.containsKey(userId)) {
      return _userProfileCache[userId]!;
    }

    final userProfile = await UserService().getUserProfile(userId);
    _userProfileCache[userId] = userProfile;
    return userProfile;
  }

  Widget _buildSkeletonCommentTile() {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFE0E0E0),
          shape: BoxShape.circle,
        ),
      ),
      title: Container(
        width: 100,
        height: 16,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      subtitle: Container(
        width: double.infinity,
        height: 14,
        decoration: BoxDecoration(
          color: const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildEmptyCommentTile() {
    return const SizedBox.shrink();
  }

  Widget _buildLoadedCommentTile(
    Map<String, dynamic> comment,
    Map<String, dynamic> userProfile,
  ) {
    final username = userProfile['displayName'] ?? 'username';
    final avatarUrl = userProfile['photoUrl'];

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue.withAlpha((0.1 * 255).toInt()),
        child: avatarUrl != null && avatarUrl is String
            ? Image.network(
                avatarUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/profile.png',
                  fit: BoxFit.cover,
                ),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              )
            : Image.asset(
                'assets/images/profile.png',
                fit: BoxFit.cover,
              ),
      ),
      title: Text(
        username,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        comment['content'],
        style: const TextStyle(
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: _commentController,
              label: 'Write a comment...',
              width: double.infinity * 0.7,
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () {
              final content = _commentController.text.trim();
              if (content.isNotEmpty) {
                _addComment(content);
                _commentController.clear();
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            child: const Text(
              'Đăng',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}