// ignore_for_file: deprecated_member_use

import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_project/Mobile_Screen/home_screen.dart';
import 'package:my_project/pages/Notifications/NotificationsPage.dart';
import 'package:my_project/reuseable_items.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Mobile_Screen/LoginOptionScreen.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFf7f7f7),
        title: const Text(
          'Cài đặt',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        leading: IconButton(
          icon: const Icon(EvaIcons.arrowIosBackOutline),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusableCard(
                      title: 'Quản lý gói thành viên',
                      color: Colors.blueAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 1 clicked');
                        }
                      },
                    ),
                    ReusableCard(
                      title: 'Xem lịch sử đăng ký',
                      color: Colors.greenAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 2 clicked');
                        }
                      },
                    ),
                    ReusableCard(
                      title: 'Quản lý tài khoản',
                      color: Colors.orangeAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 3 clicked');
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusableCard(
                      title: 'Thông báo',
                      color: Colors.blueAccent,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const NotificationsPage()),
                        );
                      },
                    ),
                    ReusableCard(
                      title: 'Xoá bộ nhớ đệm',
                      color: Colors.greenAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 2 clicked');
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusableCard(
                      title: 'Trung tâm hỗ trợ',
                      color: Colors.blueAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 1 clicked');
                        }
                      },
                    ),

                    ReusableCard(
                      title: 'Ngôn ngữ trên ứng dụng',
                      color: Colors.greenAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 2 clicked');
                        }
                      },
                    ),

                    ReusableCard(
                      title: 'Khoá học Ngoại ngữ',
                      color: Colors.orangeAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 3 clicked');
                        }
                      },
                    ),

                    ReusableCard(
                      title: 'Giới thiệu',
                      color: Colors.pinkAccent,
                      onTap: () {
                        if (kDebugMode) {
                          print('Card 3 clicked');
                        }
                      },
                    ),

                    ReusableCard(
                      title: 'Đăng xuất',
                      color: Colors.redAccent,
                      onTap: () async {
                        await FirebaseAuth.instance.signOut();
                        SharedPreferences prefs = await SharedPreferences.getInstance();

                        await prefs.setBool('isLoggedIn', false);
                        await prefs.remove('userUID');

                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đăng xuất thành công!')),
                        );

                        Navigator.pushReplacement(
                          // ignore: use_build_context_synchronously
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginOptionScreen(),
                          ),
                        );
                      },
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
