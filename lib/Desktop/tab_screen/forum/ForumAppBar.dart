import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Desktop/tab_screen/Profile/web_profile_tab.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;
import 'package:zap/Desktop/tab_screen/forum/CreateGroupModal.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  String? userId;

  @override
  void initState() {
    super.initState();
    _initializeData();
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
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          const Expanded(child: _SearchBar()),
          const Spacer(),
          const SizedBox(height: 12),
          _CreateGroupButton(userId: userId),
          const SizedBox(height: 12),
          _ConversationPopupMenu(
            fetchConversations: _fetchConversations,
            formatTimestamp: formatTimestamp,
            onDataReceived: widget.onDataReceived,
          ),
          _ProfileButton(userInfo: widget.userInfo),
        ],
      ),
    );
  }
}

// Widget con: Thanh tìm kiếm
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        autofillHints: null,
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
      ),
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
                    if (context.mounted) {
                      final response = await ChatService().createGroup(
                        name: name,
                        createdBy: userId!,
                        members: members,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Group created successfully: ${response['message']}')),
                        );
                      }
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
      icon: const Icon(Icons.add),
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
                              timestamp != null
                                  ? formatTimestamp(timestamp)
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

                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }

                              Future.microtask(() {
                                if (context.mounted) {
                                  onDataReceived(conversation['_id']!,
                                      conversation['name']!);
                                }
                              });
                            });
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

class _ProfileButton extends StatelessWidget {
  final Future<Map<String, dynamic>> userInfo;

  const _ProfileButton({required this.userInfo});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: userInfo,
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
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const WebProfileTab()),
                );
              }
            },
            icon: CircleAvatar(
              backgroundColor: Colors.blue.withAlpha((0.1 * 255).toInt()),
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
    );
  }
}
