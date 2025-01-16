import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:my_project/reusable_card.dart';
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
      backgroundColor: Colors.white,
      appBar: AppBar(
         backgroundColor: Colors.white,
        shape: const Border(
          bottom: BorderSide(
            color: Color(0xeff4e4e3),
            width: 1,
          ),
        ),
        title: const Text(
          'Listening Exercises',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
      body: Container(
        color: const Color(0xFFF8F9FA), // Nền của body
        child: _isLoading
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
                    : ListView.builder(
                        padding: const EdgeInsets.all(8.0),
                        itemCount: listeningExercises.length,
                        itemBuilder: (context, index) {
                          final exercise = listeningExercises[index];
                          return ReusableCard(
                            title: exercise["id"] ?? "No Title",
                            subtitle:
                                exercise["description"] ?? "No Description",
                            iconData: Iconsax.headphone,
                            iconColor: Colors.green,
                            iconBgColor: Colors.green,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ListeningExerciseDetailPage(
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
}
