import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/vocabulary_search.dart';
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
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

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
        backgroundColor: Colors.white,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Padding(
            padding: const EdgeInsets.only(left: 100.0, right: 100),
            child: _buildCustomHeader(),
          ),
        ),
        body: Stack(
          children: [
            _tabContents[_selectedIndex],
            Positioned(bottom: 20, right: 20, child: _buildChatBox()),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 50,
              height: 50,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.magnifyingGlass,
                    color: Colors.black54,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSearchVisible = !_isSearchVisible;
                    });
                  },
                ),
                if (_isSearchVisible)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => const VocabularySearch(),
                        );
                      },
                      child: SizedBox(
                        height: 40,
                        width: 300,
                        child: AbsorbPointer(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Tìm từ vựng...',
                              hintStyle: const TextStyle(fontSize: 12, color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: const BorderSide(color: Colors.black45),
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ...List.generate(
                  _menuItems.length,
                  (index) => _buildNavItem(
                    _menuItems[index].icon,
                    _menuItems[index].title,
                    index,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.language,
                    color: Colors.black54,
                    size: 20,
                  ),
                  onPressed: () {
                    // Implement search functionality here
                  },
                ),
              ],
            ),
            if (userRole == 'admin')
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: const Icon(Icons.admin_panel_settings,
                      color: Colors.black54),
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const AdminPanel(),
                      ),
                    );
                  },
                  tooltip: 'Trang quản trị',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, int index) {
    final bool isSelected = _selectedIndex == index;
    const Color selectedColor = Color(0xFF1c49ff);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: isSelected
              ? BoxDecoration(
                  color: selectedColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.bold,
                  color: isSelected ? selectedColor : Colors.black54,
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
