import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/VideoPlayerScreen.dart';

class ListVideoScreen extends StatelessWidget {
  final Map<String, dynamic> videoTopic;

  const ListVideoScreen({super.key, required this.videoTopic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(videoTopic['title'] ?? 'Videos'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: videoTopic['videos']?.length ?? 0,
        itemBuilder: (context, index) {
          final videoKey = videoTopic['videos'].keys.elementAt(index);
          final video = videoTopic['videos'][videoKey];
          return Card(
            elevation: 4,
            child: ListTile(
              leading: Image.asset(video['thumbnail']),
              title: Text(video['title']),
              subtitle: Text(video['description']),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VideoPlayerScreen(video: video),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}