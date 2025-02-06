// home_page_desktop.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/vocabulary_search.dart';
import 'package:my_project/Desktop/custom_header.dart';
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
  Map<String, dynamic>? userInfo = {
    "photoUrl": null,
    "displayName": "Tên người dùng",
    "email": "user@example.com"
  };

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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xfff2f4fa),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: Padding(
            padding: const EdgeInsets.only(left: 60.0, right: 60),
            child: CustomHeader(
              menuItems: _menuItems,
              selectedIndex: _selectedIndex,
              userInfo: userInfo,
              userRole: userRole,
              onNavItemTap: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              onAdminPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const AdminPanel(),
                  ),
                );
              },
            ),
          ),
        ),
        body: Stack(
          children: [
            _tabContents[_selectedIndex],
            _buildChatBox(),
          ],
        ),
      ),
    );
  }

  Widget _buildChatBox() {
    return Positioned(
      bottom: 20,
      right: 20,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isChatExpanded = !_isChatExpanded;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          width: _isChatExpanded ? 350 : 60,
          height: _isChatExpanded ? 500 : 60,
          decoration: BoxDecoration(
            color: const Color(0xfff2f4fa),
            borderRadius: BorderRadius.circular(_isChatExpanded ? 20 : 30),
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
      ),
    );
  }

  Widget _buildMinimizedChatHeader() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(
          FontAwesomeIcons.robot,
          color: Color(0xFF1c49ff),
          size: 28,
        ),
      ),
    );
  }
}
