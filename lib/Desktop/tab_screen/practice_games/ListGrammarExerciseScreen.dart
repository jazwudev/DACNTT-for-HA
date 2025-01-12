import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/practice_games/GrammarExerciseDetailScreen.dart';

class ListGrammarExerciseScreen extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> exercisesFuture;

  const ListGrammarExerciseScreen({super.key, required this.exercisesFuture});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Exercises'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: exercisesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No grammar exercises available.'));
          } else {
            final exercises = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text(
                      exercise['instructions'] ?? 'No instructions',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text('Type: ${exercise['type']}'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GrammarExerciseDetailScreen(
                            exercise: exercise,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}