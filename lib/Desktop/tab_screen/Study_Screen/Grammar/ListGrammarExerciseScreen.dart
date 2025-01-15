import 'package:flutter/material.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Grammar/GrammarExerciseDetailScreen.dart';
import 'package:iconsax/iconsax.dart'; // Import iconsax
import 'package:my_project/reusable_card.dart'; // Import ReusableCard

class ListGrammarExerciseScreen extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> exercisesFuture;

  const ListGrammarExerciseScreen({super.key, required this.exercisesFuture});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFfdfdfd),
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          'Grammar Exercises',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      body: Container(
        color: Colors.white, 
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: exercisesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          // Thử lại
                        },
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'No grammar exercises available.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            } else {
              final exercises = snapshot.data!;
              return Center(
                child: Container(
                  width: 800, 
                  padding: const EdgeInsets.all(16.0),
                  child: ListView.builder(
                    itemCount: exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      return ReusableCard(
                        title: exercise['instructions'] ?? 'No instructions',
                        subtitle: 'Type: ${exercise['type']}',
                        iconData: Iconsax.book, 
                        iconColor: Colors.blue,
                        iconBgColor:
                            Colors.blue.withOpacity(0.1), 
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
                      );
                    },
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
