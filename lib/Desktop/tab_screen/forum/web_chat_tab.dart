import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/forum/forum.dart'; // Import widget diễn đàn

class WebChatTab extends StatelessWidget {
  const WebChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Republic(),
          ),
        ],
      ),
    );
  }
}