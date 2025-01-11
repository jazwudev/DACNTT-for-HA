// ignore_for_file: deprecated_member_use

import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/Api/ChatService.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;
import 'package:my_project/Desktop/tab_screen/forum/UserPostsScreen.dart';

class RepublicAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Future<Map<String, dynamic>> userInfo;
  final Function(String groupId, String groupName) onDataReceived;

  const RepublicAppBar({
    super.key,
    required this.userInfo,
    required this.onDataReceived,
  });

  @override
  State<RepublicAppBar> createState() => _RepublicAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _RepublicAppBarState extends State<RepublicAppBar> {
  final ChatService chatService = ChatService();
  final FlutterSecureStorage storage = const FlutterSecureStorage();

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
    String? userId = await storage.read(key: 'userId');
    if (userId == null) {
      throw Exception('User ID not found');
    }

    try {
      final response = await chatService.getUserGroups(userId);
      final conversations = await Future.wait(response.map((group) async {
        final unreadCount = await chatService.getUnreadMessageCount(group['_id'], userId);
        return {
          '_id': group['_id'] ?? 'Unknown ID',
          'name': group['name'] ?? 'Unknown',
          'avatarUrl': group['avatarUrl'],
          'lastMessage': group['lastMessage'] ?? {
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
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                cursorColor: const Color(0xFF1c49ff),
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
                  fillColor: const Color(0xfff2f4fa),
                ),
              ),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const UserPostsScreen())
              );
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(EvaIcons.eyeOutline),
                SizedBox(width: 8),
                Text('View Your Post'),
              ],
            ),
          ),
          const SizedBox(height: 12,),
          PopupMenuButton<int>(
            icon: FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchConversations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const badges.Badge();
                } else if (snapshot.hasError) {
                  return const badges.Badge();
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const badges.Badge();
                } else {
                  final conversations = snapshot.data!;
                  final totalUnreadCount = conversations.fold<int>(0, (sum, conversation) {
                    return sum + ((conversation['unreadCount'] as num?)?.toInt() ?? 0);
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
                    future: _fetchConversations(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      } else if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Text('No conversations found');
                      } else {
                        final conversations = snapshot.data!;
                        return Column(
                          children: conversations.map((conversation) {
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: conversation['avatarUrl'] != null
                                    ? NetworkImage(conversation['avatarUrl'])
                                    : const AssetImage('assets/images/default_avatar.png')
                                        as ImageProvider,
                                child: conversation['avatarUrl'] == null
                                    ? Text(
                                        conversation['name'][0],
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 18),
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
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                              trailing: Text(
                                conversation['lastMessage'] != null
                                    ? formatTimestamp(
                                        conversation['lastMessage']['timestamp'])
                                    : '',
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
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
                                  widget.onDataReceived(
                                      conversation['_id']!, conversation['name']!);
                                });
                              },
                            );
                          }).toList(),
                        );
                      }
                    },
                  ),
                ),
              ];
            },
          ),
          FutureBuilder<Map<String, dynamic>>(
            future: widget.userInfo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return const Icon(Icons.error);
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Icon(Icons.person);
              } else {
                final userData = snapshot.data!;
                return IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const WebProfileTab()),
                    );
                  },
                  icon: CircleAvatar(
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    radius: 15,
                    backgroundImage: userData["photoUrl"] != null
                        ? NetworkImage(userData["photoUrl"])
                        : const AssetImage('assets/images/profile.png')
                            as ImageProvider,
                    child: userData["photoUrl"] == null
                        ? Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}