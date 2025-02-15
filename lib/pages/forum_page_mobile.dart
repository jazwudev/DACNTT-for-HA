import 'package:flutter/material.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/pages/forum_appbar_mobile.dart';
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

  List<dynamic> _posts = [];
  int _currentPage = 1;
  final int _limit = 10;
  bool _isLoading = false;
  bool _hasMore = true;
  String errorMessage = '';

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
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newPosts =
          await ForumService.getPosts(page: _currentPage, limit: _limit);

      newPosts.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

      if (mounted) {
        setState(() {
          _posts.addAll(newPosts);
          _isLoading = false;
          if (newPosts.length < _limit) {
            _hasMore = false;
          }
          _currentPage++;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load posts: $e')),
        );
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadPosts();
    }
  }

  Future<void> _loadUserPosts() async {
    try {
      final posts = await ForumService.getPostsByUserId(widget.userData!['uid']);

      if (mounted) {
        setState(() {
          _posts = posts;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load user posts: $e';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user posts: $e')),
        );
      }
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
              if (postId.isEmpty) {
                throw Exception('Post ID is empty');
              }

              await PostActions.handleAddComment(
                  postId, widget.userData!['uid'], content, setState, _posts);
              await _loadUserPosts();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add comment: $e')),
                );
              }
            }
          }, 
          userId: widget.userData!['uid'],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF3F3F3),
      appBar: ForumAppbarMobile(
        userId: widget.userData!['uid'],
        onDataReceived: (groupId, groupName) {},
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _posts.clear();
            _currentPage = 1;
            _hasMore = true;
          });
          await _loadPosts();
        },
        child: ListView.builder(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          itemCount: _posts.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _posts.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final post = _posts[index];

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
                onUpdate: (String postId, String content, String? file) {},
                onDelete: (String postId) {}, 
                userId: '',
              ),
            );
          },
        ),
      ),
    );
  }
}
