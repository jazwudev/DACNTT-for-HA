import 'package:flutter/material.dart';
import 'package:my_project/Api/ChatbotService.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'ChatDialog.dart'; // Import ChatDialog

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _showChatbot() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const ChatDialog();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showChatbot,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.chat, size: 30),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                    onButtonPressed: () {},
                  ),
                  const SizedBox(height: 20),
                  InforContainer(
                    title: 'Title',
                    buttonText: 'Xem thêm',
                    imagePath: 'assets/images/cardcourseimage/CC001.png',
                    description:
                        'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này.',
                    onButtonPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}