import 'package:flutter/material.dart';
import 'package:my_project/Api/VideoService.dart';
import 'package:my_project/Desktop/tab_screen/Entertainment/VideoAndMusic/ListVideoScreen.dart';

class VideoTopicsScreen extends StatefulWidget {
  const VideoTopicsScreen({super.key});

  @override
  _VideoTopicsScreenState createState() => _VideoTopicsScreenState();
}

class _VideoTopicsScreenState extends State<VideoTopicsScreen> {
  Map<String, dynamic> _videoTopics = {};
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchVideoTopics();
  }

  Future<void> _fetchVideoTopics() async {
    try {
      final videoTopics = await VideoService.getVideoTopics();
      setState(() {
        _videoTopics = videoTopics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Topics'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(child: Text(_errorMessage))
          : GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: _videoTopics.length,
        itemBuilder: (context, index) {
          final topicKey = _videoTopics.keys.elementAt(index);
          final topic = _videoTopics[topicKey];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ListVideoScreen(videoTopic: topic),
                ),
              );
            },
            child: Card(
              elevation: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic['title'] ?? 'No Title',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${topic['videos']?.length ?? 0} Videos',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}