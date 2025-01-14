import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/reusable_card.dart';
import 'package:my_project/pages/Exercises/Speaking/AddSpeakingExercisePage.dart';
import 'package:my_project/pages/Exercises/Speaking/SpeakingExerciseDetailPage.dart';

class SpeakingExercisesPage extends StatefulWidget {
  const SpeakingExercisesPage({super.key});

  @override
  _SpeakingExercisesPageState createState() => _SpeakingExercisesPageState();
}

class _SpeakingExercisesPageState extends State<SpeakingExercisesPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

  Future<List<Map<String, dynamic>>> _fetchSpeakingExercises() async {
    return await ExerciseService().getSpeakingExercises();
  }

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
          'Speaking Exercises',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      body: Container(
        color: const Color(0xFFF8F9FA), // Nền body
        child: SingleChildScrollView(
          child: Column(
            children: [
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _fetchSpeakingExercises(),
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
                        'No speaking exercises available.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  } else {
                    final exercises = snapshot.data!;
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16.0),
                      itemCount: exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = exercises[index];
                        return ReusableCard(
                          title: exercise["title"] ?? "No Title",
                          subtitle: exercise["subtitle"] ?? "No Subtitle",
                          iconData: Iconsax.microphone,
                          iconColor: Colors.orange,
                          iconBgColor: Colors.orange,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SpeakingExerciseDetailPage(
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
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddSpeakingExercisePage(),
                      ),
                    ).then((_) {
                      _fetchSpeakingExercises();
                      setState(() {});
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 30),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                  child: const Text('Add Speaking Exercise'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
