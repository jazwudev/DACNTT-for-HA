// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/tab_screen/forum/forum.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/web_entertainment_tab.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/web_study_tab.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePageDesktop extends StatefulWidget {
  const HomePageDesktop({super.key});

  @override
  State<HomePageDesktop> createState() => _HomePageDesktopState();
}

class _HomePageDesktopState extends State<HomePageDesktop> {
  int _selectedIndex = 0;
  String? userRole;

  final List<Widget> _tabContents = [
    const WebHomeTab(),
    const Forum(groupId: '', groupName: ''),
    const WebStudyTab(),
    const WebEntertainmentTab(),
    const WebProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final role = await _getUserRole();
    setState(() {
      userRole = role;
    });

    if (userRole == 'admin') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AdminPanel()),
      );
    }
  }

  Future<String?> _getUserRole() async {
    if (kIsWeb) {
      const FlutterSecureStorage secureStorage = FlutterSecureStorage();
      return await secureStorage.read(key: 'role');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString('role');
    }
  }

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
          _buildMenuItem(FontAwesomeIcons.solidLightbulb, 'Học', 2, true),
          _buildMenuItem(FontAwesomeIcons.gamepad, 'Giải trí', 3, true),
          _buildMenuItem(FontAwesomeIcons.solidFaceSmile, 'Hồ sơ', 4, true),
        ],
      ),
    );
  }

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
          _buildMenuItem(FontAwesomeIcons.solidFaceSmile, 'Hồ sơ', 4, false),
        ],
      ),
    );
  }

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