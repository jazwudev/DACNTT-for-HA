import 'package:flutter/material.dart';
import 'package:my_project/Api/GameService.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Multiple_Choice/multi_choice_game.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

class MultipleChoiceGameLevel extends StatefulWidget {
  const MultipleChoiceGameLevel({super.key});

  @override
  State<MultipleChoiceGameLevel> createState() => _MultipleChoiceGameLevelState();
}

class _MultipleChoiceGameLevelState extends State<MultipleChoiceGameLevel> {
  Map<String, dynamic> gameTypeInfo = {};
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    GameService.initialize();
    _loadGameTypeInfo();
  }

  Future<void> _loadGameTypeInfo() async {
    try {
      final data = await GameService.getGameTypeInfo('multiple_choice');
      setState(() {
        gameTypeInfo = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load game type info: $e';
        isLoading = false;
      });
    }
  }

  void navigateToGame(String levelId, Map<String, dynamic> levelData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiChoiceGame(levelId: levelId, levelData: levelData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.close,
                color: Color(0xffafafaf),
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (errorMessage.isNotEmpty)
            Center(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: gameTypeInfo.length,
                itemBuilder: (context, index) {
                  final levelKey = gameTypeInfo.keys.elementAt(index);
                  final levelData = gameTypeInfo[levelKey];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 16.0),
                    child: GameButton(
                      title: levelData['title'] ?? levelKey,
                      description: levelData['description'] ?? 'No description',
                      imagePath: levelData['image'] ?? 'assets/images/gamebuttonimages/level.png',
                      onPressed: () {
                        navigateToGame(levelKey, levelData);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}