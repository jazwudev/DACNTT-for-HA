import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/pages/Forum/forum_appbar_mobile.dart';
import 'package:zap/Desktop/tab_screen/forum/PostActions.dart';
import 'package:zap/Desktop/tab_screen/forum/PostItem.dart';
import 'package:zap/Desktop/tab_screen/forum/comment_modal.dart';

class ForumPageMobile extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const ForumPageMobile({super.key, required this.userData});

  @override
  ForumPageMobileState createState() => ForumPageMobileState();
}

class ForumPageMobileState extends State<ForumPageMobile> {
  final ScrollController _scrollController = ScrollController();
  List<dynamic> posts = [];
  int currentPage = 1;
  final int limit = 10;
  bool isLoading = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    try {
      final newPosts =
          await ForumService.getPosts(page: currentPage, limit: limit);
      newPosts.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

      if (mounted) {
        setState(() {
          posts.addAll(newPosts);
          isLoading = false;
          hasMore = newPosts.length >= limit;
          currentPage++;
        });
      }
    } catch (e) {
      if (kDebugMode) print('Failed to load posts: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      _loadPosts();
    }
  }

  void _showCommentModal(String postId, List<dynamic> comments) {
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => CommentModal(
        postId: postId,
        comments: comments,
        onAddComment: (postId, content) async {
          try {
            if (mounted) {
              await PostActions.handleAddComment(
                  postId, widget.userData!['uid'], content, setState, posts);
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to add comment: $e')),
              );
            }
          }
        },
        userId: widget.userData!['uid'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.userData?['uid'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: ForumAppbarMobile(
        userData: widget.userData,
        onDataReceived: (groupId, groupName) {},
      ),
      body: RefreshIndicator(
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

            return Card(
              margin: const EdgeInsets.all(8.0),
              child: PostItem(
                post: post,
                onComment: (postId) {
                  if (postId.isNotEmpty) {
                    _showCommentModal(postId, post['comments'] ?? []);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Post ID is invalid')),
                    );
                  }
                },
                onUpdate: (postId, content, file) {},
                onDelete: (postId) {},
                userId: userId,
              ),
            );
          },
        ),
      ),
    );
  }
}
