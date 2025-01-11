import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/pages/Courses/CourseTabPage.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExercisesPage.dart';
import 'package:my_project/pages/game_tab_mobile.dart';
import 'package:my_project/pages/videomusic_tab_mobile.dart';
import 'package:my_project/reusable_card.dart';

class EntertainmentPageMobile extends StatelessWidget {
  const EntertainmentPageMobile({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return DefaultTabController(
      length: 2, // Thay đổi từ 2 thành 3
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: height * 0.005,
          backgroundColor: const Color(0XFFfdfdfd),
          shape: const Border(
            bottom: BorderSide(
              color: Color(0xeff4e4e3),
              width: 1,
            ),
          ),
          bottom: const TabBar(
            tabAlignment: TabAlignment.center,
            labelColor: Color(0XFF070707),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF1c49ff),
            indicatorWeight: 5,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            tabs: [
              Tab(
                text: 'Trò chơi',
              ),
              Tab(
                text: 'Video & Âm nhạc',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const GameTabMobile(),
            const VideomusicTabMobile(),
          ],
        ),
      ),
    );
  }
}
