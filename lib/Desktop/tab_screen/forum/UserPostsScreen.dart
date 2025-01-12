import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/ForumService.dart'; // Import service để gọi API
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostItem.dart';
import 'package:my_project/Desktop/tab_screen/forum/comment_modal.dart';
import 'package:my_project/Desktop/tab_screen/forum/forum.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserPostsScreen extends StatefulWidget {
  const UserPostsScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _UserPostsScreenState createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  List<dynamic> userPosts = [];
  bool isLoading = true;
  String errorMessage = '';

  void _showCommentModal(String postId, List<dynamic> comments) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return CommentModal(
          postId: postId,
          comments: comments,
          onAddComment: (postId, content) async {
            try {
              String? userId = '';
              if (kIsWeb) {
                userId = await const FlutterSecureStorage().read(key: 'userId');
              } else {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                userId = prefs.getString('userId');
              }
              if (userId == null) {
                throw Exception('User ID is null: $userId');
              }
              await PostActions.handleAddComment(
                  postId, userId, content, setState, userPosts);
              await _loadUserPosts();
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to add comment: $e')),
              );
            }
          },
        );
      },
    );
  }

  Future<void> _handleUpdatePost(String postId, String content, String? file) async {
    try {
      final updatedPost = await ForumService.updatePost(
        postId: postId,
        content: content,
        file: file,
      );
      setState(() {
        final index = userPosts.indexWhere((post) => post['id'] == postId);
        if (index != -1) {
          userPosts[index] = updatedPost;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update post: $e')),
      );
    }
  }

  Future<void> _handleDeletePost(String postId) async {
    try {
      await ForumService.deletePost(postId);
      setState(() {
        userPosts.removeWhere((post) => post['id'] == postId);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete post: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserPosts();
  }

  Future<void> _loadUserPosts() async {
    try {
      String? userId = '';
      if (kIsWeb) {
        userId = await const FlutterSecureStorage().read(key: 'userId');
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        userId = prefs.getString('userId');
      }
      if (userId == null) {
        throw Exception('User ID is null');
      }
      final posts = await ForumService.getPostsByUserId(userId);
      setState(() {
        userPosts = posts;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load posts: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Posts'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context, true);
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(child: Text(errorMessage))
          : userPosts.isEmpty
          ? const Center(child: Text('No posts found'))
          : Center( // Center the ListView vertically
        child: Container(
          width: 1080, // Width is 80% of the screen width
          child: ListView.builder(
            itemCount: userPosts.length,
            itemBuilder: (context, index) {
              final post = userPosts[index];
              return PostItem(
                post: post,
                onComment: (postId) {
                  _showCommentModal(postId, post['comments'] ?? []);
                },
                onUpdate: (postId, content, file) {
                  _handleUpdatePost(postId, content, file);
                },
                onDelete: (postId) {
                  _handleDeletePost(postId);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}