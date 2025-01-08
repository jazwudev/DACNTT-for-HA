import 'package:flutter/material.dart';
import 'package:my_project/Api/YoutubeService.dart';
import 'package:my_project/Desktop/tab_screen/Home/ListeningDetailScreen.dart';

class ListeningExerciseScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onListeningTap;
  final Function(String) setState;

  const ListeningExerciseScreen({
    super.key,
    required this.onListeningTap,
    required this.setState,
  });

  @override
  _ListeningExerciseScreenState createState() => _ListeningExerciseScreenState();
}

class _ListeningExerciseScreenState extends State<ListeningExerciseScreen> {
  List<Map<String, dynamic>> videos = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final data = await YoutubeService.searchVideos("English listening practice");
      setState(() {
        videos = data;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Failed to load videos: $e";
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
        title: const Text("Listening Exercises"),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              errorMessage,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchVideos,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (videos.isEmpty) {
      return const Center(
        child: Text(
          "No listening exercises available.",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            leading: Image.network(
              video["thumbnail"],
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.error, size: 80, color: Colors.red);
              },
            ),
            title: Text(video["title"]),
            subtitle: Text(video["description"]),
            onTap: () => widget.onListeningTap(video),
          ),
        );
      },
    );
  }
}