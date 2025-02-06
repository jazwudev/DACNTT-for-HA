import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_project/Api/GameService.dart';
import 'package:my_project/Api/VideoService.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Fill_The_Blank/ListFillTheBlankGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Matching/ListMatchingGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/Game/Multiple_Choice/ListMultipleChoiceGameLevel.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/GameButtonWebEnt.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/MusicPlayerScreen.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/VideoPlayerScreen.dart';
import 'package:my_project/Desktop/widgets/InforContainer.dart';
import 'package:url_launcher/url_launcher.dart';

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

  Widget _buildGameSection() {
    final List<String> imageUrls = [
      'https://i.ytimg.com/vi/QqNLHp5C5dQ/hq720.jpg?sqp=-oaymwEhCK4FEIIDSFryq4qpAxMIARUAAAAAGAElAADIQj0AgKJD&rs=AOn4CLAseg15VxojeVCDwB5ykmmi5U-_4w',
      'https://shared.cloudflare.steamstatic.com/store_item_assets/steam/apps/2950890/header.jpg?t=1715719418',
      'https://thoughtcatalog.com/wp-content/uploads/2020/04/multiple-choice-questions.jpg?w=1100&h=768&crop=1',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Games',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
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
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: gameTypes.length,
              itemBuilder: (context, index) {
                final gameType = gameTypes[index];
                // Lấy ảnh theo chỉ số, nếu số lượng button vượt quá 3 thì lặp lại
                final imageUrl = imageUrls[index % imageUrls.length];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GameButton(
                    title: gameType.replaceAll('_', ' ').toUpperCase(),
                    description: gameType.replaceAll('_', ' '),
                    imageUrl: imageUrl,
                    onPressed: () => _navigateToGame(context, gameType),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// Widget hiển thị phần video sử dụng Image.network và mở URL khi nhấn vào
  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Movies',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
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
                // Duyệt qua các chủ đề video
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
                            fontSize: 12,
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
                                  // Lấy URL từ dữ liệu video và mở URL đó
                                  final url = video['url'];
                                  if (url != null &&
                                      url is String &&
                                      url.isNotEmpty) {
                                    _launchURL(url);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('URL không khả dụng')),
                                    );
                                  }
                                },
                                child: SizedBox(
                                  width: 200,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Hiển thị thumbnail tải từ URL
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                          child: Image.network(
                                            video['thumbnail'] ?? '',
                                            fit: BoxFit.cover,
                                            height: 100,
                                            width: double.infinity,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                              color: Colors.grey[200],
                                              height: 100,
                                              width: double.infinity,
                                              child: const Icon(
                                                  Icons.broken_image),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            video['title'] ?? '',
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
                                            video['description'] ?? '',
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

  /// Hàm mở URL bằng package url_launcher
  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  /// Widget hiển thị phần audio (không thay đổi so với phiên bản cũ)
  Widget _buildAudioSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Học tiếng anh bằng cách nghe nhạc',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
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
                            fontSize: 12,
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
                                        // Thay Image.asset bằng Image.network cho thumbnail audio
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                          child: Image.network(
                                            topic['thumbnail'] ?? '',
                                            fit: BoxFit.cover,
                                            height: 100,
                                            width: double.infinity,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                              color: Colors.grey[200],
                                              height: 100,
                                              width: double.infinity,
                                              child: const Icon(
                                                  Icons.broken_image),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            audio['title'] ?? '',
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
                                            audio['artist'] ?? '',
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

  void _showAudioPlayer(BuildContext context, Map<String, dynamic> audio) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MusicPlayerScreen(audio: audio),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  // Hiển thị 2 cột: bên trái là phần game, video, audio; bên phải là phần thông tin
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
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
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
