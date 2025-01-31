import 'package:flutter/material.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'ChatDialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isChatExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Padding(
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

          // Positioned(
          //   bottom: 20,
          //   right: 20,
          //   child: _buildChatBox(),
          // ),
        ],
      ),
    );
  }

  Widget _buildChatBox() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isChatExpanded = !_isChatExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: _isChatExpanded ? 400 : 80,
        height: _isChatExpanded ? 600 : 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 10,
            ),
          ],
        ),
        child: _isChatExpanded
            ? const ChatDialog()
            : _buildMinimizedChatHeader(),
      ),
    );
  }

  Widget _buildMinimizedChatHeader() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(50),
      ),
      child: const Center(
        child: Icon(
          Icons.chat_bubble_outline,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}