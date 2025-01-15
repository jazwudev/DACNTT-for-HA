import 'package:flutter/material.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Speaking/SpeakingExerciseDetailDesktopPage.dart';
import 'package:my_project/pages/Exercises/Speaking/AddSpeakingExercisePage.dart';
import 'package:my_project/reusable_card.dart';

class SpeakingExercisesDesktopPage extends StatefulWidget {
  const SpeakingExercisesDesktopPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SpeakingExercisesDesktopPageState createState() =>
      _SpeakingExercisesDesktopPageState();
}

class _SpeakingExercisesDesktopPageState
    extends State<SpeakingExercisesDesktopPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

  Future<List<Map<String, dynamic>>> _fetchSpeakingExercises() async {
    return await ExerciseService().getSpeakingExercises();
  }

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
          'Speaking Exercises',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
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
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: 800, 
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
                          style:
                              const TextStyle(fontSize: 16, color: Colors.red),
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
                            iconBgColor: Colors.orange.withOpacity(0.2),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      SpeakingExerciseDetailDesktopPage(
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
      ),
    );
  }
}
