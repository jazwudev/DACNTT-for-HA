import 'package:flutter/material.dart';
import 'package:my_project/Api/YoutubeService.dart';


class VideoSearchScreen extends StatefulWidget {
  const VideoSearchScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _VideoSearchScreenState createState() => _VideoSearchScreenState();
}

class _VideoSearchScreenState extends State<VideoSearchScreen> {
  List<Map<String, dynamic>> videos = [];
  bool isLoading = false;
  String errorMessage = "";

  Future<void> searchVideos(String query) async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final result = await YoutubeService.searchVideos(query);
      setState(() {
        videos = result;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("YouTube Video Search"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: "Search for videos",
                suffixIcon: Icon(Icons.search),
              ),
              onSubmitted: (query) {
                searchVideos(query);
              },
            ),
            const SizedBox(height: 16),
            if (isLoading)
              const CircularProgressIndicator()
            else if (errorMessage.isNotEmpty)
              Text(
                "Error: $errorMessage",
                style: const TextStyle(color: Colors.red),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: videos.length,
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    return ListTile(
                      leading: Image.network(video["thumbnail"]),
                      title: Text(video["title"]),
                      subtitle: Text(video["description"]),
                      onTap: () {
                        // Mở video trên YouTube
                        final videoUrl =
                            "https://www.youtube.com/watch?v=${video["videoId"]}";
                        print("Open video: $videoUrl");
                      },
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