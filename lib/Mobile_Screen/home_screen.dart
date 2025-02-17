import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:zap/pages/Profile/profile_page.dart';
import 'package:zap/pages/Forum/forum_page_mobile.dart';
import 'package:zap/pages/Home/home_page.dart';
import 'package:zap/pages/entertainment_page_mobile.dart';
import 'package:zap/pages/study_page_mobile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentPageIndex = 0;
  Map<String, dynamic>? _userData;
  final UserDataService _userDataService = UserDataService();

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final data = await _userDataService.loadUserData();
      if (mounted && data != null) {
        setState(() {
          _userData = data;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userData = {};
        });
      }
      debugPrint('Lỗi khi tải dữ liệu người dùng: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userData == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Đang tải dữ liệu...',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    final List<Widget> pages = [
      HomePage(userData: _userData!),
      ForumPageMobile(userData: _userData!),
      StudyPageMobile(userData: _userData!),
      const EntertainmentPageMobile(),
      ProfilePage(userData: _userData!),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      bottomNavigationBar: Opacity(
        opacity: 0.75,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF7F7F7),
            border: Border(
              top: BorderSide(
                color: Color(0xFFE4E4E3), // Sửa mã màu cho hợp lệ
                width: 1.0,
              ),
            ),
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.12,
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              onDestinationSelected: (int index) {
                if (mounted) {
                  setState(() {
                    currentPageIndex = index;
                  });
                }
              },
              selectedIndex: currentPageIndex,
              destinations: const <Widget>[
                NavigationDestination(
                  selectedIcon:
                      Icon(FontAwesomeIcons.house, color: Color(0xFF1C49FF)),
                  icon: Icon(FontAwesomeIcons.house, color: Colors.black54),
                  label: 'Trang chủ',
                ),
                NavigationDestination(
                  selectedIcon:
                      Icon(FontAwesomeIcons.hippo, color: Color(0xFF1C49FF)),
                  icon: Icon(FontAwesomeIcons.hippo, color: Colors.black54),
                  label: 'Diễn đàn',
                ),
                NavigationDestination(
                  selectedIcon: Icon(FontAwesomeIcons.solidLightbulb,
                      color: Color(0xFF1C49FF)),
                  icon: Icon(FontAwesomeIcons.solidLightbulb,
                      color: Colors.black54),
                  label: 'Học',
                ),
                NavigationDestination(
                  selectedIcon:
                      Icon(FontAwesomeIcons.gamepad, color: Color(0xFF1C49FF)),
                  icon: Icon(FontAwesomeIcons.gamepad, color: Colors.black54),
                  label: 'Giải trí',
                ),
                NavigationDestination(
                  selectedIcon: Icon(FontAwesomeIcons.solidFaceSmile,
                      color: Color(0xFF1C49FF)),
                  icon: Icon(FontAwesomeIcons.solidFaceSmile,
                      color: Colors.black54),
                  label: 'Hồ sơ',
                ),
              ],
            ),
          ),
        ),
      ),
      body: pages[currentPageIndex],
    );
  }
}
