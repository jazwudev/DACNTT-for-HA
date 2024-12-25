import 'package:flutter/material.dart';
import 'package:my_project/Api/ApiService.dart';

class SpeakingExercisesPage extends StatefulWidget {
  final ApiService apiService;

  const SpeakingExercisesPage({super.key, required this.apiService});

  @override
  _SpeakingExercisesPageState createState() => _SpeakingExercisesPageState();
}

class _SpeakingExercisesPageState extends State<SpeakingExercisesPage> {
  List<Map<String, dynamic>> exercises = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSpeakingExercises();
  }

  Future<void> fetchSpeakingExercises() async {
    try {
      final data = await widget.apiService.getSpeakingExercises(null);
      setState(() {
        exercises = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speaking Exercises'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: exercises.length,
              itemBuilder: (context, index) {
                final exercise = exercises[index];
                return ListTile(
                  title: Text(exercise['title'] ?? 'No Title'),
                  subtitle: Text('Level: ${exercise['level'] ?? 'Unknown'}'),
                  onTap: () {
                    // Handle navigation to detailed exercise view
                  },
                );
              },
            ),
    );
  }
}