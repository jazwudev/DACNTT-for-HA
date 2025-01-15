import 'package:flutter/material.dart';
import 'package:my_project/Api/VideoService.dart'; // Import VideoService
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/VideoPlayerScreen.dart'; // Import VideoPlayerScreen

class VideomusicTabMobile extends StatefulWidget {
  const VideomusicTabMobile({super.key});

  @override
  State<VideomusicTabMobile> createState() => _VideomusicTabMobileState();
}

class _VideomusicTabMobileState extends State<VideomusicTabMobile> {
  Map<String, dynamic> videoTopics = {};
  String videoErrorMessage = '';
  bool isVideoLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchVideoTopics();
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                video['title'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                video['description'],
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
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
              'Phim và nhạc',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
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
              Expanded(
                child: ListView.builder(
                  itemCount: videoTopics.keys.length,
                  itemBuilder: (context, index) {
                    final topicKey = videoTopics.keys.elementAt(index);
                    final topic = videoTopics[topicKey];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            topic['title'] ?? 'No Title',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 150,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: (topic['videos'] as Map<String, dynamic>)
                                .length,
                            itemBuilder: (context, index) {
                              final video =
                                  (topic['videos'] as Map<String, dynamic>)
                                      .values
                                      .elementAt(index);
                              return GestureDetector(
                                onTap: () => _showVideoPlayer(context, video),
                                child: Card(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: SizedBox(
                                    width: 120,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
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
                                      ],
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
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
