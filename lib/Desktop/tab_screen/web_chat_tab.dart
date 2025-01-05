import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/republic.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';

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
        );}, child: Text('Chuyển tới Diễn đàn'))
          ],
        ),
      ),
    );
  }
}