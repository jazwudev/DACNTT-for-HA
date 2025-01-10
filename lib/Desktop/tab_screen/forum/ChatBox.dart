// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/ChatService.dart';
import 'package:my_project/Desktop/tab_screen/forum/AddUserDialog.dart';
import 'package:my_project/Desktop/widgets/custom_text_field.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatBox extends StatefulWidget {
  final String groupId;
  final String groupName;
  final VoidCallback onClose;

  const ChatBox({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.onClose,
  });

  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final ChatService _chatService = ChatService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    _loadMessages();
    _initSocket();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUserId() async {
    _currentUserId = await _storage.read(key: 'userId');
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await _chatService.getGroupMessages(widget.groupId);
      if (!mounted) return;

      setState(() {
        _messages = messages.map((message) {
          return {
            'sender': {
              'id': message['sender']['id'],
              'displayName': message['sender']['displayName'] ?? 'Unknown',
              'photoUrl': message['sender']['photoUrl'],
            },
            'content': message['content'] ?? 'No content',
            'timestamp': _formatTimestamp(message['timestamp']),
          };
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load messages: $e')),
        );
      }
    }
  }

  void _initSocket() {
    ChatService.initSocket(
      onNewMessage: (data) {
        if (!mounted) return;

        setState(() {
          _messages.add({
            'sender': {
              'id': data['sender']['id'],
              'displayName': data['sender']['displayName'] ?? 'Unknown',
              'photoUrl': data['sender']['photoUrl'],
            },
            'content': data['content'],
            'timestamp': _formatTimestamp(data['timestamp']),
          });
        });
      },
    );

    ChatService.joinGroup(widget.groupId);
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    try {
      final senderId = await _storage.read(key: 'userId');
      if (senderId == null) {
        throw Exception('User ID not found');
      }

      await _chatService.sendMessage(
        groupId: widget.groupId,
        senderId: senderId,
        content: content,
      );

      _messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is String) {
      final dateTime = DateTime.parse(timestamp);
      return '${dateTime.hour}:${dateTime.minute}';
    } else if (timestamp is int) {
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return '${dateTime.hour}:${dateTime.minute}';
    }
    return 'Unknown time';
  }

  Future<void> _addUserToGroup() async {
    final selectedUser = await showDialog(
      context: context,
      builder: (context) {
        return AddUserDialog(
          onUserSelected: (userId) {
            Navigator.pop(context, userId);
          },
        );
      },
    );

    if (selectedUser != null) {
      try {
        await _chatService.addUserToGroup(
          groupId: widget.groupId,
          userId: selectedUser,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User added to the group')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add user: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.black12,
                  width: 1.0,
                ),
              ),
            ),
            child: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text(
                widget.groupName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.userPlus,
                    size: 15,
                  ),
                  onPressed: _addUserToGroup,
                ),
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.solidCircleXmark,
                    size: 15,
                  ),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final sender = message['sender'];
                final senderId = sender['id'];
                final displayName = sender['displayName'];
                final photoUrl = sender['photoUrl'];
                final content = message['content'];
                final timestamp = message['timestamp'];

                final isCurrentUser = senderId == _currentUserId;

                return Align(
                  alignment: isCurrentUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        vertical: 4.0, horizontal: 8.0),
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isCurrentUser)
                          CircleAvatar(
                            backgroundColor: Colors.blue.withOpacity(0.1),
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
                            color: isCurrentUser
                                ? Colors.blue[100]
                                : Colors.grey[200],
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
                              Text(
                                timestamp,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isCurrentUser) const SizedBox(width: 8),
                        if (isCurrentUser)
                          CircleAvatar(
                            backgroundColor: Colors.blue.withOpacity(0.1),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _messageController,
                    label: 'Email',
                    width: double.infinity,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.solidPaperPlane,
                    size: 20,
                    color: Color(0xFF1c49ff),
                  ),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
