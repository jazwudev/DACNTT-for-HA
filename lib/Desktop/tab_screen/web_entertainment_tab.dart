import 'package:flutter/material.dart';
import 'package:my_project/Api/GameService.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/ListFillTheBlankGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/ListMatchingGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/ListMultipleChoiceGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/TestScreen.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/VideoTopicsScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';
import 'package:my_project/Desktop/widgets/test_button.dart';

class WebEntertainmentTab extends StatefulWidget {
  const WebEntertainmentTab({super.key});

  @override
  State<WebEntertainmentTab> createState() => _WebEntertainmentTabState();
}

class _WebEntertainmentTabState extends State<WebEntertainmentTab> {
  List<String> gameTypes = [];
  bool isLoading = true;
  String errorMessage = '';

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
        gameTypes = types;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load game types: $e';
        isLoading = false;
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
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Chơi trò chơi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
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
                            scrollDirection: Axis.horizontal,
                            itemCount: gameTypes.length,
                            itemBuilder: (context, index) {
                              final gameType = gameTypes[index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GameButton(
                                  title: gameType
                                      .replaceAll('_', ' ')
                                      .toUpperCase(),
                                  description:
                                      'Chơi game ${gameType.replaceAll('_', ' ')}',
                                  imagePath:
                                      'assets/images/gamebuttonimages/GB00${index + 1}.png',
                                  onPressed: () {
                                    _navigateToGame(context, gameType);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Phim và nhạc',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TestButton(
                        title: 'Phim và nhạc',
                        description: 'Học thông qua video và ca nhạc.',
                        onPressed: () {
                          // if (index == 0) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoTopicsScreen(),
                            ),
                          );
                          // } else {
                          // Navigate to music learning screen
                          // _navigateToMusicLearning(context);
                          // }
                        },
                        imagePath: '',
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
