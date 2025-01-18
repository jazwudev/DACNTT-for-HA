import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Admin/tab_admin/Course/course_tab.dart';
import 'package:my_project/Admin/tab_admin/dashboard_tab.dart';
import 'package:my_project/Admin/tab_admin/User/users_tab.dart';
import 'package:my_project/Admin/tab_admin/Lesson/lesson_tab.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    Center(child: DashboardTab()),
    Center(child: UsersTab()),
    Center(child: CoursesTab()),
    Center(child: LessonTab()),
    Center(child: Text('Quản lý giao dịch Content')),
    Center(child: Text('Báo cáo & phản hồi Content')),
    Center(child: Text('Cài đặt Content')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Stack(
        children: [
          Positioned(
            left: MediaQuery.of(context).size.width < 760 ? 72 : 200,
            top: 0,
            bottom: 0,
            right: 0,
            child: _pages[_selectedIndex],
          ),
          Positioned(
            top: 8,
            bottom: 8,
            left: 8,
            child: Container(
              width: MediaQuery.of(context).size.width < 760 ? 72 : 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: const Border(
                  top: BorderSide(
                    color: Color(0xffe5e5e5),
                    width: 1.0,
                  ),
                  bottom: BorderSide(
                    color: Color(0xffe5e5e5),
                    width: 1.0,
                  ),
                  left: BorderSide(
                    color: Color(0xffe5e5e5),
                    width: 1.0,
                  ),
                  right: BorderSide(
                    color: Color(0xffe5e5e5),
                    width: 1.0,
                  ),
                ),
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  ..._buildDrawerItems(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDrawerItems(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isSmallScreen = screenWidth < 760;

    return [
      _buildDrawerItem(Iconsax.home, 'Dashboard', 0, isSmallScreen),
      _buildDrawerItem(Iconsax.profile_2user, 'Users', 1, isSmallScreen),
      _buildDrawerItem(Iconsax.book, 'Courses', 2, isSmallScreen),
      _buildDrawerItem(Iconsax.video_play, 'Lessons', 3, isSmallScreen),
      _buildDrawerItem(Iconsax.wallet, 'Transactions', 4, isSmallScreen),
      _buildDrawerItem(Iconsax.chart, 'Reports & Feedback', 5, isSmallScreen),
      _buildDrawerItem(Iconsax.setting, 'Settings', 6, isSmallScreen),
    ];
  }

  Widget _buildDrawerItem(
      IconData icon, String title, int index, bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.black54,
          size: 18,
        ),
        title: isSmallScreen
            ? null
            : Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
        selected: _selectedIndex == index,
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}