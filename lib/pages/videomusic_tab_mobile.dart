import 'package:flutter/material.dart';
import 'package:zap/Api/VideoService.dart';
import 'package:zap/pages/VideoPlayerScreenMobile.dart';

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
        videoTopics = topics;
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreenMobile(video: video),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: isVideoLoading
          ? const Center(child: CircularProgressIndicator())
          : videoErrorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    videoErrorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16.0),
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
                    // Duyệt qua từng topic
                    ...videoTopics.keys.map<Widget>((topicKey) {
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
                              itemCount:
                                  (topic['videos'] as Map<String, dynamic>)
                                      .length,
                              itemBuilder: (context, index) {
                                final video =
                                    (topic['videos'] as Map<String, dynamic>)
                                        .values
                                        .elementAt(index);
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showVideoPlayer(context, video),
                                    child: Card(
                                      color: Colors.white,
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
                                              padding:
                                                  const EdgeInsets.all(8.0),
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
    );
  }
}
