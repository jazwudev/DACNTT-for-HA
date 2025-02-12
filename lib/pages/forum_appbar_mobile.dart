import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Api/ChatService.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ForumAppbarMobile extends StatefulWidget implements PreferredSizeWidget {
  final Future<Map<String, dynamic>> userInfo;
  final Function(String groupId, String groupName) onDataReceived;

  const ForumAppbarMobile({
    super.key,
    required this.userInfo,
    required this.onDataReceived,
  });

  @override
  State<ForumAppbarMobile> createState() => _ForumAppbarMobileState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ForumAppbarMobileState extends State<ForumAppbarMobile> {
  final ChatService chatService = ChatService();

  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

  String formatTimestamp(dynamic timestamp) {
    DateTime dateTime;

    if (timestamp is String) {
      dateTime = DateTime.parse(timestamp);
    } else if (timestamp is int) {
      dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else {
      return '';
    }

    final format = DateFormat('HH:mm');
    return format.format(dateTime);
  }

  Future<List<Map<String, dynamic>>> _fetchConversations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('userId');
    if (userId == null) {
      throw Exception('User ID not found');
    }

    try {
      final response = await chatService.getUserGroups(userId);
      return response.map((group) {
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
        };
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching conversations: $e');
      }
      throw Exception('Failed to load conversations');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      elevation: 0,
      shape: const Border(
        bottom: BorderSide(
          color: Color(0xeff4e4e3),
          width: 1,
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isSearchVisible)
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  autofillHints: null,
                  controller: _searchController,
                  cursorColor: Color(0xFF1c49ff),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    hintText: "Search...",
                    hintStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xff8492a3),
                    ),
                    prefixIcon: const Icon(
                      EvaIcons.searchOutline,
                      size: 20,
                      color: Color(0xff8492a3),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Color(0xfff2f4fa),
                  ),
                  onChanged: (value) {
                    if (kDebugMode) {
                      print("Search query: $value");
                    }
                  },
                ),
              ),
            ),
          if (!_isSearchVisible)
            IconButton(
              onPressed: () {
                setState(() {
                  _isSearchVisible = true;
                });
              },
              icon: const Icon(
                EvaIcons.search,
                color: Color(0xff8492a3),
                size: 24,
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              EvaIcons.messageCircleOutline,
              color: Color(0xff8492a3),
              size: 24,
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) {
                  return FutureBuilder<List<dynamic>>(
                    future: _fetchConversations(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                            child: Text('No conversations found'));
                      } else {
                        final conversations = snapshot.data!;
                        return ListView(
                          children: conversations.map((conversation) {
                            return ListView(children: [
                              ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: conversation['avatarUrl'] !=
                                          null
                                      ? NetworkImage(conversation['avatarUrl'])
                                      : const AssetImage(
                                              'assets/images/default_avatar.png')
                                          as ImageProvider,
                                  child: conversation['avatarUrl'] == null
                                      ? Text(
                                          conversation['name'][0],
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18),
                                        )
                                      : null,
                                ),
                                title: Text(conversation['name'] ?? 'Unknown'),
                                subtitle: SizedBox(
                                  width: 300,
                                  child: Text(
                                    conversation['lastMessage'] != null
                                        ? '${conversation['lastMessage']['sender']}: ${conversation['lastMessage']['content']}'
                                        : 'No messages yet',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                trailing: Text(
                                  conversation['lastMessage'] != null
                                      ? formatTimestamp(
                                          conversation['lastMessage']
                                              ['timestamp'])
                                      : '',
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

                                  Navigator.of(context).pop();

                                  Future.microtask(() {
                                    widget.onDataReceived(conversation['_id']!,
                                        conversation['name']!);
                                  });
                                },
                              ),
                            ]);
                          }).toList(),
                        );
                      }
                    },
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(
              EvaIcons.bellOutline,
              color: Color(0xff8492a3),
              size: 24,
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ListTile(
                        title: const Text('New Notification 1'),
                        onTap: () {},
                      ),
                      ListTile(
                        title: const Text('New Notification 2'),
                        onTap: () {},
                      ),
                      ListTile(
                        title: const Text('New Notification 3'),
                        onTap: () {},
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
