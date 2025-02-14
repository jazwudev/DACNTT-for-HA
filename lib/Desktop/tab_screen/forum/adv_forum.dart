import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Api/ForumService.dart';

class AdvForum extends StatefulWidget {
  final Function(Map<String, dynamic> conversation) onConversationSelected;
  
  const AdvForum({super.key, required this.onConversationSelected});

  @override
  State<AdvForum> createState() => _AdvForumState();
}

class _AdvForumState extends State<AdvForum> {
  List<String> hotHashtags = [];
  List<Map<String, dynamic>> conversations = [];
  final ChatService chatService = ChatService();
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  
  @override
  void initState() {
    super.initState();
    fetchAndProcessHashtags();
    fetchConversations();
  }

  Future<void> fetchConversations() async {
    String? userId = await storage.read(key: 'userId');
    if (userId == null) {
      return;
    }

    try {
      final response = await chatService.getUserGroups(userId);
      final conversationList = await Future.wait(response.map((group) async {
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

      setState(() {
        conversations = conversationList;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching conversations: $e');
      }
    }
  }

  Future<void> fetchAndProcessHashtags() async {
    try {
      final posts = await ForumService.getPosts();
      final hashtagCountMap = <String, int>{};

      for (final post in posts) {
        if (post['hashtags'] != null && post['hashtags'] is List) {
          final hashtags = post['hashtags'] as List<dynamic>;
          for (final hashtag in hashtags) {
            final hashtagString = hashtag.toString().toLowerCase();
            hashtagCountMap[hashtagString] =
                (hashtagCountMap[hashtagString] ?? 0) + 1;
          }
        }
      }

      final sortedHashtags = hashtagCountMap.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final top10Hashtags =
          sortedHashtags.take(10).map((entry) => '#${entry.key}').toList();

      setState(() {
        hotHashtags = top10Hashtags;
      });
    } catch (error) {
      if (kDebugMode) {
        print('Error fetching or processing hashtags: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Hot Hashtags",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: hotHashtags
                      .map((hashtag) => Chip(
                            label: Text(
                              hashtag,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                            backgroundColor: Colors.blue,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Conversations List Section
          Container(
            height: 400,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListView.builder(
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final convo = conversations[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: convo['avatarUrl'] != null
                        ? NetworkImage(convo['avatarUrl'])
                        : null,
                    child: convo['avatarUrl'] == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(convo['name']),
                  subtitle: Text(convo['lastMessage']['content'] ?? ''),
                  trailing: convo['unreadCount'] > 0
                      ? CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.red,
                          child: Text(
                            convo['unreadCount'].toString(),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white),
                          ),
                        )
                      : null,
                  onTap: () {
                    widget.onConversationSelected(convo);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
