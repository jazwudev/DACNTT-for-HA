import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/tab_screen/forum/AddUserDialog.dart';
import 'package:zap/Desktop/widgets/custom_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  String? _currentUserId;
  bool _isLoading = true;
  bool _isSending = false;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCurrentUserId();
    await _loadUserInfo();
    await _loadMessages();
    _initSocket();
    _markMessagesAsRead();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUserId() async {
    if (kIsWeb) {
      _currentUserId = await _storage.read(key: 'userId');
    } else {
      SharedPreferences pref = await SharedPreferences.getInstance();
      _currentUserId = pref.getString('userId');
    }
  }

  Future<void> _loadUserInfo() async {
    try {
      if (_currentUserId == null) {
        throw 'User not found';
      }
      _userData = await UserService().getUserProfile(_currentUserId!);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user info: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load user info: $e')),
        );
      }
    }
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
            'isRead': message['isRead'] ?? false,
          };
        }).toList();
        _isLoading = false;
      });

      _scrollToBottom();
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

        final messageId = data['messageId'];
        final isMessageExists =
            _messages.any((message) => message['messageId'] == messageId);

        if (!isMessageExists) {
          setState(() {
            _messages.add({
              'messageId': messageId,
              'sender': {
                'id': data['sender']['id'],
                'displayName': data['sender']['displayName'] ?? 'Unknown',
                'photoUrl': data['sender']['photoUrl'],
              },
              'content': data['content'],
              'timestamp': _formatTimestamp(data['timestamp']),
              'isRead': data['isRead'] ?? false,
            });
          });

          _scrollToBottom();
        }
      },
    );

    ChatService.joinGroup(widget.groupId);
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    try {
      final senderId = _currentUserId;
      if (senderId == null) {
        throw Exception('User ID not found');
      }

      setState(() {
        _messages.add({
          'messageId': 'temp_${DateTime.now().millisecondsSinceEpoch}',
          'sender': {
            'id': senderId,
            'displayName': 'You',
            'photoUrl': _userData?['photoUrl'],
          },
          'content': content,
          'timestamp': _formatTimestamp(DateTime.now().toIso8601String()),
          'isRead': false,
        });
      });

      await _chatService.sendMessage(
        groupId: widget.groupId,
        senderId: senderId,
        content: content,
      );

      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Future<void> _markMessagesAsRead() async {
    try {
      final userId = _currentUserId;
      if (userId == null) {
        throw Exception('User ID not found');
      }

      await _chatService.markMessagesAsRead(
        groupId: widget.groupId,
        userId: userId,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark messages as read: $e')),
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
    if (context.mounted) {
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
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
            color: Colors.grey.withAlpha((0.5 * 255).toInt()),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _ChatBoxHeader(
            groupName: widget.groupName,
            onAddUser: _addUserToGroup,
            onClose: widget.onClose,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _ChatBoxMessages(
                    messages: _messages,
                    currentUserId: _currentUserId,
                    scrollController: _scrollController,
                  ),
          ),
          _ChatBoxInput(
            messageController: _messageController,
            isSending: _isSending,
            onSendMessage: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class _ChatBoxHeader extends StatelessWidget {
  final String groupName;
  final VoidCallback onAddUser;
  final VoidCallback onClose;

  const _ChatBoxHeader({
    required this.groupName,
    required this.onAddUser,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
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
          groupName,
          style: const TextStyle(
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
            onPressed: onAddUser,
          ),
          IconButton(
            icon: const Icon(
              FontAwesomeIcons.solidCircleXmark,
              size: 15,
            ),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _ChatBoxMessages extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  final String? currentUserId;
  final ScrollController scrollController;

  const _ChatBoxMessages({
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

class _ChatBoxInput extends StatelessWidget {
  final TextEditingController messageController;
  final bool isSending;
  final VoidCallback onSendMessage;

  const _ChatBoxInput({
    required this.messageController,
    required this.isSending,
    required this.onSendMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: messageController,
              label: 'Email',
              width: double.infinity,
            ),
          ),
          IconButton(
            icon: isSending
                ? const CircularProgressIndicator()
                : const Icon(
                    FontAwesomeIcons.solidPaperPlane,
                    size: 20,
                    color: Color(0xFF1c49ff),
                  ),
            onPressed: isSending ? null : onSendMessage,
          ),
        ],
      ),
    );
  }
}
