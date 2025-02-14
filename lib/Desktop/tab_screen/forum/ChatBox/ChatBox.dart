import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zap/Api/ChatService.dart';
import 'package:zap/Api/UserService.dart';
import 'package:zap/Desktop/tab_screen/forum/AddUserDialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zap/Desktop/tab_screen/forum/ChatBox/widgets/chatboxInput.dart';
import 'package:zap/Desktop/tab_screen/forum/ChatBox/widgets/chatboxMessages.dart';
import 'package:zap/Desktop/tab_screen/forum/ChatBox/widgets/chatboxHeader.dart';

class ChatBox extends StatefulWidget {
  final String groupId;
  final String groupName;
  final bool isMinimized;
  final VoidCallback onClose;
  final VoidCallback onMinimize;
  final VoidCallback onMaximize;

  const ChatBox({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.isMinimized,
    required this.onClose,
    required this.onMinimize,
    required this.onMaximize,
  });

  @override
  State<ChatBox> createState() => ChatBoxState();
}

class ChatBoxState extends State<ChatBox> {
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
    // Khởi tạo socket với callback nhận tin nhắn mới
    ChatService.initSocket(onNewMessage: (data) {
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
    });
    ChatService.joinGroup(widget.groupId);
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
        _messages = messages.map<Map<String, dynamic>>((message) {
          return {
            'messageId': message['messageId'],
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
    try {
      if (timestamp is String) {
        final dateTime = DateTime.parse(timestamp);
        return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (timestamp is int) {
        final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return 'Unknown time';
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

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: widget.isMinimized ? 100 : 300,
      height: widget.isMinimized ? 50 : 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(widget.isMinimized ? 25 : 12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.5 * 255).toInt()),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: widget.isMinimized
          ? _buildMinimizedView()
          : _buildExpandedView(),
    );
  }

  Widget _buildMinimizedView() {
    return InkWell(
      onTap: widget.onMaximize,
      child: Center(
        child: Text(
          widget.groupName,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedView() {
    return Column(
      children: [
        ChatBoxHeader(
          groupName: widget.groupName,
          onAddUser: _addUserToGroup,
          onClose: widget.onClose,
          onMinimize: widget.onMinimize,
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ChatBoxMessages(
                  messages: _messages,
                  currentUserId: _currentUserId,
                  scrollController: _scrollController,
                ),
        ),
        ChatBoxInput(
          messageController: _messageController,
          isSending: _isSending,
          onSendMessage: _sendMessage,
        ),
      ],
    );
  }
}
