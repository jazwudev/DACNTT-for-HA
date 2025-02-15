import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/Desktop/tab_screen/forum/PostActions.dart';
import 'package:zap/Desktop/tab_screen/forum/PostItem.dart';
import 'package:zap/Desktop/tab_screen/forum/comment_modal.dart';

class UserPostsScreen extends StatefulWidget {
  final String? userId;
  const UserPostsScreen({super.key, required this.userId});

  @override
  UserPostsScreenState createState() => UserPostsScreenState();
}

class UserPostsScreenState extends State<UserPostsScreen> {
  List<dynamic> userPosts = [];
  bool isLoading = true;
  String errorMessage = '';

  void _showCommentModal(String postId, List<dynamic> comments) {
    if (!mounted) return;

    Future.delayed(Duration.zero, () {
      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return CommentModal(
            postId: postId,
            comments: comments,
            onAddComment: (postId, content) async {
              try {
                if (!mounted) return;
                await PostActions.handleAddComment(
                    postId, widget.userId!, content, setState, userPosts);

                if (mounted) {
                  await _loadUserPosts();
                }
              } catch (e) {
                Future.delayed(Duration.zero, () {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to add comment: $e')),
                    );
                  }
                });
              }
            }, 
            userId: widget.userId,
          );
        },
      );
    });
  }

  Future<void> _handleUpdatePost(
      String postId, String content, String? file) async {
    try {
      final updatedPost = await ForumService.updatePost(
        postId: postId,
        content: content,
        file: file,
      );
      if (mounted) {
        setState(() {
          final index = userPosts.indexWhere((post) => post['id'] == postId);
          if (index != -1) {
            userPosts[index] = updatedPost;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update post: $e')),
        );
      }
    }
  }

  Future<void> _handleDeletePost(String postId) async {
    try {
      await ForumService.deletePost(postId);
      if (mounted) {
        setState(() {
          userPosts.removeWhere((post) => post['id'] == postId);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete post: $e')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserPosts();
  }

  Future<void> _loadUserPosts() async {
    try {
      final posts = await ForumService.getPostsByUserId(widget.userId!);
      if (mounted) {
        setState(() {
          userPosts = posts;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load posts: $e';
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'My Posts',
          style: TextStyle(
            fontSize: 18,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const FaIcon(FontAwesomeIcons.arrowLeft,
              size: 18, color: Colors.black87),
          onPressed: () {
            if (context.mounted) {
              Navigator.pop(context, true);
            }
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey[300],
            height: 1.0,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : userPosts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(FontAwesomeIcons.solidFile,
                              size: 60, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No posts found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.6,
                        child: ListView.builder(
                          itemCount: userPosts.length,
                          itemBuilder: (context, index) {
                            final post = userPosts[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                                horizontal: 16.0,
                              ), // Thêm padding
                              child: PostItem(
                                post: post,
                                onComment: (postId) {
                                  _showCommentModal(
                                      postId, post['comments'] ?? []);
                                },
                                onUpdate: (postId, content, file) {
                                  _handleUpdatePost(postId, content, file);
                                },
                                onDelete: (postId) {
                                  _handleDeletePost(postId);
                                }, 
                                userId: widget.userId,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
    );
  }
}
