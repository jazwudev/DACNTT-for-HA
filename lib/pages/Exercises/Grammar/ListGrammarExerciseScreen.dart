import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/reusable_card.dart';

import 'GrammarExerciseDetailScreen.dart';

class ListGrammarExerciseScreen extends StatelessWidget {
  final Future<List<Map<String, dynamic>>> exercisesFuture;

  const ListGrammarExerciseScreen({super.key, required this.exercisesFuture});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: Container(
        color: const Color(0xFFF8F9FA), // Màu nền tùy chỉnh
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: exercisesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'No grammar exercises available.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            } else {
              final exercises = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  return ReusableCard(
                    title: exercise['instructions'] ?? 'No instructions',
                    subtitle: 'Type: ${exercise['type']}',
                    iconData: Iconsax.book,
                    iconColor: Colors.blueAccent,
                    iconBgColor: Colors.blueAccent,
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
              );
            }
          },
        ),
      ),
    );
  }
}
