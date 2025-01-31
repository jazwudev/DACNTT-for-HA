import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_project/Api/ChatbotService.dart';

class ChatDialog extends StatefulWidget {
  const ChatDialog({super.key});

  @override
  State<ChatDialog> createState() => _ChatDialogState();
}

class _ChatDialogState extends State<ChatDialog> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String _currentBotMessage = '';
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _addInitialMessage();
  }

  void _addInitialMessage() {
    setState(() {
      _messages.add(ChatMessage(
        text: 'Hello! How can I assist you today?',
        isUser: false,
        type: MessageType.text,
      ));
    });
  }

  void _sendMessage() {
    final message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isUser: true,
        type: MessageType.text,
      ));
      _controller.clear();
      _isLoading = true;
      _scrollToBottom();
    });

    _currentBotMessage = '';

    ChatbotService.streamMessage(
      message,
      null,
      null,
      (response) {
        setState(() {
          _currentBotMessage += response;
          if (_messages.isNotEmpty && _messages.last.isUser == false) {
            _messages.last.text = _currentBotMessage;
          } else {
            _messages.add(ChatMessage(
              text: _currentBotMessage,
              isUser: false,
              type: MessageType.text,
            ));
          }
          _scrollToBottom();
        });
      },
      (error) {
        setState(() {
          _messages.add(ChatMessage(
            text: 'Error: $error',
            isUser: false,
            type: MessageType.error,
          ));
          _isLoading = false;
          _scrollToBottom();
        });
      },
      onComplete: () {
        setState(() {
          _isLoading = false;
        });
      },
    );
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _buildMessageList(),
          ),
          if (_isLoading) _buildLoadingIndicator(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blueAccent.withOpacity(0.1),
            child: const Icon(Icons.android, color: Colors.blueAccent),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Assistant',
                style: GoogleFonts.roboto(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
              Text(
                'Online',
                style: GoogleFonts.roboto(
                  color: Colors.green,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
            onPressed: () {
              // Navigator.pop(context);
            },
            icon: const Icon(
              FontAwesomeIcons.close,
              size: 20,
              color: Colors.black54,
            )),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      itemCount: _messages.length,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemBuilder: (context, index) {
        return ChatBubble(message: _messages[index]);
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(8.0),
      child: LinearProgressIndicator(
        backgroundColor: Colors.transparent,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      height: 60,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // IconButton(
            //   icon: const Icon(
            //     FontAwesomeIcons.paperclip,
            //     color: Colors.black54,
            //     size: 20,
            //   ),
            //   onPressed: () {
            //     // Implement file attachment
            //   },
            // ),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle:
                      GoogleFonts.roboto(color: Colors.grey, fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(
                  FontAwesomeIcons.solidPaperPlane,
                  color: Colors.black54,
                  size: 20,
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum MessageType { text, image, error }

class ChatMessage {
  String text;
  bool isUser;
  MessageType type;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.type = MessageType.text,
  });
}

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _getBubbleColor(),
          borderRadius: _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 3,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Text(
          message.text,
          style: GoogleFonts.roboto(
            color: _getTextColor(),
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Color _getBubbleColor() {
    switch (message.type) {
      case MessageType.error:
        return Colors.red[100]!;
      case MessageType.text:
        return message.isUser ? Colors.blueAccent : Colors.white;
      default:
        return Colors.white;
    }
  }

  Color _getTextColor() {
    switch (message.type) {
      case MessageType.error:
        return Colors.red[900]!;
      case MessageType.text:
        return message.isUser ? Colors.white : Colors.black87;
      default:
        return Colors.black87;
    }
  }

  BorderRadius _getBorderRadius() {
    return BorderRadius.only(
      topLeft: const Radius.circular(15),
      topRight: const Radius.circular(15),
      bottomLeft: message.isUser ? const Radius.circular(15) : Radius.zero,
      bottomRight: message.isUser ? Radius.zero : const Radius.circular(15),
    );
  }
}
