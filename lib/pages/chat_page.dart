import 'package:flutter/material.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExercisesPage.dart';
import 'package:my_project/pages/topics_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CongDongChuDePageState createState() => _CongDongChuDePageState();
}

class _CongDongChuDePageState extends State<ChatPage> {
  int _selectedIndex = 0; // Theo dõi tab hiện tại

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3), // Đổi màu nền của Scaffold
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.13,
            decoration: const BoxDecoration(
              color: Color(0xfff3f3f3), // Đổi màu nền của container
              border: Border(
                bottom: BorderSide(
                  color: Color(0xffe0e0e0),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _onTabTapped(0),
                  style: TextButton.styleFrom(
                    foregroundColor: _selectedIndex == 0
                        ? const Color(0XFF070707)
                        : Colors.grey,
                  ),
                  child: const Text(
                    'Cộng đồng',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () => _onTabTapped(1),
                  style: TextButton.styleFrom(
                    foregroundColor: _selectedIndex == 1
                        ? const Color(0XFF070707)
                        : Colors.grey,
                  ),
                  child: const Text(
                    'Chủ đề',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                const SpeakingExercisesPage(),
                const TopicsPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
