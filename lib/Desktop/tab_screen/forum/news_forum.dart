import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Desktop/tab_screen/forum/PostActions.dart';
import 'package:zap/Desktop/tab_screen/forum/PostItem.dart';
import 'package:zap/Desktop/tab_screen/forum/UserPostsScreen.dart';
import 'package:zap/Desktop/tab_screen/forum/new_post.dart';
import 'package:zap/Desktop/tab_screen/forum/comment_modal.dart';

import 'package:intl/intl.dart';
import 'package:zap/Desktop/tab_screen/forum/widgets/createGroupButton.dart';

class NewsForum extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const NewsForum({
    super.key, 
    required this.userData, 
  });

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
  final ChatService chatService = ChatService();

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
      newPosts.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

      if (mounted) {
        setState(() {
          posts.addAll(newPosts);
          isLoading = false;
          if (newPosts.length < limit) {
            hasMore = false;
          }
          currentPage++;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        if (kDebugMode) {
          print('Failed to load posts: $e');
        }
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadPosts();
    }
  }

  void _showCommentModal(String postId, List<dynamic> comments) {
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
        );
      },
    );
  }

  String formatTimestamp(dynamic timestamp) {
    try {
      if (timestamp == null) {
        return '';
      }

      DateTime dateTime;

      if (timestamp is String) {
        if (RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}.\d{3}Z$')
            .hasMatch(timestamp)) {
          dateTime = DateTime.parse(timestamp);
        } else {
          return '';
        }
      } else if (timestamp is int) {
        if (timestamp > 0) {
          dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        } else {
          return '';
        }
      } else {
        return '';
      }

      final format = DateFormat('HH:mm');
      return format.format(dateTime);
    } catch (e) {
      if (kDebugMode) {
        print('Error formatting timestamp: $e');
      }
      return '';
    }
  }



  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      children: [
        AppBar(
          backgroundColor: Colors.white,
          title: screenWidth < 800
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PopupMenuButton<int>(
                      icon: const Icon(
                        FontAwesomeIcons.bars,
                        color: Colors.black54,
                        size: 20,
                      ),
                      color: Colors.white,
                      itemBuilder: (context) => [
                        PopupMenuItem<int>(
                          value: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.black54),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: TextButton(
                                  onPressed: () async {
                                    if (context.mounted) {
                                      final shouldRefresh =
                                          await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                            UserPostsScreen(userId: widget.userData!['uid']),
                                        ),
                                      );
                                      if (shouldRefresh == true) {
                                        _refreshPosts();
                                      }
                                    }
                                  },
                                  child: const Text(
                                    'View Your Posts',
                                    style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              NewPostButton(
                                userData: widget.userData,
                                onPostUploaded: _refreshPosts,
                              ),
                              const SizedBox(height: 8),
                              CreateGroupButton(userId: widget.userData!['uid']),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {},
                    ),
                  ],
                )
              : Row(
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
                          if (context.mounted) {
                            final shouldRefresh = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserPostsScreen(userId: widget.userData!['uid'],),
                              ),
                            );
                            if (shouldRefresh == true) {
                              _refreshPosts();
                            }
                          }
                        },
                        child: const Text(
                          'View Your Posts',
                          style: TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    NewPostButton(
                      userData: widget.userData,
                      onPostUploaded: _refreshPosts,
                    ),
                    const SizedBox(width: 12),
                    CreateGroupButton(userId: widget.userData!['uid']),
                  ],
                ),
        ),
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
                  userId: widget.userData!['uid'],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
