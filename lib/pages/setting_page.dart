import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:my_project/pages/profile_page.dart';
import 'package:my_project/reuseable_items.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cài đặt',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(EvaIcons.arrowIosBackOutline),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePage(),
              ),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blueAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.0),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.black.withOpacity(0.1),
                  //     blurRadius: 8,
                  //     offset: Offset(0, 4),
                  //   ),
                  // ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusableCard(
                      title: 'Quản lý gói thành viên',
                      color: Colors.blueAccent,
                      onTap: () {
                        print('Card 1 clicked');
                      },
                    ),
                    const SizedBox(height: 8),
                    ReusableCard(
                      title: 'Card 2',
                      color: Colors.greenAccent,
                      onTap: () {
                        print('Card 2 clicked');
                      },
                    ),
                    const SizedBox(height: 8),
                    ReusableCard(
                      title: 'Card 3',
                      color: Colors.orangeAccent,
                      onTap: () {
                        print('Card 3 clicked');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
