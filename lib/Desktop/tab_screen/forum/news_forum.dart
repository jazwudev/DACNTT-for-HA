import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Api/ForumService.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Desktop/tab_screen/forum/PostActions.dart';
import 'package:zap/Desktop/tab_screen/forum/PostItem.dart';
import 'package:zap/Desktop/tab_screen/forum/UserPostsScreen.dart';
import 'package:zap/Desktop/tab_screen/forum/new_post.dart';
import 'package:zap/Desktop/tab_screen/forum/comment_modal.dart';
import 'package:badges/badges.dart' as badges;
import 'package:intl/intl.dart';
import 'package:zap/Desktop/tab_screen/forum/CreateGroupModal.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final ChatService chatService = ChatService();
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
    _initializeData();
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
              String? userId = await storage.read(key: 'userId');
              if (userId == null) {
                throw Exception('User ID is null: $userId');
              }
              if (mounted) {
                await PostActions.handleAddComment(
                    postId, userId, content, setState, posts);
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add comment: $e')),
                );
              }
            }
          },
        );
      },
    );
  }

  Future<void> _initializeData() async {
    if (kIsWeb) {
      userId = await storage.read(key: 'userId');
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      userId = pref.getString('userId');
    }

    if (mounted) {
      setState(() {});
    }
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

  Future<List<Map<String, dynamic>>> _fetchConversations() async {
    String? userId = await storage.read(key: 'userId');
    if (userId == null) {
      throw Exception('User ID not found');
    }

    try {
      final response = await chatService.getUserGroups(userId);
      final conversations = await Future.wait(response.map((group) async {
        final unreadCount =
            await chatService.getUnreadMessageCount(group['_id'], userId);
        return {
          '_id': group['_id'] ?? 'Unknown ID',
          'name': group['name'] ?? 'Unknown',
          'avatarUrl': group['avatarUrl'],
          'lastMessage': group['lastMessage'] ??
              {
                'content': 'No message',
                'sender': 'Unknown',
                'timestamp': 'Unknown time',
              },
          'unreadCount': unreadCount,
        };
      }).toList());

      return conversations;
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching conversations: $e');
      }
      throw Exception('Failed to load conversations');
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
                                              const UserPostsScreen(),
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
                                userInfo: widget.userInfo,
                                onPostUploaded: _refreshPosts,
                              ),
                              const SizedBox(height: 8),
                              _CreateGroupButton(userId: userId),
                              const SizedBox(height: 8),
                              _ConversationPopupMenu(
                                fetchConversations: _fetchConversations,
                                formatTimestamp: formatTimestamp,
                                onDataReceived: (groupId, groupName) {},
                              ),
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
                                builder: (context) => const UserPostsScreen(),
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
                      userInfo: widget.userInfo,
                      onPostUploaded: _refreshPosts,
                    ),
                    const SizedBox(width: 12),
                    _CreateGroupButton(userId: userId),
                    const SizedBox(width: 12),
                    _ConversationPopupMenu(
                      fetchConversations: _fetchConversations,
                      formatTimestamp: formatTimestamp,
                      onDataReceived: (groupId, groupName) {
                        // Xử lý dữ liệu nhận được nếu cần
                      },
                    ),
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
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CreateGroupButton extends StatelessWidget {
  final String? userId;

  const _CreateGroupButton({required this.userId});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (userId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User ID not found')),
          );
          return;
        }

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) {
            return FractionallySizedBox(
              heightFactor: 0.9,
              child: CreateGroupModal(
                creatorUserId: userId!,
                onCreateGroup: (String name, List<String> members) async {
                  try {
                    final response = await ChatService().createGroup(
                      name: name,
                      createdBy: userId!,
                      members: members,
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Group created successfully: ${response['message']}'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to create group: $e')),
                      );
                    }
                  }
                },
              ),
            );
          },
        );
      },
      icon: const Icon(
        FontAwesomeIcons.plus,
        color: Colors.black54,
      ),
    );
  }
}

class _ConversationPopupMenu extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> Function() fetchConversations;
  final String Function(dynamic) formatTimestamp;
  final Function(String groupId, String groupName) onDataReceived;

  const _ConversationPopupMenu({
    required this.fetchConversations,
    required this.formatTimestamp,
    required this.onDataReceived,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      color: Colors.white,
      offset: const Offset(0, 40),
      icon: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchConversations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const badges.Badge();
          } else if (snapshot.hasError) {
            return const badges.Badge();
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const badges.Badge();
          } else {
            final conversations = snapshot.data!;
            final totalUnreadCount =
                conversations.fold<int>(0, (sum, conversation) {
              return sum +
                  ((conversation['unreadCount'] as num?)?.toInt() ?? 0);
            });

            return badges.Badge(
              showBadge: totalUnreadCount > 0,
              badgeContent: Text(
                totalUnreadCount.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              child: const Icon(
                EvaIcons.messageCircleOutline,
                color: Color(0xff8492a3),
                size: 20,
              ),
            );
          }
        },
      ),
      onSelected: (value) {
        if (kDebugMode) {
          print('Selected conversation: $value');
        }
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem(
            value: 1,
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: fetchConversations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                } else if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No conversations found');
                } else {
                  final conversations = snapshot.data!;
                  return SingleChildScrollView(
                    child: Column(
                      children: conversations.map((conversation) {
                        final lastMessage = conversation['lastMessage'];
                        final timestamp = lastMessage != null
                            ? lastMessage['timestamp']
                            : null;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: conversation['avatarUrl'] != null
                                ? NetworkImage(conversation['avatarUrl'])
                                : const AssetImage(
                                        'assets/images/default_avatar.png')
                                    as ImageProvider,
                            child: conversation['avatarUrl'] == null
                                ? Text(
                                    conversation['name'][0],
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  )
                                : null,
                          ),
                          title: Text(conversation['name'] ?? 'Unknown'),
                          subtitle: SizedBox(
                            width: 300,
                            child: Text(
                              lastMessage != null
                                  ? '${lastMessage['sender']}: ${lastMessage['content']}'
                                  : 'No messages yet',
                              maxLines: 2,
                              overflow: TextOverflow.visible,
                              style: const TextStyle(
                                  color: Colors.black87, fontSize: 12),
                            ),
                          ),
                          trailing: Text(
                            timestamp != null ? formatTimestamp(timestamp) : '',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                          onTap: () {
                            if (conversation['_id'] == null ||
                                conversation['name'] == null) {
                              if (kDebugMode) {
                                print('Invalid conversation data');
                              }
                              return;
                            }

                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }

                            Future.microtask(() {
                              if (context.mounted) {
                                onDataReceived(conversation['_id']!,
                                    conversation['name']!);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  );
                }
              },
            ),
          ),
        ];
      },
    );
  }
}