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

/// Các biến kiểu chữ dùng chung (đồng bộ với WebEntertainmentTab)
const TextStyle headerStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const TextStyle subHeaderStyle = TextStyle(
  fontSize: 14,
  color: Colors.black54,
);
const TextStyle buttonTitleStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const TextStyle buttonSubtitleStyle = TextStyle(
  fontSize: 12,
  color: Colors.black54,
);

class HomePageDesktop extends StatefulWidget {
  final bool isFromAdmin;

  const HomePageDesktop({super.key, this.isFromAdmin = false});

  @override
  State<HomePageDesktop> createState() => _HomePageDesktopState();
}

class _HomePageDesktopState extends State<HomePageDesktop> {
  // Biến userInfo chứa thông tin của người dùng (vd: photoUrl, displayName, email,...)
  // Bạn cần cập nhật giá trị này từ API hoặc local storage khi có dữ liệu thực.
  Map<String, dynamic>? userInfo = {
    "photoUrl": null, // Thử thay bằng URL hợp lệ nếu có.
    "displayName": "Tên người dùng",
    "email": "user@example.com"
  };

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
    // Ở đây bạn có thể gọi API hoặc lấy dữ liệu từ local storage để cập nhật userInfo.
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
      // Bỏ themedata, kiểu chữ được áp dụng qua biến đã khai báo trực tiếp trong Text widget.
      home: Scaffold(
        backgroundColor: const Color(0xfff2f4fa),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: Padding(
            padding: const EdgeInsets.only(left: 60.0, right: 60),
            child: _buildCustomHeader(),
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

  Widget _buildCustomHeader() {
    // Lấy chiều rộng màn hình hiện tại
    double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding:
          const EdgeInsets.only(top: 20.0, right: 60, left: 60, bottom: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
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
            // Logo
            Image.asset(
              'assets/images/logo.png',
              width: 40,
              height: 40,
            ),
            // Phần giữa: Search + Nav Items
            Row(
              children: [
                // Search field (có toggle hiển thị)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SizeTransition(
                        sizeFactor: animation,
                        axis: Axis.horizontal,
                        child: child,
                      ),
                    );
                  },
                  child: _isSearchVisible
                      ? MouseRegion(
                          key: const ValueKey('textfield'),
                          onExit: (_) {
                            setState(() {
                              _isSearchVisible = false;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) =>
                                      const VocabularySearch(),
                                );
                              },
                              child: SizedBox(
                                height: 35,
                                width: 300,
                                child: TextField(
                                  controller: _searchController,
                                  cursorColor: const Color(0xff1c49ff),
                                  decoration: InputDecoration(
                                    hintText: 'Tìm kiếm từ vựng...',
                                    hintStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.grey,
                                    ),
                                    prefixIcon: const Icon(
                                      FontAwesomeIcons.magnifyingGlass,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : MouseRegion(
                          key: const ValueKey('icon'),
                          onEnter: (_) {
                            setState(() {
                              _isSearchVisible = true;
                            });
                          },
                          child: IconButton(
                            icon: const Icon(
                              FontAwesomeIcons.magnifyingGlass,
                              color: Colors.black54,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isSearchVisible = true;
                              });
                            },
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                // Nếu màn hình nhỏ (<700px) thì hiển thị dropdown thay cho các nav item
                screenWidth < 800
                    ? PopupMenuButton<int>(
                        color: Colors.white,
                        icon: const Icon(
                          FontAwesomeIcons.bars,
                          color: Colors.black54,
                          size: 20,
                        ),
                        itemBuilder: (context) => List.generate(
                          _menuItems.length,
                          (index) => PopupMenuItem<int>(
                            value: index,
                            child: Row(
                              children: [
                                Text(
                                  _menuItems[index].title,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _selectedIndex == index
                                        ? const Color(0xFF1c49ff)
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        onSelected: (int index) {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                      )
                    : Row(
                        children: List.generate(
                          _menuItems.length,
                          (index) => _buildNavItem(
                            _menuItems[index].icon,
                            _menuItems[index].title,
                            index,
                          ),
                        ),
                      ),
                // Icon chọn ngôn ngữ
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.language,
                    color: Colors.black54,
                    size: 20,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
            // Nếu user là admin, hiển thị icon admin
            if (userRole == 'admin')
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.black54,
                  ),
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

    if (title == 'Hồ sơ') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedIndex = index;
            });
          },
          borderRadius: BorderRadius.circular(50),
          child: CircleAvatar(
            radius: 16,
            backgroundImage: (userInfo != null && userInfo!["photoUrl"] != null)
                ? NetworkImage(userInfo!["photoUrl"])
                : null,
            backgroundColor: isSelected
                ? selectedColor.withOpacity(0.1)
                : Colors.transparent,
            child: (userInfo == null || userInfo!["photoUrl"] == null)
                ? const Icon(
                    FontAwesomeIcons.solidUser,
                    size: 16,
                    color: Colors.black54,
                  )
                : null,
          ),
        ),
      );
    } else {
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
                    fontWeight: FontWeight.bold,
                    color: isSelected ? selectedColor : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  // Giao diện chatbox dạng floating button với icon robot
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

class MenuItemData {
  final IconData icon;
  final String title;

  MenuItemData(this.icon, this.title);
}
