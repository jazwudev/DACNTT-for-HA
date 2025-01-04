import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/multi_choice_game.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

class ListGameLevel extends StatefulWidget {
  const ListGameLevel({super.key});

  @override
  State<ListGameLevel> createState() => _ListGameLevelState();
}

class _ListGameLevelState extends State<ListGameLevel> {
  final List<Map<String, dynamic>> levels = [
    {
      "image": "assets/images/gamebuttonimages/level.png",
      "title": "Beginner",
      "description": "For those just starting out.",
    },
    {
      "image": "assets/images/gamebuttonimages/level.png",
      "title": "Intermediate",
      "description": "For learners with some experience.",
    },
    {
      "image": "assets/images/gamebuttonimages/level.png",
      "title": "Advanced",
      "description": "For confident English speakers.",
    },
    {
      "image": "assets/images/gamebuttonimages/level.png",
      "title": "Expert",
      "description": "For mastering English skills.",
    },
  ];

  void navigateToGame(int levelId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiChoiceGame(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView.builder(
        itemCount: levels.length,
        itemBuilder: (context, index) {
          final level = levels[index];
          return Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: GameButton(
              title: level['title'],
              description: level['description'],
              imagePath: level['image'],
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MultiChoiceGame()),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
