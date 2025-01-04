import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/list_game_level.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/fill_blank_game.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/multi_choice_game.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

class WebPracticeTab extends StatefulWidget {
  const WebPracticeTab({super.key});

  @override
  State<WebPracticeTab> createState() => _WebPracticeTabState();
}

class _WebPracticeTabState extends State<WebPracticeTab> {
  void onFillBlankGamePressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FillBlankGame()),
    );
  }

  void onMultiChoiceGamePressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ListGameLevel()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Ôn tập dưới dạng',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      GameButton(
                        title: 'Người giỏi điền',
                        description: 'Description of Game 1',
                        imagePath: 'assets/images/gamebuttonimages/GB001.png',
                        onPressed:
                            onFillBlankGamePressed, 
                      ),
                      const SizedBox(height: 20),
                      GameButton(
                        title: 'Người giỏi chọn',
                        description: 'Description of Game 2',
                        imagePath: 'assets/images/gamebuttonimages/GB002.png',
                        onPressed:
                            onMultiChoiceGamePressed, 
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 32, top: 16),
                child: Column(
                  children: [
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                    const SizedBox(height: 20),
                    InforContainer(
                      title: 'Title',
                      buttonText: 'Xem thêm',
                      imagePath: 'assets/images/cardcourseimage/CC001.png',
                      description:
                          'Hoàn thành một bài học để tham gia bảng xếp hạng tuần này và thi đua với những người học khác',
                      onButtonPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
