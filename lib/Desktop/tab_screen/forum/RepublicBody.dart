import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/forum/adv_forum.dart';
import 'package:my_project/Desktop/tab_screen/forum/news_forum.dart';

class RepublicBody extends StatelessWidget {
  const RepublicBody({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            height: screenHeight,
            padding: const EdgeInsets.all(10),
            color: Colors.grey[200],
            child: const Padding(
              padding: EdgeInsets.only(top: 16.0, left: 128, right: 128),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: NewsForum(),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    flex: 1,
                    child: AdvForum(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}