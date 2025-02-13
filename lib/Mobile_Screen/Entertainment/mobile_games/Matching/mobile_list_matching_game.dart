import 'package:flutter/material.dart';
import 'package:zap/Api/GameService.dart';
import 'package:zap/Desktop/tab_screen/Entertainment/GameButtonWebEnt.dart';
import 'package:zap/Mobile_Screen/Entertainment/mobile_games/Matching/mobile_matching_game.dart';

class MatchingGameLevel extends StatefulWidget {
  const MatchingGameLevel({super.key});

  @override
  State<MatchingGameLevel> createState() => _MatchingGameLevelState();
}

class _MatchingGameLevelState extends State<MatchingGameLevel> {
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
      final data = await GameService.getGameTypeInfo('matching');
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
              MatchingGame(levelId: levelId, levelData: levelData),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "List games",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      IconButton(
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
                    ],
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
                            vertical: 8.0,
                            horizontal: 16.0,
                          ),
                          child: GameButton(
                            title: levelData['title'] ?? levelKey,
                            description:
                                levelData['description'] ?? 'No description',
                            onPressed: () {
                              navigateToGame(levelKey, levelData);
                            },
                            imageUrl: levelData['image'] ?? '',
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
    );
  }
}
