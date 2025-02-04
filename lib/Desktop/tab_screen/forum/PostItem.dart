// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:my_project/Api/UserService.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PostItem extends StatefulWidget {
  final dynamic post;
  final Function(String postId) onComment;
  final Function(String postId, String content, String? file) onUpdate;
  final Function(String postId) onDelete;

  const PostItem({
    super.key,
    required this.post,
    required this.onComment,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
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
    String? userId;
    if (kIsWeb) {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      userId = await secureStorage.read(key: 'userId');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      userId = prefs.getString('userId');
    }

    return userId ?? '';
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

  Widget _buildImageItem(String imageUrl) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.withOpacity(0.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain, // Hiển thị toàn bộ ảnh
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

    if (imageUrls.isEmpty) {
      return const SizedBox.shrink();
    }

    if (imageUrls.length == 1) {
      return _buildSingleImage(imageUrls[0]);
    } else {
      return _buildScrollableImages(imageUrls);
    }
  }

  Widget _buildScrollableImages(List<String> imageUrls) {
    return Container(
      margin: const EdgeInsets.only(top: 8.0),
      height: 200, // Fixed height for the scroll container
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(
              right: index != imageUrls.length - 1 ? 8.0 : 0,
            ),
            width: 200, // Fixed width for each image container
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.withOpacity(0.1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrls[index],
                fit: BoxFit.cover,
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
        },
      ),
    );
  }

  Widget _buildSingleImage(String imageUrl) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageWidth = constraints.maxWidth * 0.7;
        return Container(
          width: imageWidth,
          margin: const EdgeInsets.only(top: 8.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.withOpacity(0.1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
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
          ),
        );
      },
    );
  }

  Widget _buildFourOrMoreImages(List<String> imageUrls) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: imageUrls.length,
      itemBuilder: (context, index) {
        return _buildImageItem(imageUrls[index]);
      },
    );
  }

  String _parseImageUrl(String jsonString) {
    try {
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      return jsonData['url'] as String;
    } catch (e) {
      print('Error parsing image URL: $e');
      return '';
    }
  }

  void _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        title: const Text(
          'Delete Post',
          style: TextStyle(fontSize: 18),
        ),
        content: const Text(
          'Are you sure you want to delete this post?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontSize: 14, color: Colors.red),
            ),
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
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (userSnapshot.hasError) {
          return Center(child: Text('Error: ${userSnapshot.error}'));
        } else if (!userSnapshot.hasData) {
          return const Center(child: Text('User not found'));
        } else {
          final userProfile = userSnapshot.data!;
          final username = userProfile['displayName'] ?? 'username';
          final avatar = userProfile['photoUrl'] ?? '';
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
                            backgroundImage: avatar.isNotEmpty
                                ? NetworkImage(avatar)
                                : const AssetImage('assets/images/profile.png')
                                    as ImageProvider,
                            onBackgroundImageError: (exception, stackTrace) {},
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      username,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 6,
                                    ),
                                    Text(
                                      DateFormat('dd/MM/yyyy HH:mm').format(
                                        DateTime.fromMillisecondsSinceEpoch(
                                            widget.post['timestamp']),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (widget.post['content'] != null &&
                                          widget.post['content'] is String &&
                                          (widget.post['content'] as String)
                                              .isNotEmpty)
                                        Text(
                                          widget.post['content'] as String,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.black,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      if (widget.post['hashtags'] != null &&
                                          widget.post['hashtags'] is List)
                                        Wrap(
                                          spacing: 4.0,
                                          children: (widget.post['hashtags']
                                                  as List<dynamic>)
                                              .map<Widget>(
                                                (hashtag) => Chip(
                                                  label: Text(
                                                    '#$hashtag',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                  backgroundColor: Colors.blue
                                                      .withOpacity(0.1),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      const SizedBox(height: 8),
                                      if (widget.post['fileUrls'] != null &&
                                          widget.post['fileUrls'] is List)
                                        _buildImageGrid(widget.post['fileUrls']
                                            as List<dynamic>),
                                    ],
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
                      // Like Button với text
                      TextButton.icon(
                        icon: FaIcon(
                          isLiked
                              ? FontAwesomeIcons.solidHeart
                              : FontAwesomeIcons.heart,
                          size: 16,
                          color: isLiked ? Colors.red : Colors.grey,
                        ),
                        label: Text(
                          '$likesCount Likes',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        onPressed: _toggleLike,
                      ),
                      const SizedBox(width: 16),

                      // Comment Button với text
                      TextButton.icon(
                        icon: const FaIcon(
                          FontAwesomeIcons.commentDots,
                          size: 16,
                          color: Colors.grey,
                        ),
                        label: Text(
                          '${widget.post['comments']?.length ?? 0} Comments',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        onPressed: () {
                          widget.onComment(widget.post['id']);
                        },
                      ),
                      const Spacer(),

                      if (currentUserId == widget.post['userId'])
                        IconButton(
                          icon: const FaIcon(
                            FontAwesomeIcons.pen,
                            size: 16,
                            color: Colors.grey,
                          ),
                          onPressed: isEditing ? _submitEdit : _startEditing,
                        ),

                      if (currentUserId == widget.post['userId'])
                        IconButton(
                          icon: const FaIcon(
                            FontAwesomeIcons.trash,
                            size: 16,
                            color: Colors.grey,
                          ),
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
