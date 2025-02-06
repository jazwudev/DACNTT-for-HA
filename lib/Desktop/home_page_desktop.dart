// home_page_desktop.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Admin/admin_panel.dart';
import 'package:my_project/Api/AdminService.dart';
import 'package:my_project/Desktop/OnboardingDesktop/widgets/vocabulary_search.dart';
import 'package:my_project/Desktop/custom_header.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab_components.dart/ChatDialog.dart';
import 'package:my_project/Desktop/tab_screen/forum/forum.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/web_entertainment_tab.dart';
import 'package:my_project/Desktop/tab_screen/Home/web_home_tab.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/web_study_tab.dart';
import 'package:my_project/Desktop/tab_screen/Profile/web_profile_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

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

  Map<String, dynamic>? userInfo = {
    "photoUrl": null,
    "displayName": "Tên người dùng",
    "email": "user@example.com"
  };

  int _selectedIndex = 0;
  String? userRole;
  bool _isChatExpanded = false;
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  String? userId;
  late UserManager _userManager;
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
    _initializeUserManager();
  }

  Future<void> _initializeUserManager() async {
    _userManager = UserManager();
    
    // Khởi tạo dịch vụ
    AdminService.initialize();

    // Tải thông tin người dùng
    await _userManager.loadUserData();

    // Kiểm tra vai trò
    if (!widget.isFromAdmin) {
      await _checkUserRole();
    }
  }

  Future<void> loadUserData() async {
    try {
      userId = await _loadUserId();
      userRole = await _getUserRole();
    } catch (e) {
      print('Lỗi tải dữ liệu người dùng: $e');
    }
  }

Future<String?> _loadUserId() async {
    try {
      if (kIsWeb) {
        const storage = FlutterSecureStorage();
        return await storage.read(key: 'userId');
      } else {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString('userId');
      }
    } catch (e) {
      print('Lỗi lấy ID người dùng: $e');
      return null;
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
    try {
      if (kIsWeb) {
        const storage = FlutterSecureStorage();
        return await storage.read(key: 'role');
      } else {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString('role');
      }
    } catch (e) {
      print('Lỗi lấy vai trò người dùng: $e');
      return null;
    }
  }

Future<void> _getNotifications() async {
    try {
      final userId = _userManager.userId;
      if (userId == null) {
        _showErrorMessage('Không thể xác định người dùng');
        return;
      }

      final notifications = await AdminService.getNotificationsByUserId(userId);
      if (notifications.isEmpty) {
        _showErrorMessage('Không có thông báo mới');
        return;
      }

      _showNotificationDialog(notifications);
    } catch (error) {
      _showErrorMessage('Lỗi: $error');
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showNotificationDialog(List notifications) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Thông báo',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.6,
          child: ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final formattedTime = DateFormat('dd/MM/yyyy HH:mm').format(
                DateTime.fromMillisecondsSinceEpoch(notification['timestamp']),
              );

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification['title'] ?? 'Không có tiêu đề',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notification['body'] ?? 'Không có nội dung',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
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

  Widget _buildCustomHeader() {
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
            Image.asset(
              'assets/images/logo.png',
              width: 40,
              height: 40,
            ),
            Row(
              children: [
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
              const SizedBox(width: 12,),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.bell,
                    color: Colors.black54,
                    size: 20,
                  ),
                  onPressed: () {
                    _getNotifications();
                  },
                ),
              )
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

class UserManager {
  String? userId;
  String? userRole;
  Map<String, dynamic>? userInfo = {
    "photoUrl": null,
    "displayName": "Tên người dùng",
    "email": "user@example.com"
  };

  Future<void> loadUserData() async {
    userId = await _loadUserId();
    userRole = await _getUserRole();
  }

  Future<String?> _loadUserId() async {
    if (kIsWeb) {
      final storage = const FlutterSecureStorage();
      return await storage.read(key: 'userId');
    } else {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('userId');
    }
  }

  Future<String?> _getUserRole() async {
    if (kIsWeb) {
      final storage = const FlutterSecureStorage();
      return await storage.read(key: 'role');
    } else {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('role');
    }
  }
}

class MenuItemData {
  final IconData icon;
  final String title;

  MenuItemData(this.icon, this.title);
}
