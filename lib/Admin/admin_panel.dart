import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Admin/tab_admin/Course/course_tab.dart';
import 'package:my_project/Admin/tab_admin/Notifications/notification_tab.dart';
import 'package:my_project/Admin/tab_admin/Transactions/transaction_tab.dart';
import 'package:my_project/Admin/tab_admin/dashboard_tab.dart';
import 'package:my_project/Admin/tab_admin/User/users_tab.dart';
import 'package:my_project/Admin/tab_admin/Lesson/lesson_tab.dart';
import 'package:my_project/Desktop/home_page_desktop.dart';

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
    Center(child: NotificationTab(),),
    Center(child: TransactionTab()),
    Center(child: Text('Báo cáo & phản hồi Content')),
    Center(child: Text('Cài đặt Content')),
  ];

  @override
  Widget build(BuildContext context) {
    bool isSmallScreen = MediaQuery.of(context).size.width < 760;
    
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: Row(
        children: [
          Container(
            width: isSmallScreen ? 72 : 200,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: isSmallScreen
                      ? const FlutterLogo(size: 40)
                      : Text(
                          'Admin Panel',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                ),

                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: _buildDrawerItems(context, isSmallScreen),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: IconButton(
                  icon: Icon(Icons.home, 
                    color: Colors.blue[800],
                  ),
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const HomePageDesktop(isFromAdmin: true)
                      ),
                    );
                  },
                  tooltip: 'Về trang người dùng',
                ),
              ),

              ],
            ),
          ),
          Expanded(
            child: Container(
              color: const Color(0xfff5f5f5),
              child: _pages[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDrawerItems(BuildContext context, bool isSmallScreen) {
    return [
      _buildDrawerItem(Iconsax.home, 'Dashboard', 0, isSmallScreen),
      _buildDrawerItem(Iconsax.profile_2user, 'Users', 1, isSmallScreen),
      _buildDrawerItem(Iconsax.book, 'Courses', 2, isSmallScreen),
      _buildDrawerItem(Iconsax.video_play, 'Lessons', 3, isSmallScreen),
      _buildDrawerItem(Iconsax.notification, 'Notifications', 4, isSmallScreen),
      _buildDrawerItem(Iconsax.wallet, 'Transactions', 5, isSmallScreen),
      _buildDrawerItem(Iconsax.chart, 'Reports', 6, isSmallScreen),
      _buildDrawerItem(Iconsax.setting, 'Settings', 7, isSmallScreen),
    ];
  }

  Widget _buildDrawerItem(
    IconData icon, 
    String title, 
    int index, 
    bool isSmallScreen
  ) {
    bool isSelected = _selectedIndex == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue[50] : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.blue[800] : Colors.grey,
          size: 22,
        ),
        title: !isSmallScreen
            ? Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.blue[800] : Colors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              )
            : null,
        selected: isSelected,
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
