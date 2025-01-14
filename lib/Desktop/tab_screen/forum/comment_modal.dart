// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';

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
    String? userId = await const FlutterSecureStorage().read(key: 'userId');
    final newComment = {
      'userId': userId,
      'content': content,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    setState(() {
      _comments.add(newComment);
    });
    widget.onAddComment(widget.postId, content);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            Navigator.of(context).pop(); // Đóng CommentModal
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
                    return FutureBuilder<Map<String, dynamic>>(
                      future: UserService().getUserProfile(comment['userId']),
                      builder: (context, userSnapshot) {
                        if (userSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const ListTile(
                            leading: CircularProgressIndicator(),
                            title: Text('Loading...'),
                          );
                        } else if (userSnapshot.hasError) {
                          return ListTile(
                            leading: const Icon(Icons.error, color: Colors.red),
                            title: Text('Error: ${userSnapshot.error}'),
                          );
                        } else if (!userSnapshot.hasData) {
                          return const ListTile(
                            leading: Icon(Icons.warning, color: Colors.orange),
                            title: Text('User not found'),
                          );
                        } else {
                          final userProfile = userSnapshot.data!;
                          final username =
                              userProfile['username'] ?? 'username';
                          final avatarUrl = userProfile['photoUrl'];

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(0.1),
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
                            title: Text(username),
                            subtitle: Text(comment['content']),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.only(
                    top: 8.0), // Padding cho phần nhập comment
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
