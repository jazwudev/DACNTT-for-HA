import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Desktop/tab_screen/forum.dart';
import 'package:my_project/Desktop/tab_screen/web_challenge_tab.dart';
import 'package:my_project/Desktop/tab_screen/web_chat_tab.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab.dart';
import 'package:my_project/Desktop/tab_screen/web_practice_tab.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';

class HomePageDesktop extends StatefulWidget {
  const HomePageDesktop({super.key});

  @override
  State<HomePageDesktop> createState() => _HomePageDesktopState();
}

class _HomePageDesktopState extends State<HomePageDesktop> {
  int _selectedIndex = 0;

  final List<Widget> _tabContents = [
    const WebHomeTab(),
    const Forum(),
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
          _buildMenuItem(FontAwesomeIcons.house, 'Trang chủ', 0, true),
          _buildMenuItem(FontAwesomeIcons.hippo, 'Diễn đàn', 1, true),
          _buildMenuItem(FontAwesomeIcons.lightbulb, 'Học', 2, true),
          _buildMenuItem(FontAwesomeIcons.gamepad, 'Giải trí', 3, true),
          _buildMenuItem(FontAwesomeIcons.faceSmile, 'Hồ sơ', 4, true),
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
      width: 180,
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
          _buildMenuItem(FontAwesomeIcons.house, 'Trang chủ', 0, false),
          _buildMenuItem(FontAwesomeIcons.hippo, 'Diễn đàn', 1, false),
          _buildMenuItem(FontAwesomeIcons.solidLightbulb, 'Học', 2, false),
          _buildMenuItem(FontAwesomeIcons.gamepad, 'Giải trí', 3, false),
          _buildMenuItem(FontAwesomeIcons.faceSmileWink, 'Hồ sơ', 4, false),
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
        padding: const EdgeInsets.only(right: 8.0, left: 8, top: 2),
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
                size: 22.0,
                color: isSelected ? const Color(0xFF1c49ff) : Colors.black54,
              ),
              if (!isSmallScreen)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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
