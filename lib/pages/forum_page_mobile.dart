import 'package:flutter/material.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExercisesPage.dart';
import 'package:my_project/pages/Vocabularies/topics_page.dart';
import 'package:my_project/pages/forum_appbar_mobile.dart'; // Import ForumAppbarMobile
import 'package:my_project/Desktop/tab_screen/forum/PostActions.dart';
import 'package:my_project/Desktop/tab_screen/forum/PostItem.dart';
import 'package:my_project/Desktop/tab_screen/forum/comment_modal.dart';

class ForumPageMobile extends StatefulWidget {
  const ForumPageMobile({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ForumPageMobileState createState() => _ForumPageMobileState();
}

class _ForumPageMobileState extends State<ForumPageMobile> {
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
      final newPosts =
          await ForumService.getPosts(page: currentPage, limit: limit);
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
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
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
              String? userId =
                  await const FlutterSecureStorage().read(key: 'userId');
              if (userId == null) {
                throw Exception('User ID is null: $userId');
              }
              await PostActions.handleAddComment(
                  postId, userId, content, setState, posts);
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
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: ForumAppbarMobile(
        userInfo: _loadUserInfo(),
        onDataReceived: (groupId, groupName) {},
      ),
      body: Column(
        children: [],
      ),
    );
  }

  Future<Map<String, dynamic>> _loadUserInfo() async {
    return {
      "displayName": "Người dùng",
      "email": "email@example.com",
      "photoUrl": null,
    };
  }
}
