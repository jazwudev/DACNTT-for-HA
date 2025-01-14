// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/ForumService.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostItem.dart';
import 'package:my_project/Desktop/tab_screen/forum/UserPostsScreen.dart';
import 'package:my_project/Desktop/tab_screen/forum/new_post.dart';
import 'package:my_project/Desktop/tab_screen/forum/comment_modal.dart';

class NewsForum extends StatefulWidget {
  final Future<Map<String, dynamic>> userInfo;
  const NewsForum({super.key, required this.userInfo});

  @override
  State<NewsForum> createState() => _NewsForumState();
}

class _NewsForumState extends State<NewsForum> {
  final ScrollController _scrollController = ScrollController();
  List<dynamic> posts = [];
  int currentPage = 1;
  final int limit = 10;
  bool isLoading = false;
  bool hasMore = true;
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _refreshPosts() async {
    setState(() {
      posts.clear();
      currentPage = 1;
      hasMore = true;
    });
    await _loadPosts();
  }

  Future<void> _loadPosts() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
    });

    try {
      final newPosts = await ForumService.getPosts(page: currentPage, limit: limit);
      setState(() {
        posts.addAll(newPosts);
        isLoading = false;
        if (newPosts.length < limit) {
          hasMore = false;
        }
        currentPage++;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load posts: $e')),
      );
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      _loadPosts();
    }
  }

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
              String? userId = await const FlutterSecureStorage().read(key: 'userId');
              if (userId == null) {
                throw Exception('User ID is null: $userId');
              }
              await PostActions.handleAddComment(postId, userId, content, setState, posts);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () async {
                  final shouldRefresh = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UserPostsScreen()),
                  );

                  // Kiểm tra nếu cần refresh giao diện
                  if (shouldRefresh == true) {
                    _refreshPosts(); // Gọi hàm để làm mới UI hoặc dữ liệu trên màn hình A
                  }
                },
                child: const Text(
                  'View Your Posts',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5,),
            NewPostButton(
              userInfo: widget.userInfo,
              onPostUploaded: _refreshPosts,
            ),
          ],

        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  posts.clear();
                  currentPage = 1;
                  hasMore = true;
                });
                await _loadPosts();
              },
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                itemCount: posts.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == posts.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final post = posts[index];

                  return PostItem(
                    post: post,
                    onComment: (postId) {
                      _showCommentModal(postId, post['comments'] ?? []);
                    },
                    onUpdate: (String postId, String content, String? file) {},
                    onDelete: (String postId) {},
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}