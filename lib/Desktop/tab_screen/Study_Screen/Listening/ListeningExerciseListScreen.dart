// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'ListeningExerciseDetailScreen.dart';
import 'package:zap/Api/ExerciseService.dart';
import 'package:zap/reusable_card.dart';

class ListeningExerciseListScreen extends StatefulWidget {
  final String? userId;
  const ListeningExerciseListScreen({super.key, required this.userId});

  @override
  State<ListeningExerciseListScreen> createState() =>
      _ListeningExerciseListScreenState();
}

class _ListeningExerciseListScreenState
    extends State<ListeningExerciseListScreen> {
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
      backgroundColor: Color(0xfff2f4fa),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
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
                        "Listening Exercises",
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
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _errorMessage.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _errorMessage,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: _fetchListeningExercises,
                                    child: const Text("Retry"),
                                  ),
                                ],
                              ),
                            )
                          : listeningExercises.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No listening exercises available.",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              : SizedBox(
                                  width: 800,
                                  child: GridView.builder(
                                    padding: const EdgeInsets.all(8.0),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 8.0,
                                      mainAxisSpacing: 8.0,
                                      childAspectRatio: 3,
                                    ),
                                    itemCount: listeningExercises.length,
                                    itemBuilder: (context, index) {
                                      final exercise =
                                          listeningExercises[index];
                                      return ReusableCard(
                                        title: exercise["title"] ?? "No Title",
                                        subtitle: "No Description",
                                        iconData: Iconsax.headphone,
                                        iconColor: Colors.green,
                                        iconBgColor: Colors.green
                                            .withAlpha((0.1 * 255).toInt()),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  ListeningExerciseDetailScreen(
                                                exercise: exercise,
                                                isTest: false, 
                                                userId: widget.userId,
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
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
