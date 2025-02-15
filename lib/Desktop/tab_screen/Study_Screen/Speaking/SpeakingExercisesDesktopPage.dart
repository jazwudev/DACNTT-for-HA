import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/Desktop/tab_screen/Study_Screen/Speaking/SpeakingExerciseDetailDesktopPage.dart';
import 'package:zap/reusable_card.dart';

class SpeakingExercisesDesktopPage extends StatefulWidget {
  final String? userId;
  const SpeakingExercisesDesktopPage({super.key, required this.userId});

  @override
  SpeakingExercisesDesktopPageState createState() =>
      SpeakingExercisesDesktopPageState();
}

class SpeakingExercisesDesktopPageState
    extends State<SpeakingExercisesDesktopPage> {
  String selectedButton = 'Hot';
  Map<int, int> likes = {};

  Future<List<Map<String, dynamic>>> _fetchSpeakingExercises() async {
    return await ExerciseService().getSpeakingExercises();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff2f4fa),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: 800,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                // Header đồng bộ với các màn hình khác
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: MediaQuery.of(context).padding.top + 8,
                    bottom: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Speaking Exercises",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          FontAwesomeIcons.xmark,
                          size: 24,
                          color: Colors.black54,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _fetchSpeakingExercises(),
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
                                    setState(() {});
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
                            'No speaking exercises available.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      } else {
                        final exercises = snapshot.data!;
                        return GridView.builder(
                          padding: const EdgeInsets.all(16.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8.0,
                            mainAxisSpacing: 8.0,
                            childAspectRatio: 3,
                          ),
                          itemCount: exercises.length,
                          itemBuilder: (context, index) {
                            final exercise = exercises[index];
                            return ReusableCard(
                              key: ValueKey(exercise["id"]),
                              title: exercise["title"] ?? "No Title",
                              subtitle: exercise["subtitle"] ?? "No Subtitle",
                              iconData: Iconsax.microphone,
                              iconColor: Colors.orange,
                              iconBgColor:
                                  Colors.orange.withAlpha((0.2 * 255).toInt()),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        SpeakingExerciseDetailDesktopPage(
                                      exerciseId: exercise["id"].toString(),
                                      exercise: exercise, 
                                      userId: widget.userId,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
