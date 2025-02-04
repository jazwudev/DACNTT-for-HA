import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/GameService.dart';
import 'package:my_project/Api/VideoService.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Fill_The_Blank/ListFillTheBlankGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Matching/ListMatchingGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Multiple_Choice/ListMultipleChoiceGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/MusicPlayerScreen.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/VideoPlayerScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:my_project/Desktop/widgets/game_button.dart';

class WebEntertainmentTab extends StatefulWidget {
  const WebEntertainmentTab({super.key});

  @override
  State<WebEntertainmentTab> createState() => _WebEntertainmentTabState();
}

class _WebEntertainmentTabState extends State<WebEntertainmentTab> {
  List<String> gameTypes = [];
  String gameErrorMessage = '';
  bool isGameLoading = true;

  Map<String, dynamic> videoTopics = {};
  String videoErrorMessage = '';
  bool isVideoLoading = true;

  Map<String, dynamic>? audioTopics;
  String audioErrorMessage = '';
  bool isAudioLoading = true;

  @override
  void initState() {
    super.initState();
    GameService.initialize();
    _loadGameTypes();
    _fetchVideoTopics();
    _fetchAudioTopics();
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

  Future<void> _fetchVideoTopics() async {
    try {
      final topics = await VideoService.getVideoTopics();
      setState(() {
        videoTopics = topics ?? {};
        isVideoLoading = false;
      });
    } catch (e) {
      setState(() {
        videoErrorMessage = 'Failed to load video topics: $e';
        isVideoLoading = false;
      });
    }
  }

  Future<void> _fetchAudioTopics() async {
    try {
      final Map<String, dynamic> data = await VideoService.getAudioTopics();
      setState(() {
        audioTopics = data;
        isAudioLoading = false;
      });
    } catch (e) {
      setState(() {
        audioErrorMessage = 'Failed to load audio topics: $e';
        isAudioLoading = false;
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Row(
                // Đưa các phần vào Row để hiển thị ngang
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Phần game, video, audio bên trái
                  Expanded(
                    flex: 7, // Điều chỉnh kích thước theo tỷ lệ
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildGameSection(),
                        const SizedBox(height: 16),
                        _buildVideoSection(),
                        const SizedBox(height: 16),
                        _buildAudioSection(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16), // Khoảng cách giữa hai cột
                  // Phần thông tin bên phải
                  Expanded(
                    flex: 3, // Điều chỉnh kích thước theo tỷ lệ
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chơi trò chơi',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        const SizedBox(height: 16),
        if (isGameLoading)
          const Center(child: CircularProgressIndicator())
        else if (gameErrorMessage.isNotEmpty)
          Center(
            child: Text(gameErrorMessage,
                style: const TextStyle(color: Colors.red)),
          )
        else
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: gameTypes.length,
              itemBuilder: (context, index) {
                final gameType = gameTypes[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GameButton(
                    title: gameType.replaceAll('_', ' ').toUpperCase(),
                    description: 'Chơi game ${gameType.replaceAll('_', ' ')}',
                    imagePath:
                        'assets/images/gamebuttonimages/GB00${index + 1}.png',
                    onPressed: () => _navigateToGame(context, gameType),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Phim và nhạc',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        if (isVideoLoading)
          const Center(child: CircularProgressIndicator())
        else if (videoErrorMessage.isNotEmpty)
          Center(
            child: Text(
              videoErrorMessage,
              style: const TextStyle(color: Colors.red),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                ...videoTopics.keys.map((topicKey) {
                  final topic = videoTopics[topicKey];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          topic['title'] ?? 'No Title',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              (topic['videos'] as Map<String, dynamic>).length,
                          itemBuilder: (context, index) {
                            final video =
                                (topic['videos'] as Map<String, dynamic>)
                                    .values
                                    .elementAt(index);
                            return Card(
                              color: Colors.white,
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              child: InkWell(
                                onTap: () {
                                  _showVideoPlayer(context, video);
                                },
                                child: SizedBox(
                                  width: 200,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          child: Image.asset(
                                            video['thumbnail'],
                                            fit: BoxFit.cover,
                                            height: 100,
                                            width: double.infinity,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            video['title'],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black54,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0),
                                          child: Text(
                                            video['description'],
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAudioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nhạc',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        if (isAudioLoading)
          const Center(child: CircularProgressIndicator())
        else if (audioErrorMessage.isNotEmpty)
          Center(
            child: Text(
              audioErrorMessage,
              style: const TextStyle(color: Colors.red),
            ),
          )
        else if (audioTopics == null || audioTopics!.isEmpty)
          const Center(
            child: Text(
              'No audio topics available',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...audioTopics!.keys.map((topicKey) {
                  final topic = audioTopics![topicKey];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          topic['title'] ?? 'No Title',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              (topic['audios'] as Map<String, dynamic>).length,
                          itemBuilder: (context, index) {
                            final audio =
                                (topic['audios'] as Map<String, dynamic>)
                                    .values
                                    .elementAt(index);
                            return Card(
                              color: Colors.white,
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              child: InkWell(
                                onTap: () {
                                  _showAudioPlayer(context, audio);
                                },
                                child: SizedBox(
                                  width: 200,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          child: Image.asset(
                                            topic['thumbnail'],
                                            fit: BoxFit.cover,
                                            height: 100,
                                            width: double.infinity,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            audio['title'],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black54,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0),
                                          child: Text(
                                            audio['artist'],
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }

  void _showVideoPlayer(BuildContext context, Map<String, dynamic> video) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  video['title'],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  video['description'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(FontAwesomeIcons.solidCircleXmark),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: VideoPlayerScreen(video: video),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAudioPlayer(BuildContext context, Map<String, dynamic> audio) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MusicPlayerScreen(audio: audio),
      ),
    );
  }
}
