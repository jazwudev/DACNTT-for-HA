// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/ChatDialog.dart';
import 'package:my_project/Desktop/tab_screen/forum/forum.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/web_entertainment_tab.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/web_study_tab.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePageDesktop extends StatefulWidget {
  final bool isFromAdmin;

  const HomePageDesktop({super.key, this.isFromAdmin = false});

  @override
  State<HomePageDesktop> createState() => _HomePageDesktopState();
}

class _HomePageDesktopState extends State<HomePageDesktop> {
  int _selectedIndex = 0;
  String? userRole;
  bool _isChatExpanded = false;

  final List<Widget> _tabContents = [
    const WebHomeTab(),
    const Forum(groupId: '', groupName: ''),
    const WebStudyTab(),
    const WebEntertainmentTab(),
    const WebProfileTab(),
  ];

  final List<MenuItemData> _menuItems = [
    MenuItemData(FontAwesomeIcons.house, 'Trang chủ'),
    MenuItemData(FontAwesomeIcons.hippo, 'Diễn đàn'),
    MenuItemData(FontAwesomeIcons.solidLightbulb, 'Học'),
    MenuItemData(FontAwesomeIcons.gamepad, 'Giải trí'),
    MenuItemData(FontAwesomeIcons.solidFaceSmile, 'Hồ sơ'),
  ];

  @override
  void initState() {
    super.initState();
    if (!widget.isFromAdmin) {
      _checkUserRole();
    } else {
      _getUserRole().then((role) {
        setState(() {
          userRole = role;
        });
      });
    }
  }

  Future<void> _checkUserRole() async {
    final role = await _getUserRole();
    setState(() {
      userRole = role;
    });

    if (userRole == 'admin') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const AdminPanel(),
        ),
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
            _buildSidebar(isSmallScreen),
            Expanded(
              child: Stack(
                children: [
                  _tabContents[_selectedIndex],
                  _buildAdminButton(),
                  // Thêm chatbox vào đây
                  Positioned(bottom: 20, right: 20, child: _buildChatBox()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(bool isSmallScreen) {
    return Container(
      width: isSmallScreen ? 80 : 180,
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(
            color: Color(0xFFe5e5e5),
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          _buildLogo(isSmallScreen),
          const SizedBox(height: 10),
          ...List.generate(
            _menuItems.length,
            (index) => _buildMenuItem(
              _menuItems[index].icon,
              _menuItems[index].title,
              index,
              isSmallScreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(bool isSmallScreen) {
    return Image.asset(
      'assets/images/logo.png',
      width: isSmallScreen ? 40 : 100,
      height: isSmallScreen ? 40 : 100,
    );
  }

  Widget _buildAdminButton() {
    return userRole == 'admin'
        ? Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanel(),
                  ),
                );
              },
              tooltip: 'Trang quản trị',
            ),
          )
        : const SizedBox.shrink();
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    int index,
    bool isSmallScreen,
  ) {
    final bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
          decoration: isSelected
              ? BoxDecoration(
                  color: const Color(0xFF1c49ff).withOpacity(0.1),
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
                size: 18.0,
                color: isSelected ? const Color(0xFF1c49ff) : Colors.black54,
              ),
              if (!isSmallScreen)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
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

  Widget _buildChatBox() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isChatExpanded = !_isChatExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: _isChatExpanded ? 350 : 50,
        height: _isChatExpanded ? 500 : 50,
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
        child:
            _isChatExpanded ? const ChatDialog() : _buildMinimizedChatHeader(),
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
          size: 25,
        ),
      ),
    );
  }
}

class MenuItemData {
  final IconData icon;
  final String title;

  MenuItemData(this.icon, this.title);
}
