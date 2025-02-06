import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/Api/ExerciseService.dart';
import 'package:my_project/Desktop/tab_screen/Study_Screen/Grammar/GrammarExerciseDetailScreen.dart';
import 'package:my_project/reusable_card.dart';

class ListGrammarExerciseScreen extends StatefulWidget {
  const ListGrammarExerciseScreen({Key? key, required Future<List<Map<String, dynamic>>> exercisesFuture}) : super(key: key);

  @override
  State<ListGrammarExerciseScreen> createState() =>
      _ListGrammarExerciseScreenState();
}

class _ListGrammarExerciseScreenState extends State<ListGrammarExerciseScreen> {
  List<Map<String, dynamic>> grammarExercises = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchGrammarExercises();
  }

  Future<void> _fetchGrammarExercises() async {
    try {
      final response = await ExerciseService().getGrammarExercises();
      setState(() {
        grammarExercises = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load grammar exercises: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f4fa),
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
                        "Grammar Exercises",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                         FontAwesomeIcons.close,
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
                                    onPressed: _fetchGrammarExercises,
                                    child: const Text("Retry"),
                                  ),
                                ],
                              ),
                            )
                          : grammarExercises.isEmpty
                              ? const Center(
                                  child: Text(
                                    "No grammar exercises available.",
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
                                    itemCount: grammarExercises.length,
                                    itemBuilder: (context, index) {
                                      final exercise = grammarExercises[index];
                                      return ReusableCard(
                                        title: exercise['instructions'] ??
                                            'No instructions',
                                        subtitle: 'Type: ${exercise['type']}',
                                        iconData: Iconsax.book,
                                        iconColor: Colors.blue,
                                        iconBgColor:
                                            Colors.blue.withOpacity(0.1),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  GrammarExerciseDetailScreen(
                                                exercise: exercise,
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
