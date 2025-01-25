import 'package:flutter/material.dart';
import 'package:my_project/Api/ChatbotService.dart';

class ChatDialog extends StatefulWidget {
  const ChatDialog({super.key});

  @override
  State<ChatDialog> createState() => _ChatDialogState();
}

class _ChatDialogState extends State<ChatDialog> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];
  bool _isLoading = false;
  String _currentBotMessage = ''; // Lưu trữ tin nhắn đang được xử lý từ bot

  @override
  void initState() {
    super.initState();
  }

void _sendMessage() {
  final message = _controller.text;
  if (message.trim().isEmpty) return;

  setState(() {
    _messages.add('You: $message');
    _controller.clear();
    _isLoading = true;
    _currentBotMessage = 'Bot: ';
  });

  // Gọi API từ ChatbotService
  ChatbotService.streamMessage(
    message,
    null, // sessionId
    null, // contextHistory
    (response) {
      setState(() {
        _currentBotMessage += response;
        if (_messages.isNotEmpty && _messages.last.startsWith('Bot:')) {
          _messages[_messages.length - 1] = _currentBotMessage;
        } else {
          _messages.add(_currentBotMessage);
        }
        _isLoading = false;
      });
    },
    (error) {
      setState(() {
        _messages.add('Error: $error');
        _isLoading = false;
      });
    },
  );
}

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Chatbot'),
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(_messages[index]),
              );
            },
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Enter your message...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _isLoading ? null : _sendMessage,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
}