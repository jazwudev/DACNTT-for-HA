import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/CongDongChuDe.dart';
import 'package:my_project/pages/home_page.dart';
import 'package:my_project/pages/challenge_page.dart';
import 'package:my_project/pages/profile_page.dart';
import 'package:my_project/practice_page.dart'; // Import the new Ôn tập page

void main() => runApp(const HomeScreen());

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentPageIndex = 0;

  // Add the Ôn tập page to the pages list
  final List<Widget> pages = [
    const HomePage(),
    const CongDongChuDePage(),
     const PracticePage(),
    const ChallengePage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFFf7f7f7),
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
                  setState(() {
                    currentPageIndex = index;
                  });
                },
                selectedIndex: currentPageIndex,
                destinations: const <Widget>[
                  NavigationDestination(
                    selectedIcon:
                        Icon(Iconsax.home_25, color: Color(0xFF1c49ff)),
                    icon: Icon(Iconsax.home_25),
                    label: 'Trang chủ',
                  ),
                  NavigationDestination(
                    selectedIcon:
                        Icon(Iconsax.people5, color: Color(0xFF1c49ff)),
                    icon: Icon(Iconsax.people5),
                    label: 'Trò chuyện',
                  ),
                  NavigationDestination(
                    selectedIcon:
                        Icon(Iconsax.flash_15, color: Color(0xFF1c49ff)),
                    icon: Icon(Iconsax.flash_15),
                    label: 'Ôn tập',
                  ),
                  NavigationDestination(
                    selectedIcon:
                        Icon(Iconsax.medal_star5, color: Color(0xFF1c49ff)),
                    icon: Icon(Iconsax.medal_star5),
                    label: 'Thử thách',
                  ),
                  NavigationDestination(
                    selectedIcon:
                        Icon(Iconsax.profile_circle5, color: Color(0xFF1c49ff)),
                    icon: Icon(Iconsax.profile_circle5),
                    label: 'Hồ sơ',
                  ),
                ],
              ),
            ),
          ),
        ),
        body: pages[currentPageIndex],
      ),
    );
  }
}
