import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:intl/intl.dart';
import 'package:zap/pages/Forum/ChatScreenMobile.dart';

class ForumAppbarMobile extends StatefulWidget implements PreferredSizeWidget {
  final Map<String, dynamic>? userData;
  final Function(String groupId, String groupName) onDataReceived;

  const ForumAppbarMobile({
    super.key,
    required this.userData,
    required this.onDataReceived,
  });

  @override
  State<ForumAppbarMobile> createState() => _ForumAppbarMobileState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _ForumAppbarMobileState extends State<ForumAppbarMobile> {
  final ChatService chatService = ChatService();
  List<Map<String, dynamic>> conversations = [];
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

  String formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    
    DateTime dateTime;
    try {
      if (timestamp is String) {
        dateTime = DateTime.parse(timestamp);
      } else if (timestamp is int) {
        dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      } else {
        return '';
      }

      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return DateFormat('HH:mm').format(dateTime);
      } else if (difference.inDays < 7) {
        return DateFormat('E').format(dateTime);
      } else {
        return DateFormat('dd/MM').format(dateTime);
      }
    } catch (e) {
      return '';
    }
  }

  Future<void> fetchConversations() async {
    try {
      final response = await chatService.getUserGroups(widget.userData!['uid']);
      final conversationList = await Future.wait(response.map((group) async {
        final unreadCount =
            await chatService.getUnreadMessageCount(group['_id'], widget.userData!['uid']);
        return {
          '_id': group['_id'] ?? 'Unknown ID',
          'name': group['name'] ?? 'Unknown',
          'avatarUrl': group['avatarUrl'],
          'lastMessage': group['lastMessage'] ?? {
            'content': 'No message',
            'sender': 'Unknown',
            'timestamp': null,
          },
          'unreadCount': unreadCount,
        };
      }).toList());

      setState(() {
        conversations = conversationList;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching conversations: $e');
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showConversations() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const Text(
                      'Conversations',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder(
                  future: fetchConversations(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (conversations.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(EvaIcons.messageCircleOutline, 
                              size: 48, 
                              color: Colors.grey[400]
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No conversations yet',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: conversations.length,
                      itemBuilder: (context, index) {
                        final conversation = conversations[index];
                        final hasUnreadMessages = conversation['unreadCount'] > 0;

                        return InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            Future.microtask(() {
                              widget.onDataReceived(
                                conversation['_id'],
                                conversation['name']
                              );
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => ChatScreenMobile(
                                      groupId: conversation['_id'],
                                      groupName: conversation['name'],
                                      userData: widget.userData,
                                    ),
                                  ),
                                );
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: hasUnreadMessages 
                                ? Color.fromRGBO(0, 0, 255, 0.05)
                                : Colors.transparent,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.blue.shade100,
                                  backgroundImage: conversation['avatarUrl'] != null
                                      ? NetworkImage(conversation['avatarUrl'])
                                      : null,
                                  child: conversation['avatarUrl'] == null
                                      ? Text(
                                          conversation['name'][0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              conversation['name'] ?? 'Unknown',
                                              style: TextStyle(
                                                fontWeight: hasUnreadMessages
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            formatTimestamp(
                                              conversation['lastMessage']['timestamp']
                                            ),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: hasUnreadMessages
                                                  ? Colors.blue
                                                  : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${conversation['lastMessage']['sender']}: ${conversation['lastMessage']['content']}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: hasUnreadMessages
                                                    ? Colors.black87
                                                    : Colors.grey[600],
                                              ),
                                            ),
                                          ),
                                          if (hasUnreadMessages)
                                            Container(
                                              margin: const EdgeInsets.only(left: 8),
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.blue,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                conversation['unreadCount'].toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      elevation: 0,
      shape: const Border(
        bottom: BorderSide(
          color: Color(0xFFEEEEEE),
          width: 1,
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isSearchVisible)
            Expanded(
              child: TextField(
                controller: _searchController,
                cursorColor: Colors.blue,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  hintText: "Tìm kiếm...",
                  hintStyle: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  prefixIcon: const Icon(
                    EvaIcons.searchOutline,
                    size: 20,
                    color: Colors.grey,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      setState(() {
                        _isSearchVisible = false;
                        _searchController.clear();
                      });
                    },
                    color: Colors.grey,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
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
                color: Colors.grey,
                size: 24,
              ),
            ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              EvaIcons.messageCircleOutline,
              color: Colors.grey,
              size: 24,
            ),
            onPressed: _showConversations,
          ),
        ],
      ),
    );
  }
}