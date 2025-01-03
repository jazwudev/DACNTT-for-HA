import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/web_challenge_tab.dart';
import 'package:my_project/Desktop/tab_screen/web_chat_tab.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab.dart';
import 'package:my_project/Desktop/tab_screen/web_practice_tab.dart';
import 'package:my_project/Desktop/tab_screen/web_profile_tab.dart';

class HomePageDesktop extends StatefulWidget {
  const HomePageDesktop({super.key});

  @override
  State<HomePageDesktop> createState() => _HomePageDesktopState();
}

class _HomePageDesktopState extends State<HomePageDesktop> {
  int _selectedIndex = 0;

  final List<Widget> _tabContents = [
    const WebHomeTab(),
    const WebChatTab(),
    const WebPracticeTab(),
    const WebChallengeTab(),
    const WebProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    bool isSmallScreen = MediaQuery.of(context).size.width <= 1000;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Row(
          children: [
            isSmallScreen ? _buildSmallScreen() : _buildLargeScreen(),
            Expanded(
              child: _tabContents[_selectedIndex],
            ),
          ],
        ),
      ),
    );
  }

  // Sidebar cho màn hình nhỏ
  Widget _buildSmallScreen() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Color(0xFFe5e5e5),
            width: 1.0,
          ),
        ),
      ),
      width: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Image.asset(
            'assets/images/logo.png',
            width: 40,
            height: 40,
          ),
          const SizedBox(height: 10),
          _buildMenuItem(Iconsax.home_15, 'Trang chủ', 0, true),
          _buildMenuItem(Iconsax.people5, 'Trò chuyện', 1, true),
          _buildMenuItem(Iconsax.flash_15, 'Ôn tập', 2, true),
          _buildMenuItem(Iconsax.medal_star5, 'Thử thách', 3, true),
          _buildMenuItem(Iconsax.profile_circle5, 'Trang cá nhân', 4, true),
        ],
      ),
    );
  }

  // Sidebar cho màn hình lớn
  Widget _buildLargeScreen() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Color(0xFFe5e5e5),
            width: 1.0,
          ),
        ),
      ),
      width: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Image.asset(
            'assets/images/logo.png',
            width: 100,
            height: 100,
          ),
          const SizedBox(height: 10),
          _buildMenuItem(Iconsax.home_15, 'Trang chủ', 0, false),
          _buildMenuItem(Iconsax.people5, 'Trò chuyện', 1, false),
          _buildMenuItem(Iconsax.flash_15, 'Ôn tập', 2, false),
          _buildMenuItem(Iconsax.medal_star5, 'Thử thách', 3, false),
          _buildMenuItem(Iconsax.profile_circle5, 'Trang cá nhân', 4, false),
        ],
      ),
    );
  }

  // Widget menu item
  Widget _buildMenuItem(
      IconData icon, String title, int index, bool isSmallScreen) {
    final bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2.0),
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
          decoration: isSelected
              ? BoxDecoration(
                  border: Border.all(
                    // ignore: deprecated_member_use
                    color: const Color(0xFF1c49ff).withOpacity(0.2),
                    width: 2.0,
                  ),
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: Row(
            mainAxisAlignment: isSmallScreen
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 24.0,
                color: isSelected ? const Color(0xFF1c49ff) : Colors.black54,
              ),
              if (!isSmallScreen)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color:
                          isSelected ? const Color(0xFF1c49ff) : Colors.black54,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
