import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/forum/adv_forum.dart';
import 'package:my_project/Desktop/tab_screen/forum/news_forum.dart';

class RepublicBody extends StatefulWidget {
  final Future<Map<String, dynamic>> userInfo;

  const RepublicBody({super.key, required this.userInfo});

  @override
  State<RepublicBody> createState() => _RepublicBodyState();
}

class _RepublicBodyState extends State<RepublicBody> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.7,
          height: screenHeight,
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: NewsForum(userInfo: widget.userInfo),
              ),
              const SizedBox(width: 20),
              const Expanded(
                flex: 1,
                child: AdvForum(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
