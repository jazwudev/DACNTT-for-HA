import 'package:flutter/material.dart';
import 'package:my_project/Api/GameService.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Multiple_Choice/multi_choice_game.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/GameButtonWebEnt.dart';

class MultipleChoiceGameLevel extends StatefulWidget {
  const MultipleChoiceGameLevel({super.key});

  @override
  State<MultipleChoiceGameLevel> createState() =>
      _MultipleChoiceGameLevelState();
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
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MultiChoiceGame(levelId: levelId, levelData: levelData),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              width: screenWidth * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () {
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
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
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, // Số cột, điều chỉnh theo ý muốn
                          childAspectRatio:
                              1.5, // Tỉ lệ chiều rộng/chiều cao của mỗi ô
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: gameTypeInfo.length,
                        itemBuilder: (context, index) {
                          final levelKey = gameTypeInfo.keys.elementAt(index);
                          final levelData = gameTypeInfo[levelKey];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 16.0,
                            ),
                            child: SizedBox(
                              height: 200,
                              child: GameButton(
                                title: levelData['title'] ?? levelKey,
                                description:
                                    levelData['description'] ?? 'No description',
                                onPressed: () {
                                  navigateToGame(levelKey, levelData);
                                },
                                imageUrl: levelData['image'] ?? '',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
