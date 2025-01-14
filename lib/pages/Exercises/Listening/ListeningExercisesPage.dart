import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExerciseDetailPage.dart';

class ListeningExercisesPage extends StatefulWidget {
  const ListeningExercisesPage({super.key});

  @override
  State<ListeningExercisesPage> createState() => _ListeningExercisesPageState();
}

class _ListeningExercisesPageState extends State<ListeningExercisesPage> {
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
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _errorMessage,
                          style: const TextStyle(fontSize: 16, color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchListeningExercises,
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                )
              : listeningExercises.isEmpty
                  ? const Center(
                      child: Text(
                        "No listening exercises available.",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8.0),
                      itemCount: listeningExercises.length,
                      itemBuilder: (context, index) {
                        final exercise = listeningExercises[index];
                        return Card(
                          elevation: 2.0,
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ListeningExerciseDetailPage(exercise: exercise),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.audiotrack, size: 40, color: Colors.blue),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          exercise["id"] ?? "No Title",
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          exercise["description"] ?? "No Description",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}