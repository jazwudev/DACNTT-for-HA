// ignore_for_file: deprecated_member_use

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';
import 'dart:convert';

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
  Widget _buildImageItem(String imageUrl, {bool isLarge = false, int imageCount = 1}) {
    final double screenWidth = MediaQuery.of(context).size.width;

    // Giảm kích thước ảnh còn 50% so với phiên bản trước
    final double imageWidth = isLarge
        ? screenWidth * 0.2  // Ảnh lớn 20% chiều rộng màn hình
        : screenWidth * 0.1;  // Ảnh nhỏ 10% chiều rộng màn hình

    return Container(
      width: imageWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.withOpacity(0.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain,
          width: imageWidth,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.broken_image,
                color: Colors.grey,
              ),
            );
          },
        ),
      ),
    );
  }


  Widget _buildImageGrid(List<dynamic> fileUrls) {
    final List<String> imageUrls = fileUrls.map((fileUrl) {
      return _parseImageUrl(fileUrl as String);
    }).toList();

    final int imageCount = imageUrls.length;

    if (imageCount == 1) {
      // Hiển thị 1 ảnh lớn
      return _buildImageItem(imageUrls[0], isLarge: true, imageCount: imageCount);
    } else if (imageCount == 2) {
      // Hiển thị 2 ảnh cạnh nhau
      return Row(
        children: [
          Expanded(child: _buildImageItem(imageUrls[0], imageCount: imageCount)),
          const SizedBox(width: 4),
          Expanded(child: _buildImageItem(imageUrls[1], imageCount: imageCount)),
        ],
      );
    } else if (imageCount == 3) {
      // Hiển thị ảnh đầu tiên lớn, 2 ảnh nhỏ bên dưới
      return Column(
        children: [
          _buildImageItem(imageUrls[0], isLarge: true, imageCount: imageCount),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: _buildImageItem(imageUrls[1], imageCount: imageCount)),
              const SizedBox(width: 4),
              Expanded(child: _buildImageItem(imageUrls[2], imageCount: imageCount)),
            ],
          ),
        ],
      );
    } else if (imageCount >= 4) {
      // Hiển thị lưới ảnh 2x2
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 1, // Tỉ lệ 1:1
        ),
        itemCount: min(imageCount, 4), // Giới hạn 4 ảnh
        itemBuilder: (context, index) {
          return _buildImageItem(imageUrls[index], imageCount: imageCount);
        },
      );
    }

    return const SizedBox.shrink();
  }


  // Hàm để phân tích cú pháp chuỗi JSON và trích xuất URL
  String _parseImageUrl(String jsonString) {
    try {
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      return jsonData['url'] as String;
    } catch (e) {
      print('Error parsing image URL: $e');
      return ''; // Trả về chuỗi rỗng nếu có lỗi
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
                                : Image.asset(
                                    'assets/images/profile.png',
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          const SizedBox(width: 8),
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
                                    if (widget.post['content'] != null && widget.post['content'] is String && (widget.post['content'] as String).isNotEmpty)
                                      Text(
                                        widget.post['content'] as String,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                        ),
                                      ),
                                    const SizedBox(height: 4),
                                    if (widget.post['hashtags'] != null && widget.post['hashtags'] is List)
                                      Wrap(
                                        spacing: 4.0,
                                        children: (widget.post['hashtags'] as List<dynamic>)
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
                                  if (widget.post['fileUrl'] != null && widget.post['fileUrl']['url'] != null && widget.post['fileUrl']['url'] is String)
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.yellow,
                                      ),
                                      constraints: BoxConstraints(
                                        maxWidth: MediaQuery.of(context).size.width * 0.8,
                                        maxHeight: MediaQuery.of(context).size.height * 0.4,
                                      ),
                                      child: Image.network(
                                        widget.post['fileUrl']['url'],
                                        fit: BoxFit.contain,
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
