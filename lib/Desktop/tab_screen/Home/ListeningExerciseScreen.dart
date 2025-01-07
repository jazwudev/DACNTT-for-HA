import 'package:flutter/material.dart';
import 'package:my_project/Api/YoutubeService.dart';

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
  List<Map<String, dynamic>>? listeningExercises;
  bool _isLoading = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchListeningExercises();
  }

  Future<void> _fetchListeningExercises() async {
    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      // Tìm kiếm video từ YouTube (ví dụ: tìm kiếm video về "English listening practice")
      final videos = await YoutubeService.searchVideos("English listening practice");
      setState(() {
        listeningExercises = videos;
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to load listening exercises: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Listening Exercises"),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage))
              : listeningExercises == null || listeningExercises!.isEmpty
                  ? const Center(child: Text("No listening exercises available."))
                  : ListView.builder(
                      itemCount: listeningExercises!.length,
                      itemBuilder: (context, index) {
                        final exercise = listeningExercises![index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                exercise["thumbnail"],
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              exercise["title"] ?? "No Title",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              exercise["description"] ?? "No Description",
                              style: const TextStyle(fontSize: 14),
                            ),
                            onTap: () => widget.onListeningTap(exercise),
                          ),
                        );
                      },
                    ),
    );
  }
}