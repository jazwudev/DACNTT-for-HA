import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/republic.dart';

class WebChatTab extends StatelessWidget {
  const WebChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            ElevatedButton(onPressed: (){Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const Republic()),
        );}, child: const Text('Chuyển tới Diễn đàn'))
          ],
        ),
      ),
    );
  }
}