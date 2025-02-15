import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:zap/Function/UserHelper.dart';
import 'package:zap/pages/forum_page_mobile.dart';
import 'package:zap/pages/Home/home_page.dart';
import 'package:zap/pages/entertainment_page_mobile.dart';
import 'package:zap/pages/Profile/profile_page.dart';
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
  Future<void> loadUserData() async {
    _userData = await _userDataService.loadUserData();
  }

  @override
  Widget build(BuildContext context) {
    if (_userData == null) {
      return const Center(child: CircularProgressIndicator()); 
    }

    final List<Widget> pages = [
      HomePage(userData: _userData!),
      ForumPageMobile(userData: _userData!),
      StudyPageMobile(userData: _userData!),
      const EntertainmentPageMobile(),
      ProfilePage(userData: _userData!),
    ];

    return Scaffold(
      backgroundColor: Color(0xFFf7f7f7),
      bottomNavigationBar: Opacity(
        opacity: 0.75,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFf7f7f7),
            border: Border(
              top: BorderSide(
                color: Color(0xeff4e4e3),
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
                      Icon(FontAwesomeIcons.house, color: Color(0xFF1c49ff)),
                  icon: Icon(FontAwesomeIcons.house, color: Colors.black54),
                  label: 'Trang chủ',
                ),
                NavigationDestination(
                  selectedIcon:
                      Icon(FontAwesomeIcons.hippo, color: Color(0xFF1c49ff)),
                  icon: Icon(FontAwesomeIcons.hippo, color: Colors.black54),
                  label: 'Diễn đàn',
                ),
                NavigationDestination(
                  selectedIcon: Icon(FontAwesomeIcons.solidLightbulb,
                      color: Color(0xFF1c49ff)),
                  icon: Icon(FontAwesomeIcons.solidLightbulb,
                      color: Colors.black54),
                  label: 'Học',
                ),
                NavigationDestination(
                  selectedIcon:
                      Icon(FontAwesomeIcons.gamepad, color: Color(0xFF1c49ff)),
                  icon: Icon(FontAwesomeIcons.gamepad, color: Colors.black54),
                  label: 'Giải trí',
                ),
                NavigationDestination(
                  selectedIcon: Icon(FontAwesomeIcons.solidFaceSmile,
                      color: Color(0xFF1c49ff)),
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
