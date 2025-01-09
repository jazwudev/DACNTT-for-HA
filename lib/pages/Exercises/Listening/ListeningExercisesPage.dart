// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/pages/Exercises/Listening/AddListeningExercisePage.dart';
import 'package:my_project/pages/Exercises/Listening/ListeningExerciseDetailPage.dart';

class ListeningExercisesPage extends StatefulWidget {
  const ListeningExercisesPage({super.key});

  @override
  _ListeningExercisesPageState createState() => _ListeningExercisesPageState();
}

class _ListeningExercisesPageState extends State<ListeningExercisesPage> {
  List<Map<String, dynamic>> exercises = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchListeningExercises();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchListeningExercises() async {
    try {
      final data = await ExerciseService().getListeningExercises();
      if (!mounted) return; // Avoid setState if the widget is not mounted
      setState(() {
        exercises = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching exercises: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listening Exercises'),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddListeningExercisePage(),
                ),
              );
              if (result == true) {
                fetchListeningExercises(); // Refresh data after returning
              }
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : exercises.isEmpty
              ? const Center(child: Text('No exercises available. Add some!'))
              : ListView.builder(
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];
                    return ListTile(
                      title: Text(exercise['title'] ?? 'No Title'),
                      subtitle: Text('Level: ${exercise['level'] ?? 'Not specified'}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ListeningExerciseDetailPage(
                              exercise: exercise,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
