import 'package:flutter/material.dart';

class ChatBoxMessages extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  final String? currentUserId;
  final ScrollController scrollController;

  const ChatBoxMessages({super.key, 
    required this.messages,
    required this.currentUserId,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final sender = message['sender'];
        final senderId = sender['id'];
        final displayName = sender['displayName'];
        final photoUrl = sender['photoUrl'];
        final content = message['content'];
        final timestamp = message['timestamp'];
        final isRead = message['isRead'] ?? false;

        final isCurrentUser = senderId == currentUserId;
        print("PHOTOURL: $photoUrl");
        return Align(
          alignment:
              isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isCurrentUser)
                  CircleAvatar(
                    backgroundColor: Colors.blue.withAlpha((0.1 * 255).toInt()),
                    radius: 15,
                    backgroundImage: photoUrl != null
                        ? NetworkImage(photoUrl)
                        : const AssetImage('assets/images/profile.png')
                            as ImageProvider,
                    child: photoUrl == null
                        ? Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                if (!isCurrentUser) const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: isCurrentUser ? Colors.blue[100] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Column(
                    crossAxisAlignment: isCurrentUser
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      if (!isCurrentUser)
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text(content),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timestamp,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                          if (isCurrentUser && isRead)
                            const Icon(
                              Icons.done_all,
                              size: 12,
                              color: Colors.blue,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isCurrentUser) const SizedBox(width: 8),
                if (isCurrentUser)
                  CircleAvatar(
                    backgroundColor: Colors.blue.withAlpha((0.1 * 255).toInt()),
                    radius: 15,
                    backgroundImage: photoUrl != null
                        ? NetworkImage(photoUrl)
                        : const AssetImage('assets/images/profile.png')
                            as ImageProvider,
                    child: photoUrl == null
                        ? Image.asset(
                            'assets/images/profile.png',
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}