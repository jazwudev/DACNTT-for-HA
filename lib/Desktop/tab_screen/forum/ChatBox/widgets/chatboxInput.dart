import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Desktop/widgets/custom_text_field.dart';

class ChatBoxInput extends StatelessWidget {
  final TextEditingController messageController;
  final bool isSending;
  final VoidCallback onSendMessage;

  const ChatBoxInput({super.key, 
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