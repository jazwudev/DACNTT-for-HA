// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';

class PostItem extends StatefulWidget {
  final dynamic post;
  final Function(String postId) onComment;
  final Function(String postId, String content, String? file)
      onUpdate; // Thêm onUpdate
  final Function(String postId) onDelete; // Thêm onDelete

  const PostItem({
    super.key,
    required this.post,
    required this.onComment,
    required this.onUpdate, // Thêm vào constructor
    required this.onDelete, // Thêm vào constructor
  });

  @override
  // ignore: library_private_types_in_public_api
  _PostItemState createState() => _PostItemState();
}

class _PostItemState extends State<PostItem> {
  late bool isLiked;
  late int likesCount;
  late String currentUserId;
  late TextEditingController _editController;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    isLiked = false;
    likesCount = widget.post['likes'] ?? 0;
    _editController = TextEditingController(text: widget.post['content']);
    _initializeState();
  }

  Future<void> _initializeState() async {
    currentUserId = await _getCurrentUserId();
    setState(() {
      isLiked = widget.post['likedBy'] != null &&
          widget.post['likedBy'][currentUserId] == true;
    });
  }

  Future<String> _getCurrentUserId() async {
    const storage = FlutterSecureStorage();
    return await storage.read(key: 'userId') ?? '';
  }

  void _toggleLike() async {
    setState(() {
      if (isLiked) {
        likesCount--;
        widget.post['likedBy'].remove(currentUserId);
      } else {
        likesCount++;
        widget.post['likedBy'][currentUserId] = true;
      }
      isLiked = !isLiked;
    });

    try {
      if (isLiked) {
        await PostActions.handleLike(
            widget.post['id'], currentUserId, setState, [widget.post]);
      } else {
        await PostActions.handleUnlike(
            widget.post['id'], currentUserId, setState, [widget.post]);
      }
    } catch (e) {
      setState(() {
        if (isLiked) {
          likesCount--;
          widget.post['likedBy'].remove(currentUserId);
        } else {
          likesCount++;
          widget.post['likedBy'][currentUserId] = true;
        }
        isLiked = !isLiked;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle like: $e')),
      );
    }
  }

  void _startEditing() {
    setState(() {
      isEditing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      isEditing = false;
      _editController.text = widget.post['content'];
    });
  }

  void _submitEdit() async {
    final newContent = _editController.text;
    if (newContent.isNotEmpty) {
      try {
        await widget.onUpdate(
            widget.post['id'], newContent, widget.post['fileUrl']?['url']);
        setState(() {
          widget.post['content'] = newContent;
          isEditing = false;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update post: $e')),
        );
      }
    }
  }

  void _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await widget.onDelete(widget.post['id']);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete post: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: UserService().getUserProfile(widget.post['userId']),
      builder: (context, userSnapshot) {
        // Kiểm tra trạng thái của FutureBuilder
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (userSnapshot.hasError) {
          return Center(child: Text('Error: ${userSnapshot.error}'));
        } else if (!userSnapshot.hasData) {
          return const Center(child: Text('User not found'));
        } else {
          final userProfile = userSnapshot.data!;
          final username = userProfile['displayName'] ?? 'username';
          final avatarUrl = userProfile['photoUrl'];

          // In ra dữ liệu để kiểm tra
          print('Post Data: ${widget.post}');
          print('User Profile: $userProfile');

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
                                : Text(username[
                                    0]), // Fallback nếu không có avatar
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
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
                                if (widget.post['content'] != null &&
                                    widget.post['content'] is String &&
                                    (widget.post['content'] as String)
                                        .isNotEmpty)
                                  Text(
                                    widget.post['content'] as String,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                const SizedBox(height: 4),
                                if (widget.post['hashtags'] != null &&
                                    widget.post['hashtags'] is List)
                                  Wrap(
                                    spacing: 4.0,
                                    children: (widget.post['hashtags']
                                            as List<dynamic>)
                                        .map<Widget>((hashtag) => Chip(
                                              label: Text(
                                                '#$hashtag',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.blue,
                                                ),
                                              ),
                                              backgroundColor:
                                                  Colors.blue.withOpacity(0.1),
                                            ))
                                        .toList(),
                                  ),
                                const SizedBox(height: 8),
                                if (widget.post['fileUrl'] != null &&
                                    widget.post['fileUrl']['url'] != null &&
                                    widget.post['fileUrl']['url'] is String)
                                  Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.8,
                                      maxHeight:
                                          MediaQuery.of(context).size.height *
                                              0.4,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: Colors.transparent,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(5),
                                      child: Image.network(
                                        widget.post['fileUrl']['url'],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8.0, vertical: 4.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isLiked
                              ? FontAwesomeIcons.solidHeart
                              : FontAwesomeIcons.heart,
                          size: 16,
                          color: isLiked ? Colors.red : Colors.grey,
                        ),
                        onPressed: _toggleLike,
                      ),
                      Text(
                        '$likesCount Likes',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(
                          FontAwesomeIcons.commentDots,
                          size: 16,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          widget.onComment(widget.post['id']);
                        },
                      ),
                      Text(
                        '${widget.post['comments']?.length ?? 0} Comments',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      if (currentUserId == widget.post['userId'])
                        IconButton(
                          icon: const Icon(Icons.edit, size: 16),
                          onPressed: isEditing ? _submitEdit : _startEditing,
                        ),
                      if (currentUserId == widget.post['userId'])
                        IconButton(
                          icon: const Icon(Icons.delete, size: 16),
                          onPressed: _confirmDelete,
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
