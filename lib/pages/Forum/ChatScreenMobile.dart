import 'package:flutter/material.dart';
import 'package:zap/Api/ChatService.dart';

class ChatScreenMobile extends StatefulWidget {
  final String groupId;
  final String groupName;
  final Map<String, dynamic>? userData;

  const ChatScreenMobile({
    super.key,
    required this.groupId,
    required this.groupName, required this.userData,
  });

  @override
  State<ChatScreenMobile> createState() => _ChatScreenMobileState();
}

class _ChatScreenMobileState extends State<ChatScreenMobile> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadMessages();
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

Future<void> _loadMessages() async {
  try {
    final messages = await _chatService.getGroupMessages(widget.groupId);
    if (!mounted) return;

    final List<Map<String, dynamic>> messageList = messages.map<Map<String, dynamic>>((message) {
      return {
        'messageId': message['messageId'] as String? ?? 'unknown',
        'sender': {
          'id': message['sender']['id'] as String? ?? 'unknown',
          'displayName': message['sender']['displayName'] as String? ?? 'Unknown',
          'photoUrl': message['sender']['photoUrl'] as String? ?? '',
        },
        'content': message['content'] as String? ?? 'No content',
        'timestamp': _formatTimestamp(message['timestamp']),
        'isRead': message['isRead'] as bool? ?? false,
      };
    }).toList();

    setState(() {
      _messages = messageList;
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

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    try {
      final senderId = widget.userData!['uid'];
      if (senderId == null) {
        throw Exception('User ID not found');
      }

      setState(() {
        _messages.add({
          'messageId': 'temp_${DateTime.now().millisecondsSinceEpoch}',
          'sender': {
            'id': senderId,
            'displayName': widget.userData!['displayName'],
            'photoUrl': widget.userData!['photoUrl'],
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
      await _chatService.markMessagesAsRead(
        groupId: widget.groupId,
        userId: widget.userData!['uid'],
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to mark messages as read: $e')),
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

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groupName),
        elevation: 1,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.grey[100],
          child: Column(
            children: [
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isSentByMe = msg['sender']['id'] == widget.userData!['uid'];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: isSentByMe
                                  ? MainAxisAlignment.end
                                  : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isSentByMe) ...[
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundImage: NetworkImage(msg['sender']['photoUrl'] ?? ''),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSentByMe ? Colors.blue[100] : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color.fromRGBO(0, 0, 0, 0.05),
                                          blurRadius: 2,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: isSentByMe
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start,
                                      children: [
                                        if (!isSentByMe)
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 4),
                                            child: Text(
                                              msg['sender']['displayName'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        Text(msg['content']),
                                        const SizedBox(height: 2),
                                        Text(
                                          msg['timestamp'],
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (isSentByMe) const SizedBox(width: 4),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _messageController,
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            hintText: 'Nhập tin nhắn...',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue,
                      ),
                      child: IconButton(
                        icon: _isSending
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(
                                Icons.send,
                                color: Colors.white,
                              ),
                        onPressed: _isSending ? null : _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
