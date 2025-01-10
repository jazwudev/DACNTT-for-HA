import 'package:flutter/material.dart';
import 'ListeningExerciseDetailScreen.dart'; // Màn hình chi tiết bài tập nghe
import 'package:my_project/Api/ExerciseService.dart'; // Import ExerciseService

class ListeningExerciseListScreen extends StatefulWidget {
  const ListeningExerciseListScreen({super.key});

  @override
  State<ListeningExerciseListScreen> createState() => _ListeningExerciseListScreenState();
}

class _ListeningExerciseListScreenState extends State<ListeningExerciseListScreen> {
  List<Map<String, dynamic>> listeningExercises = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchListeningExercises();
  }

Future<void> _fetchListeningExercises() async {
  try {
    final response = await ExerciseService().getListeningExercises();
    setState(() {
      listeningExercises = List<Map<String, dynamic>>.from(response);
      _isLoading = false;
    });
    } catch (e) {
    setState(() {
      _errorMessage = 'Failed to load listening exercises: $e';
      _isLoading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening Exercises'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage))
              : ListView.builder(
                  itemCount: listeningExercises.length,
                  itemBuilder: (context, index) {
                    final exercise = listeningExercises[index];
                    return ListTile(
                      title: Text(exercise["id"] ?? "No Title"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ListeningExerciseDetailScreen(exercise: exercise),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}