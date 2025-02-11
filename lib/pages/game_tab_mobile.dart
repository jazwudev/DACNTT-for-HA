import 'package:flutter/material.dart';
import 'package:my_project/Api/GameService.dart'; // Import GameService
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Fill_The_Blank/ListFillTheBlankGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Matching/ListMatchingGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Multiple_Choice/ListMultipleChoiceGameLevel.dart';
import 'package:my_project/Desktop/widgets/game_button.dart'; // Import GameButton

class GameTabMobile extends StatefulWidget {
  const GameTabMobile({super.key});

  @override
  State<GameTabMobile> createState() => _GameTabMobileState();
}

class _GameTabMobileState extends State<GameTabMobile> {
  List<String> gameTypes = [];
  String gameErrorMessage = '';
  bool isGameLoading = true;

  @override
  void initState() {
    super.initState();
    GameService.initialize();
    _loadGameTypes();
  }

  Future<void> _loadGameTypes() async {
    try {
      final types = await GameService.getGameTypes();
      setState(() {
        gameTypes = types ?? [];
        isGameLoading = false;
      });
    } catch (e) {
      setState(() {
        gameErrorMessage = 'Failed to load game types: $e';
        isGameLoading = false;
      });
    }
  }

  void _navigateToGame(BuildContext context, String gameType) {
    switch (gameType) {
      case 'fill_in_the_blank':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const FillTheBlankGameLevel()),
        );
        break;
      case 'multiple_choice':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => const MultipleChoiceGameLevel()),
        );
        break;
      case 'matching':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MatchingGameLevel()),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chơi trò chơi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            if (isGameLoading)
              const Center(child: CircularProgressIndicator())
            else if (gameErrorMessage.isNotEmpty)
              Center(
                child: Text(
                  gameErrorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    crossAxisSpacing: 16.0, 
                    mainAxisSpacing: 16.0, 
                    childAspectRatio: 4,
                  ),
                  itemCount: gameTypes.length,
                  itemBuilder: (context, index) {
                    final gameType = gameTypes[index];
                    return GameButton(
                      title: gameType.replaceAll('_', ' ').toUpperCase(),
                      description: 'Chơi game ${gameType.replaceAll('_', ' ')}',
                      imagePath:
                          'assets/images/gamebuttonimages/GB00${index + 1}.png',
                      onPressed: () => _navigateToGame(context, gameType),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
